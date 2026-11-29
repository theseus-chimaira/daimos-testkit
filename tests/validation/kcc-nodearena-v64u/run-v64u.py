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
W=Path(tempfile.mkdtemp(prefix="kcc-nodearena-v64u.",dir=h.TMP))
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
           "--workdir",directory,"--name","nodearena-v64u","--expect","__test_exit=0",
           crt,asm,support/"exit-v1.s",support/"abort-v1.s",
           *([h.CAND/"runtime/kccrt-dfadd-v62a.s",h.CAND/"runtime/kccrt-dfcore-v62a.s",
              h.CAND/"runtime/kccrt-dfdiv-v62a.s",h.CAND/"runtime/kccrt-dfmul-v62a.s"]
             if "fixture-v64t" in directory.name else [])],
          h.BASE,directory.with_suffix(".log"))

def main():
    print("evidence:",W,flush=True)
    jobs=[(v+"-"+phase,src,phase) for v,src in (("base",h.BASE),("cand",h.CAND))
          for phase in ("cpp","parse","gen","opt")]
    with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
        list(pool.map(h.build,jobs))
    fixtures=[HERE.parent/"kcc-packed-v63d"/n for n in ("fixture-v63d.c","abi-v63d.c")]
    fixtures += [HERE.parent/"kcc-packed-v63e/scalar-v63e.c",
                 HERE.parent/"kcc-lex-align-v63m/quoted-v63m.c",
                 HERE.parent/"kcc-lex-align-v63m/string-v63m.c",
                 HERE.parent/"kcc-lex-int-v63l/fixture-v63l.c"]
    fixtures += [regression/n for n in (
        "kcc-wide-literal-v36b.c","kcc-size-attribute-v61n.c",
        "kcc-wide-field-boundaries-v61i.c","kcc-string-pool-v60w.c",
        "kcc-wide-constant-leaves-v61u.c","kcc-target-fp-constants-v62c.c")]
    fixtures += [HERE.parent/"kcc-arith-v64t/fixture-v64t.c"]
    fixtures += [regression/n for n in (
        "divmod-si-edge.c","divmod-si-signed.c","divmod-si-unsigned.c",
        "kcc-byte-cast-load-v62g.c","kcc-byte-cast-packed-v62g.c",
        "kcc-integral-bitfield-v60m.c","kcc-wide-cast-oracle-v59r.c",
        "kcc-wide-shift-boundary-v61t.c","kcc-wide-mul-pressure-v59i.c",
        "kcc-df-full-arithmetic-v62a.c","pdp10-wide-arithmetic-operators-v1.c")]
    fixtures += [regression/n for n in (
        "kcc-vla-parameter-bounds-v61w.c","kcc-static-pointer-cast-offset-v61c.c")
        if (regression/n).exists()]
    large=W/"arena-v64u.c"
    large.write_text("int main(void){int x=0;"+"".join(
        "x+=%d;"%(i%7) for i in range(420))+"return x!=1260;}\n")
    fixtures.append(large)
    count=guests=wire_same=0
    sample=None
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
                for suffix in (".kpt",".kir",".kp",".s"):
                    assert (d/("base"+suffix)).read_bytes()==(d/("cand"+suffix)).read_bytes(),(d,suffix)
                if source==large and target=="pdp6":
                    guest(d/"cand.s",d/"arena-guest");guests+=1
                    sample=d/"input.kir"
                wire_same += (d/"base.kp").read_bytes()==(d/"cand.kp").read_bytes()
                count+=1
                print("identity",count,source.name,target,mode,flush=True)
                if target=="pdp6" and (source in fixtures[:6] or source.name=="fixture-v64t.c"):
                    guest(d/"cand.s",d/("fixture-v64t-guest" if source.name=="fixture-v64t.c" else "guest"));guests+=1
    # Corrupt node records in an actual KIR graph. All failures must
    # produce a normal nonzero exit rather than a signal.
    data=sample.read_bytes()
    assert data[:4]==b"KIR6"
    pos=9; recs=[]
    while pos<len(data):
        kind=int.from_bytes(data[pos:pos+5],"big")
        n=int.from_bytes(data[pos+5:pos+10],"big")
        end=pos+10+5*n
        words=[int.from_bytes(data[i:i+5],"big") for i in range(pos+10,end,5)]
        recs.append((pos,kind,words,end))
        pos=end
    first=next(r for r in recs if r[1]==4)
    second=next(r for r in recs if r[1]==4 and r[0]>first[0])
    header=next(r for r in recs if r[1]==1)
    mutants=[]
    for rec,index,value in ((second,0,first[2][0]),(first,0,0),
                            (first,1,1<<35),(first,6,0),
                            (first,11,9),(header,3,1<<35)):
        off,kind,words,end=rec
        bad=words[:];bad[index]=value
        mutants.append(data[:off]+h.wire_record(kind,bad)+data[end:])
    # Node records need not be in discovery order: swap two of them.
    off,_,_,end=first
    off2,_,_,end2=second
    swapped=data[:off]+data[off2:end2]+data[end:off2]+data[off:end]+data[end2:]
    kp=W/"swapped.kir";kp.write_bytes(swapped)
    h.run([W/"cand-gen","-n",kp,"-R="+str(W/"swapped.kp")],h.BASE,W/"swapped.log")
    h.run([W/"cand-opt",W/"swapped.kp","-R="+str(W/"swapped.s")],h.BASE,W/"swapped-opt.log")
    # Module header embeds input filename, so compare actual assembly.
    assert (W/"swapped.s").read_bytes()==(sample.parent/"cand.s").read_bytes()
    for i,bad in enumerate(mutants):
        kp=W/("bad-%d.kir"%i);kp.write_bytes(bad)
        with kp.with_suffix(".log").open("wb") as log:
            result=subprocess.run([W/"cand-gen",kp,"-R="+str(kp.with_suffix(".kp"))],
                                  cwd=h.BASE,stdout=log,stderr=log)
        assert result.returncode==1,(kp,result.returncode)
    print("PASS",count,"KPT/KIR/assembly identities;",wire_same,"identical KPCODE streams;",guests,"guest runs; six malformed node/header tests and reordered records",flush=True)

if __name__=="__main__":
    main()
