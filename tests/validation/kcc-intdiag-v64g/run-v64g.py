#!/usr/bin/env python3
"""Verify identical streams across phase-specific source pruning."""
import concurrent.futures
import importlib.util
import os
from pathlib import Path
import tempfile

HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location(
    "lex_harness",HERE.parent/"kcc-lex-float-v63k/run-v63k.py")
f=importlib.util.module_from_spec(spec)
spec.loader.exec_module(f)
h=f.h
W=Path(tempfile.mkdtemp(prefix="kcc-intdiag-v64g.",dir=h.TMP))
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
           "--workdir",directory,"--name","intdiag-v64g","--expect","__test_exit=0",
           crt,asm,support/"exit-v1.s",support/"abort-v1.s"],
          h.BASE,directory.with_suffix(".log"))

# Independent mapping from the historical integer status bits.
messages={0:b"Integer constant too long",
          3:b"Binary constant cannot have digits other than 0 or 1",
          4:b"Octal constant cannot have '8' or '9'",
          5:b"Bad integer constant suffix",
          6:b"Invalid floating point constant",
          7:b"Integer constant overflow"}

def compare_tokens(old,new):
    assert old[:4]==b"KPTA" and new[:4]==b"KPTB"
    want=[]
    count=0
    for _,tag,p,_ in f.records(old):
        if tag in (14,251): # T_ICONST, old attribute integer diagnostic
            kind,mask=p[:2]
            end=12 if kind>=4 else 7
            for bit in range(8):
                if mask&(1<<bit):
                    if bit in (1,2):
                        msg=bytes([11+bit])+p[end:]
                    else:
                        msg=b"\x0b"+messages[bit]
                    want.append((252,msg))
            if tag==14:
                want.append((tag,p[:1]+p[2:end]))
                count+=1
        else:
            want.append((tag,p))
    got=[(tag,p) for _,tag,p,_ in f.records(new)]
    assert got==want, next(((i,x,y) for i,(x,y) in enumerate(zip(want,got)) if x!=y),(len(want),len(got)))
    return count

def diagnostics():
    import subprocess
    cases=[
        "int x=0x;", "int x=0b;", "int x=0b2;", "int x=09;",
        "int x=1UU;", "int x=0xg;", "int x=0xFFz;",
        "int x=68719476736;", "int x=2361183241434822606848ULL;",
        "int x="+"9"*260+";", "int x=0x"+"g"*260+";",
        "int x=0x; int y=09;", "int a[0b2];",
        'char *s="a" "b"; int x=0x;',
        "int [[ignored(0x,09,0b2,1UU)]] x;",
        "int __attribute__((unused(0x,09,0b2,1UU))) x;",
        "typedef int __attribute__((size(0x))) t;",
        "typedef int __attribute__((size(0b2))) t;",
        "typedef int __attribute__((size(6UU))) t;",
        "typedef int __attribute__((size(0xg))) t;",
        "typedef int __attribute__((aligned(0x))) t;",
        "int x=0;\nint y=0x;",
        "#define BAD 0x\nint x=BAD;",
        "#if 0\nint x=0x;\n#endif\nint y=0;",
        "int [[ignored(0x",
    ]
    total=0
    for i,source in enumerate(cases):
        d=W/("diag-%02d"%i);d.mkdir()
        src=d/"test.c";src.write_text(source+"\n",encoding="ascii")
        results=[];streams=[]
        for v in ("base","cand"):
            kp=d/"input.kpt";kir=d/"input.kir"
            f.cpp(src,v,"-n","pdp6",kp)
            streams.append(kp.read_bytes())
            cmd=[W/(v+"-parse"),"-Pgnu99","-n","-x=pdp6","-m=gas",
                 "-S",kp,"-o",kir]
            r=subprocess.run([str(x) for x in cmd],cwd=h.BASE,stdout=subprocess.PIPE,
                             stderr=subprocess.STDOUT,timeout=10)
            (d/(v+".log")).write_bytes(r.stdout)
            results.append((r.returncode,r.stdout))
        assert results[0]==results[1],(source,results)
        total+=compare_tokens(*streams)
        print("diagnostic",i,results[0][0],flush=True)

    src=W/"wire.c";src.write_text("int a=1; long long b=3LL; int c=0x;\n")
    a,b=W/"wire-a.kpt",W/"wire-b.kpt"
    f.cpp(src,"base","-n","pdp6",a)
    f.cpp(src,"cand","-n","pdp6",b)
    compare_tokens(a.read_bytes(),b.read_bytes())
    data=b.read_bytes()
    narrow=next(r for r in f.records(data) if r[1]==14 and r[2][0]<4)
    wide=next(r for r in f.records(data) if r[1]==14 and r[2][0]>=4)
    event=next(r for r in f.records(data) if r[1]==252)
    malformed=[]
    p=narrow[2]
    malformed.extend((narrow,x) for x in (b"",p[:-1],bytes([6])+p[1:],
                                          p[:1]+bytes([16])+p[2:],p+b"x"))
    p=wide[2]
    malformed.extend((wide,x) for x in (p[:-1],p[:1]+bytes([8])+p[2:],
                                        p[:6]+bytes([16])+p[7:]))
    malformed.extend((event,x) for x in (b"",bytes([14]),bytes([11]),
                                        bytes([12,65,0,66]),bytes([13,0])))
    for i,((start,tag,p,end),bad) in enumerate(malformed):
        kp=W/("bad%d.kpt"%i)
        kp.write_bytes(data[:start]+bytes([tag])+len(bad).to_bytes(2,"big")+bad+data[end:])
        kir=kp.with_suffix(".kir")
        f.parse(kp,"cand","-n","pdp6",kir,fail=True)
        assert "Corrupt" in kir.with_suffix(".parse.log").read_text()
    for v,kp in (("base",b),("cand",a)):
        f.parse(kp,v,"-n","pdp6",W/("mixed-"+v+".kir"),fail=True)
    print("PASS",len(cases),"diagnostic comparisons;",total,
          "integer records;",len(malformed),"malformed records; two incompatible versions",flush=True)

def main():
    print("evidence:",W,flush=True)
    jobs=[(v+"-"+phase,src,phase) for v,src in (("base",h.BASE),("cand",h.CAND))
          for phase in ("cpp","parse","gen","opt")]
    with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
        list(pool.map(h.build,jobs))
    diagnostics()
    fixtures=[HERE.parent/"kcc-packed-v63d"/n for n in ("fixture-v63d.c","abi-v63d.c")]
    fixtures += [HERE.parent/"kcc-packed-v63e/scalar-v63e.c",
                 HERE.parent/"kcc-lex-align-v63m/quoted-v63m.c",
                 HERE.parent/"kcc-lex-align-v63m/string-v63m.c",
                 HERE.parent/"kcc-lex-int-v63l/fixture-v63l.c"]
    fixtures += [regression/n for n in (
        "kcc-wide-literal-v36b.c","kcc-size-attribute-v61n.c",
        "kcc-wide-field-boundaries-v61i.c","kcc-string-pool-v60w.c",
        "kcc-wide-constant-leaves-v61u.c","kcc-target-fp-constants-v62c.c")]
    count=guests=ints=0; sizes=[0,0]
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
                old,new=(d/"base.kpt").read_bytes(),(d/"cand.kpt").read_bytes()
                ints+=compare_tokens(old,new)
                sizes[0]+=len(old); sizes[1]+=len(new)
                for suffix in (".kir",".kp",".s"):
                    assert (d/("base"+suffix)).read_bytes()==(d/("cand"+suffix)).read_bytes(),(d,suffix)
                count+=1
                print("identity",count,source.name,target,mode,flush=True)
                if target=="pdp6" and source in fixtures[:6]:
                    guest(d/"cand.s",d/"guest");guests+=1
    print("PASS",count,"KIR/KPCODE/assembly identities;",guests,"guest runs;",ints,"integer records; KPT bytes",sizes,flush=True)

if __name__=="__main__":
    main()
