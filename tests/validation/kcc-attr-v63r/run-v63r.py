#!/usr/bin/env python3
"""KPT8 attribute hints: independent spellings, diagnostics and phase identity."""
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
W=Path(tempfile.mkdtemp(prefix="kcc-attr-v63r.",dir=h.TMP))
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
    assert a[:4]==b"KPT7" and b[:4]==b"KPT8"
    x=list(f.records(a)); y=list(f.records(b))
    assert len(x)==len(y)
    hints=0
    for (_,tag,p,_),(_,kind,q,_) in zip(x,y):
        expected=classes.get(p,0) if tag==ident else 0
        if expected:
            assert kind==254 and q==bytes([expected])+p,(tag,p,kind,q)
            hints+=1
        else:
            assert tag==kind and p==q,(tag,p,kind,q)
    return hints

def oracle():
    src=W/"spellings.c"
    names=list(classes)+[b"__packed",b"packed__",b"__packed___",
                         b"packed_extra",b"no",b"__unknown__",b"PACKED"]
    src.write_bytes(b" ".join(names)+b"\n")
    a,b=W/"oracle-base.kpt",W/"oracle-cand.kpt"
    f.cpp(src,"base","-O","pdp6",a)
    f.cpp(src,"cand","-O","pdp6",b)
    ident=next(tag for _,tag,p,_ in f.records(a.read_bytes()) if p==b"noreturn")
    assert compare_tokens(a.read_bytes(),b.read_bytes(),ident)==len(classes)
    print("PASS",len(classes),"recognized spellings and 7 near misses",flush=True)
    return ident

def diagnostics(ident):
    cases=[
        ("int __attribute__((weak)) x;","GNU attribute weak is not supported",True),
        ("int __attribute__((__alias__(\"x\"))) x;","GNU attribute __alias__ is not supported",True),
        ("int __attribute__((foo_bar)) x;","Unknown GNU attribute foo_bar ignored",False),
        ("int __attribute__((unused(0x))) x;",None,False),
        ("typedef int __attribute__((size(5))) t;","Invalid PDP-10 size attribute width",True),
        ("typedef int __attribute__((size(6),size(7))) t;","Conflicting PDP-10 size attributes",True),
        ("typedef int __attribute__((size(6+1))) t;","PDP-10 size attribute requires one integer literal",True),
        ("int __attribute__ x;","Bad __attribute__ syntax",True),
    ]
    for i,(source,msg,fail) in enumerate(cases):
        src=W/("diag%d.c"%i);src.write_text(source+"\n")
        a,b=W/("diag%d-base.kpt"%i),W/("diag%d-cand.kpt"%i)
        for v,kp in (("base",a),("cand",b)):
            f.cpp(src,v,"-n","pdp6",kp)
            kir=kp.with_suffix(".kir")
            f.parse(kp,v,"-n","pdp6",kir,fail=fail)
            log=kir.with_suffix(".parse.log").read_text()
            if msg: assert msg in log,(v,msg,log)
            else: assert "Illegal hex" not in log,log
        compare_tokens(a.read_bytes(),b.read_bytes(),ident)
    data=b.read_bytes()
    # Use a valid attribute record from a successful fixture.
    src=W/"valid.c";src.write_text("int __attribute__((unused)) x;\n")
    a,b=W/"valid-base.kpt",W/"valid-cand.kpt"
    f.cpp(src,"base","-n","pdp6",a);f.cpp(src,"cand","-n","pdp6",b)
    data=b.read_bytes()
    start,tag,payload,end=next(r for r in f.records(data) if r[1]==254)
    for i,p in enumerate((b"",b"\x01",b"\x00unused",b"\x08unused",b"\x01u\0x",b"\x01`u`")):
        bad=W/("bad%d.kpt"%i)
        bad.write_bytes(data[:start]+bytes([tag])+len(p).to_bytes(2,"big")+p+data[end:])
        kir=bad.with_suffix(".kir")
        f.parse(bad,"cand","-n","pdp6",kir,fail=True)
        assert "Corrupt attribute identifier hint" in kir.with_suffix(".parse.log").read_text()
    for v,kp in (("base",b),("cand",a)):
        f.parse(kp,v,"-n","pdp6",W/("mixed-"+v+".kir"),fail=True)
    print("PASS",len(cases),"diagnostic cases, six malformed hints, two version rejections",flush=True)

def guest(asm,directory):
    h.run([Path(os.environ["PDP10_PREFIX"])/"bin/p10run","--machine","pdp6",
           "--mode","deposit","--exec-mode","step","--step-limit","3000000",
           "--timeout","35","--workdir",directory,"--name","attr-v63r",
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
    fixtures=[HERE/"fixture-v63r.c",HERE.parent/"kcc-lex-align-v63m/quoted-v63m.c",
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
                if target=="pdp6" and source in fixtures[:4]:
                    guest(d/"cand.s",d/"guest");guests+=1
    print("PASS",count,"KIR/KPCODE/assembly identities;",guests,"guest runs;",
          hints,"attribute hints;",rejected,"identical baseline rejections; KPT bytes",sizes,flush=True)

if __name__=="__main__":
    main()
