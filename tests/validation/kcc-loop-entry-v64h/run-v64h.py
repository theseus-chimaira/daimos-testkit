#!/usr/bin/env python3
"""Verify identical streams across phase-specific source pruning."""
import concurrent.futures
import importlib.util
import os
from pathlib import Path
import tempfile
import subprocess

HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location(
    "lex_harness",HERE.parent/"kcc-lex-float-v63k/run-v63k.py")
f=importlib.util.module_from_spec(spec)
spec.loader.exec_module(f)
h=f.h
W=Path(tempfile.mkdtemp(prefix="kcc-loop-entry-v64h.",dir=h.TMP))
f.W=h.WORK=W
regression=f.regression
support=f.support

def guest(asm,directory):
    p10run=Path(os.environ["PDP10_PREFIX"])/"bin/p10run"
    crt=support/"crt0-upstream-v1.s"
    if "__test_exit:" in asm.read_text():
        crt=f.root/"misc/kcc-regression/semantic-crt0.s"
    h.run([p10run,"--machine","pdp6","--mode","deposit",
           "--exec-mode","step","--step-limit","3000000","--timeout","35",
           "--workdir",directory,"--name","loop-entry-v64h","--expect","__test_exit=0",
           crt,asm,support/"exit-v1.s",support/"abort-v1.s"],
          h.BASE,directory.with_suffix(".log"))

def records(data,version):
    assert data[:4]==("KIR%d"%version).encode("ascii")
    assert int.from_bytes(data[4:9],"big")==version
    i=9
    while i<len(data):
        kind=int.from_bytes(data[i:i+5],"big")
        n=int.from_bytes(data[i+5:i+10],"big")
        end=i+10+5*n
        assert end<=len(data)
        yield i,kind,[int.from_bytes(data[j:j+5],"big")
                      for j in range(i+10,end,5)],end
        i=end
    assert i==len(data)

ENTRY=0o40000
QUERY=0o2000

def compare_kir(a,b,mode):
    old=list(records(a,3));new=list(records(b,4))
    assert len(old)==len(new)
    entries=cleared=0
    for (_,k,x,_),(_,l,y,_) in zip(old,new):
        assert k==l
        if k==4:
            if x[2]!=y[2]:
                assert mode=="-O"
                if y[2]&ENTRY and not x[2]&ENTRY:
                    assert y[6]==FOR
                    y[2]&=~ENTRY
                    entries+=1
                if x[2]&QUERY and not y[2]&QUERY:
                    assert y[6]==QQUERY
                    y[2]|=QUERY
                    cleared+=1
        assert x==y,(k,x,y)
    return entries,cleared

def opcodes():
    src=W/"ops.c";src.write_text('#include "cc.h"\n#include <stdio.h>\n'
        'int main(void){printf("%d %d\\n",Q_FOR,Q_QUERY);return 0;}\n')
    # Write a C newline escape, not a literal backslash-n in the result.
    src.write_text(src.read_text().replace('\\\\n",','\\n",'))
    subprocess.run(["cc","-DHOST_DAIMOS=1","-DHOST_UNIX=0","-DKCC_PHASE_PARSE=1","-I"+str(h.CAND),src,"-o",W/"ops"],check=True)
    return tuple(map(int,subprocess.check_output([W/"ops"],text=True).split()))

def focused():
    src=W/"focus.c";src.write_bytes((HERE/"fixture-v64h.c").read_bytes())
    for mode in ("-O","-n"):
        d=W/("focus-"+mode[1:]);d.mkdir()
        kp=d/"input.kpt";kir=d/"input.kir"
        f.cpp(src,"cand",mode,"pdp6",kp)
        f.parse(kp,"cand",mode,"pdp6",kir)
        flags=[bool(w[2]&ENTRY) for _,k,w,_ in records(kir.read_bytes(),4)
               if k==4 and w[6]==FOR]
        expected=[True,True,True,False,False,False,False,False,False,True,True]
        assert flags==(expected if mode=="-O" else [False]*len(expected)),flags
        h.run([W/"cand-gen",*(["-n"] if mode=="-n" else []),kir,
               "-R="+str(d/"out.kp")],h.BASE,d/"gen.log")
        h.run([W/"cand-opt",d/"out.kp","-R="+str(d/"out.s")],h.BASE,d/"opt.log")
        guest(d/"out.s",d/"guest")
        print("PASS focused loop flags and PDP-6 execution",mode,flags,flush=True)
    # This source is intentionally undefined if executed.  Compilation
    # itself must not crash or claim that entry is proved.
    src=W/"zero.c";src.write_text("int f(void){int i;for(i=0;1/i;++i)return i;return 0;}\n")
    kp=W/"zero.kpt";kir=W/"zero.kir"
    f.cpp(src,"cand","-O","pdp6",kp);f.parse(kp,"cand","-O","pdp6",kir)
    assert not any(w[2]&ENTRY for _,k,w,_ in records(kir.read_bytes(),4) if k==4)
    h.run([W/"cand-gen",kir,"-R="+str(W/"zero.kp")],h.BASE,W/"zero-gen.log")
    print("PASS zero divisor compilation",flush=True)
    # KIR versions must not mix. A proof bit on a non-loop is invalid.
    data=(W/"focus-O/input.kir").read_bytes()
    start,kind,words,end=next(r for r in records(data,4) if r[1]==4 and r[2][6]!=FOR)
    words[2]|=ENTRY
    bad=W/"bad.kir";bad.write_bytes(data[:start]+b"".join(v.to_bytes(5,"big") for v in [kind,len(words),*words])+data[end:])
    h.run([W/"cand-gen",bad,"-R="+str(W/"bad.kp")],h.BASE,W/"bad.log",fail=True)
    old=W/"old.kir";old.write_bytes(b"KIR3"+(3).to_bytes(5,"big")+data[9:])
    h.run([W/"cand-gen",old,"-R="+str(W/"old.kp")],h.BASE,W/"old.log",fail=True)
    h.run([W/"base-gen",W/"focus-O/input.kir","-R="+str(W/"mixed.kp")],h.BASE,W/"mixed.log",fail=True)
    print("PASS malformed proof flag and two version rejections",flush=True)

def main():
    global FOR,QQUERY
    FOR,QQUERY=opcodes()
    print("evidence:",W,flush=True)
    jobs=[(v+"-"+phase,src,phase) for v,src in (("base",h.BASE),("cand",h.CAND))
          for phase in ("cpp","parse","gen","opt")]
    with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
        list(pool.map(h.build,jobs))
    focused()
    fixtures=[HERE.parent/"kcc-packed-v63d"/n for n in ("fixture-v63d.c","abi-v63d.c")]
    fixtures += [HERE.parent/"kcc-packed-v63e/scalar-v63e.c",
                 HERE.parent/"kcc-lex-align-v63m/quoted-v63m.c",
                 HERE.parent/"kcc-lex-align-v63m/string-v63m.c",
                 HERE.parent/"kcc-lex-int-v63l/fixture-v63l.c"]
    fixtures += [regression/n for n in (
        "kcc-wide-literal-v36b.c","kcc-size-attribute-v61n.c",
        "kcc-wide-field-boundaries-v61i.c","kcc-string-pool-v60w.c",
        "kcc-wide-constant-leaves-v61u.c","kcc-target-fp-constants-v62c.c")]
    count=guests=changed=entries=cleared=0
    fixtures += [HERE.parent/"kcc-attrscan-v63t/fixture-v63t.c",
                 HERE.parent/"kcc-keywords-v63s/fixture-v63s.c"]
    for target in ("pdp6","ki10"):
        sources=fixtures+sorted(h.BASE.glob("*.c")) if target=="pdp6" else fixtures
        for source in sources:
            for mode in ("-O","-n"):
                d=W/("case-%03d"%(count+1));d.mkdir()
                src=source
                if len(str(src))>102:
                    src=d/"src.c";src.write_bytes(source.read_bytes())
                for v in ("base","cand"):
                    kpt=d/(v+".kpt");kir=d/(v+".kir")
                    kp=d/(v+".kp");asm=d/(v+".s")
                    f.cpp(src,v,mode,target,kpt)
                    f.parse(kpt,v,mode,target,kir)
                    # The module-begin record embeds the KIR filename.
                    # Give both producers the same path for a true wire comparison.
                    common_kir=d/"input.kir"
                    common_kir.write_bytes(kir.read_bytes())
                    h.run([W/(v+"-gen"),*(["-n"] if mode=="-n" else []),
                           common_kir,"-R="+str(kp)],h.BASE,d/(v+".gen.log"))
                    h.run([W/(v+"-opt"),kp,"-R="+str(asm)],
                          h.BASE,d/(v+".opt.log"))
                assert (d/"base.kpt").read_bytes()==(d/"cand.kpt").read_bytes()
                e,c=compare_kir((d/"base.kir").read_bytes(),(d/"cand.kir").read_bytes(),mode)
                entries+=e;cleared+=c
                diffs=[suffix for suffix in (".kp",".s")
                       if (d/("base"+suffix)).read_bytes()!=(d/("cand"+suffix)).read_bytes()]
                if diffs:
                    assert mode=="-O",(d,diffs)
                    changed+=1
                    print("changed",source.name,target,e,c,diffs,flush=True)
                count+=1
                print("identity",count,source.name,target,mode,flush=True)
                if target=="pdp6" and source in fixtures[:6]:
                    guest(d/"cand.s",d/"guest");guests+=1
    print("PASS",count,"KPT/KIR annotation comparisons;",count-changed,"unchanged backend pairs;",changed,"changed;",entries,"loop proofs;",cleared,"cleared query marks;",guests,"corpus guest runs",flush=True)

if __name__=="__main__":
    main()
