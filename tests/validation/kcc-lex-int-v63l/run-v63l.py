#!/usr/bin/env python3
"""KPT6 integer decoding: independent target-width oracle and phase tests."""
import concurrent.futures
import importlib.util
import os
from pathlib import Path
import random
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location(
    "lex_harness", HERE.parent / "kcc-lex-float-v63k/run-v63k.py")
f = importlib.util.module_from_spec(spec)
spec.loader.exec_module(f)
h = f.h
W = Path(tempfile.mkdtemp(prefix="kcc-lex-v63l.", dir=h.TMP))
f.W = h.WORK = W
regression = f.regression
support = f.support

def compare_tokens(old, new):
    assert old[:4] == b"KPT5" and new[:4] == b"KPT6"
    old = list(f.records(old))
    new = list(f.records(new))
    assert len(old) == len(new)
    count = 0
    for (_,tag,payload,_), (_,kind,raw,_) in zip(old,new):
        assert tag == kind
        if raw == payload:
            continue
        assert raw[0] <= 5 and raw[1] == 0, (payload, raw)
        prefix = 12 if raw[0] >= 4 else 7
        assert raw[prefix:] == payload
        assert raw[2] <= (7 if prefix == 12 else 15)
        if prefix == 12:
            assert raw[7] <= 15
        count += 1
    return count

def oracle():
    rng = random.Random(6312)
    cases = []
    small = [0,1,7,8,15,16,2**18-1,2**18,2**31-1,
             2**31,2**35-1,2**35,2**36-1]
    wide = small + [2**36,2**63-1,2**63,2**69,2**70-1,2**70,2**71-1]
    for base in (2,8,10,16):
        for suffix in ("","U","L","UL","LU","LL","ULL","LLU"):
            iswide = suffix.count("L") == 2
            values = (wide if iswide else small) + [
                rng.randrange(1 << (71 if iswide else 36)) for _ in range(20)]
            for v in values:
                s = {2: lambda: "0b"+format(v,"b"),
                     8: lambda: "0"+format(v,"o"),
                     10: lambda: str(v),
                     16: lambda: "0x"+format(v,"x")}[base]() + suffix
                uns = "U" in suffix
                if iswide:
                    kind = 5 if uns or v >= 2**70 else 4
                elif "L" in suffix:
                    kind = 3 if uns or v >= 2**35 else 2
                elif uns:
                    kind = 1
                elif v >= 2**35:
                    kind = 3 if base == 10 else 1
                else:
                    kind = 0
                low = v & ((1<<35)-1) if iswide else v
                high = v >> 35 if iswide else 0
                cases.append((s,kind,low,high))
    src=W/"oracle.c"
    src.write_text("\n".join("unsigned long long a%d = %s;"%(i,s)
                  for i,(s,_,_,_) in enumerate(cases))+"\n",encoding="ascii")
    old,new=W/"oracle-old.kpt",W/"oracle-new.kpt"
    f.cpp(src,"base","-O","pdp6",old)
    f.cpp(src,"cand","-O","pdp6",new)
    actual=[]
    for (_,tag,payload,_), (_,kind,raw,_) in zip(f.records(old.read_bytes()),f.records(new.read_bytes())):
        assert tag==kind
        if raw==payload: continue
        assert raw[1]==0,(payload,raw)
        prefix=12 if raw[0]>=4 else 7
        actual.append((payload.decode("ascii"),raw[0],
                       int.from_bytes(raw[2:7],"big"),
                       int.from_bytes(raw[7:12],"big") if prefix==12 else 0))
        assert raw[prefix:]==payload
    assert len(actual)==len(cases)
    for got,want in zip(actual,cases):
        assert got==want,(got,want)
    print("PASS",len(cases),"independent integer literal images and suffix types",flush=True)

def diagnostics():
    cases=[
        ("int v=09;","Octal constant cannot have"),
        ("int v=0b102;","Binary constant cannot have"),
        ("int v=0x;","Illegal hex const"),
        ("int v=0b;","Illegal binary const"),
        ("int v=1UU;","Bad integer constant suffix"),
        ("int v=68719476736;","Integer constant overflow"),
        ("unsigned long v=0x1000000000UL;","Integer constant overflow"),
        ("unsigned long long v=2361183241434822606848ULL;","Integer constant overflow"),
        ("unsigned long long v=0x800000000000000000ULL;","Integer constant overflow"),
        ("int v="+"1"*256+";","Integer constant too long"),
        ("int __attribute__((unused(68719476736))) v;",None),
    ]
    for i,(source,message) in enumerate(cases):
        src=W/("diag%d.c"%i)
        src.write_text(source+"\n",encoding="ascii")
        kpt=W/("diag%d.kpt"%i)
        kir=kpt.with_suffix(".kir")
        f.cpp(src,"cand","-n","pdp6",kpt)
        f.parse(kpt,"cand","-n","pdp6",kir,fail=message is not None)
        if message:
            assert message in kir.with_suffix(".parse.log").read_text(),kir
    cand=W/"oracle-new.kpt"
    base=W/"oracle-old.kpt"
    data=cand.read_bytes()
    for (a,tag,raw,b),(_,_,payload,_) in zip(f.records(data),f.records(base.read_bytes())):
        if raw!=payload:
            break
    variants=[raw[:6],bytes([9])+raw[1:],raw[:2]+bytes([16])+raw[3:],
              raw[:7]+b"\x00",bytes([4])+raw[1:]]
    for i,bad in enumerate(variants):
        kp=W/("bad%d.kpt"%i)
        kp.write_bytes(data[:a]+bytes([tag])+len(bad).to_bytes(2,"big")+bad+data[b:])
        f.parse(kp,"cand","-n","pdp6",kp.with_suffix(".kir"),fail=True)
        assert "Corrupt integer token" in kp.with_suffix(".parse.log").read_text()
    for ver,kp in (("base",cand),("cand",base)):
        f.parse(kp,ver,"-n","pdp6",W/("mixed-"+ver+".kir"),fail=True)
    print("PASS",len(cases),"diagnostic cases; five malformed records; two incompatible versions",flush=True)

def guest(asm, directory, expect_failure=False):
    p10run=Path(os.environ["PDP10_PREFIX"])/"bin/p10run"
    runtime = []
    text = asm.read_text()
    if "__kcc_floatdidf" in text or "__kcc_fixdfdi" in text:
        runtime.append(h.CAND/"runtime/libc/kcc-libc-dimode-float-pdp6-v1.s")
    if any(name in text for name in ("__kcc_fixdfsi","__kcc_floatsidf",
            "__kcc_fixunsdfsi","__kcc_floatunsidf","__kcc_fixunssfsi",
            "__kcc_floatunssisf","__kcc_floatsisf","__kcc_fixsfsi")):
        runtime.extend(h.CAND/("runtime/libc/"+name) for name in
            ("kcc-libc-fp36-pdp6-v1.s","kcc-libc-fp36-signed-df-pdp6-v1.s"))
    if "__kcc_df" in text:
        runtime.extend(h.CAND/("runtime/kccrt-df"+op+"-v62a.s")
                       for op in ("core","add","mul","div"))
    h.run([p10run,"--machine","pdp6","--mode","deposit",
           "--exec-mode","step","--step-limit","3000000","--timeout","35",
           "--workdir",directory,"--name","lex-v63l","--expect","__test_exit=0",
           support/"crt0-upstream-v1.s",asm,*runtime,support/"exit-v1.s",support/"abort-v1.s"],
          h.BASE,directory.with_suffix(".log"),fail=expect_failure)
    if expect_failure:
        assert "__test_exit: got 000000000001" in directory.with_suffix(".log").read_text()

def main():
    print("evidence:",W,flush=True)
    jobs=[(v+"-"+phase,src,phase) for v,src in (("base",h.BASE),("cand",h.CAND)) for phase in ("cpp","parse")]
    jobs += [("gen",h.CAND,"gen"),("opt",h.CAND,"opt")]
    with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
        list(pool.map(h.build,jobs))
    oracle()
    diagnostics()
    fixtures=[HERE/"fixture-v63l.c"]+[regression/n for n in (
        "kcc-wide-constant-leaves-v61u.c","kcc-wide-constant-mul-v60h.c",
        "kcc-wide-narrow-constant-v61g.c","kcc-wide-cast-oracle-v59r.c",
        "kcc-wide-shift-boundary-v61t.c","kcc-wide-field-boundaries-v61i.c",
        "kcc-size-attribute-v61n.c","kcc-wide-literal-v36b.c",
        "kcc-target-fp-constants-v62c.c","kcc-wide-abi-boundaries-v38.c")]
    count=exact=identical=guests=ints=0
    sizes=[0,0]
    for target in ("pdp6","ki10"):
        sources=fixtures+sorted(h.BASE.glob("*.c")) if target=="pdp6" else fixtures
        for source in sources:
            for mode in ("-O","-n"):
                d=W/("case-%03d"%(count+1))
                d.mkdir()
                src=source
                if len(str(src))>102:
                    src=d/"src.c"
                    src.write_bytes(source.read_bytes())
                for idx,v in enumerate(("base","cand")):
                    kpt=d/(v+".kpt")
                    kir=d/(v+".kir")
                    f.cpp(src,v,mode,target,kpt)
                    f.parse(kpt,v,mode,target,kir)
                    f.assemble(kir,mode,d/(v+".s"))
                    sizes[idx]+=kpt.stat().st_size
                ints+=compare_tokens((d/"base.kpt").read_bytes(),(d/"cand.kpt").read_bytes())
                kirsame=(d/"base.kir").read_bytes()==(d/"cand.kir").read_bytes()
                same=(d/"base.s").read_bytes()==(d/"cand.s").read_bytes()
                exact+=kirsame
                identical+=same
                count+=1
                print("identity" if same else "changed",count,source.name,target,mode,
                      "KIR" if kirsame else "changed-KIR",flush=True)
                if target=="pdp6" and source in fixtures:
                    guest(d/"cand.s",d/"guest-cand")
                    guests+=1
                    if source==fixtures[0]:
                        guest(d/"base.s",d/"guest-base",expect_failure=True)
                    elif not same:
                        guest(d/"base.s",d/"guest-base")
                        guests+=1
    print("PASS",count,"pairs;",identical,"assembly identities;",exact,"KIR identities;",
          guests,"guest runs;",ints,"converted tokens; KPT bytes",sizes,flush=True)

if __name__=="__main__":
    main()
