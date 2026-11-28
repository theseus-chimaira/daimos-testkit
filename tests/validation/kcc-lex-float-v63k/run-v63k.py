#!/usr/bin/env python3
"""KPT5 floating literals: exact target words, diagnostics and phase identity."""
import concurrent.futures
import importlib.util
import os
from pathlib import Path
import re
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location(
    "phase_harness", HERE.parent / "kcc-kopt-wide-v63a/run-v63a.py")
h = importlib.util.module_from_spec(spec)
spec.loader.exec_module(h)
h.WORK = Path(tempfile.mkdtemp(prefix="kcc-lex-v63k.", dir=h.TMP))
W = h.WORK
root = h.STUB.parent.parent.parent
support = root / "support"
regression = root / "tests/semantic/regression"

def records(data):
    pos = 4
    while pos < len(data):
        start = pos
        tag = data[pos]
        pos += 1
        if tag == 255:
            pos += 12
        n = int.from_bytes(data[pos:pos+2], "big")
        pos += 2
        end = pos+n
        assert end <= len(data)
        yield start, tag, data[pos:end], end
        pos = end

def cpp(src, version, mode, target, out, dialect="-Pgnu99"):
    args = [W / (version+"-cpp"), dialect, mode, "-x="+target,
            "-m=gas", "-DHOST_DAIMOS=1", "-DHOST_UNIX=0",
            "-Iself/include/", "-Hself/include/",
            "-I"+str(support/"common"), "-I"+str(support/"include"),
            "-I"+str(src.parent), src]
    with out.open("wb") as stream:
        h.run(args, h.BASE, out.with_suffix(".cpp.log"), stdout=stream)

def parse(kpt, version, mode, target, kir, dialect="-Pgnu99", fail=False):
    h.run([W/(version+"-parse"), dialect, mode, "-x="+target,
           "-m=gas", "-S", kpt, "-o", kir],
          h.BASE, kir.with_suffix(".parse.log"), fail=fail)

def assemble(kir, mode, asm):
    kp=asm.with_suffix(".kp")
    flag=["-n"] if mode=="-n" else []
    h.run([W/"gen", *flag, kir, "-R="+str(kp)], h.BASE, kp.with_suffix(".gen.log"))
    h.run([W/"opt", kp, "-R="+str(asm)], h.BASE, asm.with_suffix(".opt.log"))

def compare_tokens(old, new):
    assert old[:4]==b"KPT4" and new[:4]==b"KPT5"
    old=list(records(old)); new=list(records(new))
    assert len(old)==len(new)
    floats=0
    for (_,tag,payload,_), (_,kind,raw,_) in zip(old,new):
        assert tag==kind
        if raw!=payload:
            assert len(raw)==13 and raw[0]<=2 and raw[1]<=3 and raw[2]<=1
            assert raw[3]<16 and raw[8]<16
            floats+=1
    return floats

def oracle():
    spec=importlib.util.spec_from_file_location("oracle",root/"misc/kcc-regression/test-kcc-exact-fp-v62c.py")
    o=importlib.util.module_from_spec(spec)
    spec.loader.exec_module(o)
    ds,fs,_=o.make_cases("pdp6")
    # Positive direct literal tokens only; signs and folded expressions
    # are separate parser operations. Keep the independent rational oracle.
    cases=[]
    for group,kind in ((ds,0),(fs,1)):
        for spelling,words in group:
            if re.fullmatch(r"(?:[0-9][0-9.eE+\-]*|0[xX][0-9a-fA-F.]+[pP][+\-]?[0-9]+)[fF]?", spelling) and not spelling.startswith("-"):
                if not any(x in spelling for x in ("+", "-")) or re.search(r"[eEpP][+\-][0-9]+$",spelling):
                    cases.append((spelling,kind,words))
    # Include long double and zero cases not present in the oracle's arrays.
    cases.extend([("1.5L",2,o.image(o.Fraction(3,2))),
                  ("0.0F",1,(0,)),("0.0",0,(0,0)),
                  ("0x1p-200",0,(0,0))])
    src=W/"oracle.c"
    src.write_text("\n".join("double a%d = %s;"%(i,s) for i,(s,_,_) in enumerate(cases))+"\n",encoding="ascii")
    old,new=W/"oracle-old.kpt",W/"oracle-new.kpt"
    cpp(src,"base","-O","pdp6",old)
    cpp(src,"cand","-O","pdp6",new)
    actual=[]
    for (_,tag,payload,_), (_,kind,raw,_) in zip(records(old.read_bytes()),records(new.read_bytes())):
        assert tag==kind
        if raw==payload: continue
        assert len(raw)==13 and raw[1]==0
        actual.append((payload.decode("ascii"),raw[0],int.from_bytes(raw[3:8],"big"),int.from_bytes(raw[8:13],"big")))
    want=[(s,k,w[0],w[1] if len(w)==2 else 0) for s,k,w in cases]
    assert len(actual)==len(want),(len(actual),len(want))
    for got,exp in zip(actual,want):
        assert got==exp,(got,exp)
    print("PASS",len(want),"independent exact floating literal images",flush=True)

def diagnostics():
    # Invalid syntax must be reported only if the parser consumes it.
    cases=[
        ("double v = 1e9999;","-Pgnu99","Floating constant exponent exceeds PDP-10 D format"),
        ("float v = 1e9999F;","-Pgnu99","Floating constant exponent exceeds PDP-10 F format"),
        ("double v = 1.0foo;","-Pgnu99","Bad floating constant or suffix"),
        ("double v = 0x1.8p0;","-Pc89","Hexadecimal floating constants require C99"),
        ("int __attribute__((unused(1e9999))) v;","-Pgnu99",None),
    ]
    for i,(source,dialect,message) in enumerate(cases):
        src=W/("diag%d.c"%i)
        src.write_text(source+"\n",encoding="ascii")
        for version in ("base","cand"):
            kpt=W/("diag%d-%s.kpt"%(i,version))
            kir=kpt.with_suffix(".kir")
            cpp(src,version,"-n","pdp6",kpt,dialect)
            parse(kpt,version,"-n","pdp6",kir,dialect,fail=message is not None)
            if message:
                assert message in kir.with_suffix(".parse.log").read_text(),kir
    # Locate an actual float payload and mutate its length and fields.
    base=W/"oracle-old.kpt"
    cand=W/"oracle-new.kpt"
    data=cand.read_bytes()
    for (a,tag,raw,b),(_,_,payload,_) in zip(records(data),records(base.read_bytes())):
        if raw!=payload:
            break
    else: raise AssertionError("no converted float")
    variants=[raw[:12],bytes([9])+raw[1:],raw[:1]+bytes([9])+raw[2:],
              raw[:2]+bytes([2])+raw[3:],raw[:3]+bytes([16])+raw[4:],
              raw[:8]+bytes([16])+raw[9:]]
    for i,bad in enumerate(variants):
        kp=W/("bad%d.kpt"%i)
        kp.write_bytes(data[:a]+bytes([tag])+len(bad).to_bytes(2,"big")+bad+data[b:])
        parse(kp,"cand","-n","pdp6",kp.with_suffix(".kir"),fail=True)
        assert "Corrupt floating token" in kp.with_suffix(".parse.log").read_text()
    for ver,kp in (("base",cand),("cand",base)):
        parse(kp,ver,"-n","pdp6",W/("mixed-"+ver+".kir"),fail=True)
    print("PASS",len(cases),"diagnostic cases; six malformed records; two incompatible versions",flush=True)

def main():
    print("evidence:",W,flush=True)
    jobs=[(v+"-"+phase,src,phase) for v,src in (("base",h.BASE),("cand",h.CAND)) for phase in ("cpp","parse")]
    jobs += [("gen",h.CAND,"gen"),("opt",h.CAND,"opt")]
    with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
        list(pool.map(h.build,jobs))
    oracle()
    diagnostics()
    fixtures=[HERE/"fixture-v63k.c"]+[regression/n for n in (
        "kcc-target-fp-constants-v62c.c","kcc-df-full-arithmetic-v62a.c",
        "kcc-df-operand-words-v62b.c","kcc-df-sf-rounding-v61w.c",
        "kcc-word-float-abi-v61v.c","pdp10-fp-constant-unsigned-fold-v1.c",
        "pdp10-long-double-fold-range-v35c.c")]
    count=exact=guest=floats=0
    sizes=[0,0]
    for target in ("pdp6","ki10"):
        sources=fixtures+sorted(h.BASE.glob("*.c")) if target=="pdp6" else fixtures
        for src in sources:
            for mode in ("-O","-n"):
                d=W/("case-%03d"%(count+1))
                d.mkdir()
                if len(str(src))>102:
                    local=d/"src.c"
                    local.write_bytes(src.read_bytes())
                    src=local
                for idx,v in enumerate(("base","cand")):
                    kpt=d/(v+".kpt")
                    kir=d/(v+".kir")
                    cpp(src,v,mode,target,kpt)
                    parse(kpt,v,mode,target,kir)
                    assemble(kir,mode,d/(v+".s"))
                    sizes[idx]+=kpt.stat().st_size
                floats+=compare_tokens((d/"base.kpt").read_bytes(),(d/"cand.kpt").read_bytes())
                exact+=(d/"base.kir").read_bytes()==(d/"cand.kir").read_bytes()
                assert (d/"base.s").read_bytes()==(d/"cand.s").read_bytes(),d
                count+=1
                print("identity",count,src.name,target,mode,flush=True)
                if src==fixtures[0] and target=="pdp6":
                    p10run=Path(os.environ["PDP10_PREFIX"])/"bin/p10run"
                    h.run([p10run,"--machine","pdp6","--mode","deposit",
                           "--exec-mode","step","--step-limit","3000000","--timeout","35",
                           "--workdir",d/"guest","--name","lex-v63k",
                           "--expect","__test_exit=0",support/"crt0-upstream-v1.s",
                           d/"cand.s",support/"exit-v1.s",support/"abort-v1.s"],
                          h.BASE,d/"guest.log")
                    guest+=1
    print("PASS",count,"assembly pairs;",exact,"KIR identities;",guest,"guest runs;",
          floats,"converted tokens; KPT bytes",sizes,flush=True)

if __name__=="__main__":
    main()
