#!/usr/bin/env python3
"""KPT9 keyword transport, dialect and symbol-free lexer regressions."""
import concurrent.futures
import importlib.util
import os
from pathlib import Path
import tempfile

HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location(
    "lex_harness",HERE.parent/"kcc-lex-float-v63k/run-v63k.py")
f=importlib.util.module_from_spec(spec); spec.loader.exec_module(f)
h=f.h
W=Path(tempfile.mkdtemp(prefix="kcc-keywords-v63s.",dir=h.TMP))
f.W=h.WORK=W
support=f.support
regression=f.regression
groups=["noreturn","noinline","packed","size","aligned",
        "unused deprecated format format_arg warn_unused_result pure const always_inline hot cold malloc",
        "weak alias section mode visibility constructor destructor used common nocommon dllimport dllexport"]
classes={}
for i,group in enumerate(groups,1):
    for name in group.split():
        classes[name.encode()]=i
        classes[("__"+name+"__").encode()]=i

def compare_tokens(a,b,ident):
    assert a[:4]==b"KPT8" and b[:4]==b"KPT9"
    x=list(f.records(a)); y=list(f.records(b))
    assert len(x)==len(y)
    hints=0
    for (_,tag,p,_),(_,kind,q,_) in zip(x,y):
        if kind==253:
            assert len(q)>=3 and q[0]>0
            if tag==254:
                assert q[1:]==p,(tag,p,kind,q)
            else:
                assert tag==ident and q[1]==0 and q[2:]==p,(tag,p,kind,q)
            hints+=1
        else:
            assert tag==kind and p==q,(tag,p,kind,q)
    return hints

def oracle():
    # Build an independent list from the baseline token enum/table.
    # This follows the old CCSYM keyword-installation loop, not the
    # candidate's sorted index.
    import subprocess
    ref=W/"ref.c"
    ref.write_text(r"""#include "cc.h"
#include <stdio.h>
static TOKEN table[] = {
#define tokdef(n,s,t,p) {t,p},
#include "cctoks.h"
#undef tokdef
};
static const char *names[] = {
#define tokdef(n,s,t,p) s,
#include "cctoks.h"
#undef tokdef
};
int main(void) {
    int i;
    for(i=1;i<NTOKDEFS;++i)
        if(table[i].tktype>=TKTY_RWTYPE && table[i].tktype<=TKTY_RWOP)
            printf("%d %d %s\n",i,table[i].tkprec,names[i]);
    return 0;
}
""",encoding="ascii")
    h.run([os.environ.get("HOSTCC","cc"),"-std=c99","-DHOST_DAIMOS=1",
           "-DHOST_UNIX=0","-I"+str(h.BASE),ref,"-o",W/"ref"],
          h.BASE,W/"ref-build.log")
    rows={}
    for line in subprocess.check_output([W/"ref"],text=True).splitlines():
        code,flags,name=line.split()
        rows[name.encode()]=(int(code),int(flags))
    for alias in ("const","volatile","signed"):
        for spelling in ("__"+alias,"__"+alias+"__"):
            rows[spelling.encode()]=(rows[alias.encode()][0],0o200)
    src=W/"spellings.c"
    src.write_bytes(b" ".join(rows)+b" returnx __const___ xyz `int`\n")
    ident=None
    for dialect in ("gnu99","gnu89","c99","c89"):
        a=W/("oracle-"+dialect+"-base.kpt")
        b=W/("oracle-"+dialect+"-cand.kpt")
        f.cpp(src,"base","-O","pdp6",a,"-P"+dialect)
        f.cpp(src,"cand","-O","pdp6",b,"-P"+dialect)
        ident=next(tag for _,tag,p,_ in f.records(a.read_bytes()) if p==b"returnx")
        actual={p[2:]:p[0] for _,tag,p,_ in f.records(b.read_bytes()) if tag==253}
        ext=dialect.startswith("gnu")
        expected={name:code for name,(code,flags) in rows.items()
                  if (ext or not flags&0o200) and
                     (ext or dialect=="c99" or not flags&0o400) and
                     (ext or not flags&0o1000)}
        assert actual==expected,(dialect,actual.keys()-expected.keys(),expected.keys()-actual.keys())
        assert compare_tokens(a.read_bytes(),b.read_bytes(),ident)==sum(tag==253 for _,tag,p,_ in f.records(b.read_bytes()))
        print("PASS dialect",dialect,len(expected),"keyword spellings",flush=True)
    return ident

def diagnostics(ident):
    cases=[
        ("int __attribute__((weak)) x;","GNU attribute weak is not supported",True),
        ("int __attribute__((const)) x;",None,False),
        ("int __attribute__((unused(0x))) x;",None,False),
        ("typedef int __attribute__((size(6),size(7))) t;","Conflicting PDP-10 size attributes",True),
        ("int if;","",True),
    ]
    for i,(source,msg,fail) in enumerate(cases):
        src=W/("diag%d.c"%i);src.write_text(source+"\n")
        for v in ("base","cand"):
            kp=W/("diag%d-%s.kpt"%(i,v))
            f.cpp(src,v,"-n","pdp6",kp)
            kir=kp.with_suffix(".kir")
            f.parse(kp,v,"-n","pdp6",kir,fail=fail)
            log=kir.with_suffix(".parse.log").read_text()
            if msg: assert msg in log,(v,msg,log)
    src=W/"valid.c";src.write_text("int x;\n")
    a,b=W/"valid-base.kpt",W/"valid-cand.kpt"
    f.cpp(src,"base","-n","pdp6",a);f.cpp(src,"cand","-n","pdp6",b)
    data=b.read_bytes()
    start,tag,payload,end=next(r for r in f.records(data) if r[1]==253)
    for i,p in enumerate((b"",payload[:2],b"\x00"+payload[1:],
                          b"\xff"+payload[1:],bytes([ident])+payload[1:],
                          payload[:1]+b"\x08"+payload[2:],
                          payload[:2]+b"i\0t",payload[:2]+b"`x`")):
        bad=W/("bad%d.kpt"%i)
        bad.write_bytes(data[:start]+bytes([tag])+len(p).to_bytes(2,"big")+p+data[end:])
        kir=bad.with_suffix(".kir")
        f.parse(bad,"cand","-n","pdp6",kir,fail=True)
        assert "Corrupt keyword token" in kir.with_suffix(".parse.log").read_text()
    for v,kp in (("base",b),("cand",a)):
        f.parse(kp,v,"-n","pdp6",W/("mixed-"+v+".kir"),fail=True)
    print("PASS",len(cases),"diagnostic cases, eight malformed keywords, two version rejections",flush=True)

def guest(asm,directory):
    h.run([Path(os.environ["PDP10_PREFIX"])/"bin/p10run","--machine","pdp6",
           "--mode","deposit","--exec-mode","step","--step-limit","3000000",
           "--timeout","35","--workdir",directory,"--name","keywords-v63s",
           "--expect","__test_exit=0",support/"crt0-upstream-v1.s",asm,
           support/"exit-v1.s",support/"abort-v1.s"],h.BASE,directory.with_suffix(".log"))

def main():
    print("evidence:",W,flush=True)
    jobs=[(v+"-"+phase,src,phase) for v,src in (("base",h.BASE),("cand",h.CAND)) for phase in ("cpp","parse")]
    jobs += [("gen",h.CAND,"gen"),("opt",h.CAND,"opt")]
    with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
        list(pool.map(h.build,jobs))
    ident=oracle()
    diagnostics(ident)
    fixtures=[HERE/"fixture-v63s.c",HERE/"attributes-v63s.c",HERE.parent/"kcc-lex-align-v63m/quoted-v63m.c",
              HERE.parent/"kcc-lex-align-v63m/string-v63m.c"]+[regression/n for n in (
        "kcc-size-attribute-v61n.c","kcc-packed-tag-layout-v61j.c",
        "kcc-gnu-align-void-pointer-v35e.c","pdp10-aligned-typedef-v1.c")]
    count=hints=guests=rejected=0; sizes=[0,0]
    for target in ("pdp6","ki10"):
        sources=fixtures+sorted(h.BASE.glob("*.c")) if target=="pdp6" else fixtures
        for source in sources:
            for mode in ("-O","-n"):
                d=W/("case-%03d"%(count+rejected+1));d.mkdir()
                src=source
                if len(str(src))>102:
                    src=d/"src.c";src.write_bytes(source.read_bytes())
                reject=source.name=="pdp10-aligned-typedef-v1.c"
                for i,v in enumerate(("base","cand")):
                    kp=d/(v+".kpt");kir=d/(v+".kir")
                    f.cpp(src,v,mode,target,kp)
                    f.parse(kp,v,mode,target,kir,fail=reject)
                    sizes[i]+=kp.stat().st_size
                hints+=compare_tokens((d/"base.kpt").read_bytes(),(d/"cand.kpt").read_bytes(),ident)
                if reject:
                    a=(d/"base.parse.log").read_text()
                    b=(d/"cand.parse.log").read_text()
                    assert a==b,(a,b)
                    assert "_Alignas not allowed on typedef declaration" in a
                    rejected+=1
                    print("baseline rejection",source.name,target,mode,flush=True)
                    continue
                assert (d/"base.kir").read_bytes()==(d/"cand.kir").read_bytes(),d
                common=d/"input.kir"
                for v in ("base","cand"):
                    common.write_bytes((d/(v+".kir")).read_bytes())
                    f.assemble(common,mode,d/(v+".s"))
                assert (d/"base.kp").read_bytes()==(d/"cand.kp").read_bytes(),d
                assert (d/"base.s").read_bytes()==(d/"cand.s").read_bytes(),d
                count+=1
                print("identity",count,source.name,target,mode,flush=True)
                if target=="pdp6" and source in fixtures[:5]:
                    guest(d/"cand.s",d/"guest");guests+=1
    print("PASS",count,"KIR/KPCODE/assembly identities;",guests,"guest runs;",
          hints,"keyword records;",rejected,"identical baseline rejections; KPT bytes",sizes,flush=True)

if __name__=="__main__":
    main()
