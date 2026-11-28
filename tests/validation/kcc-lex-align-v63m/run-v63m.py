#!/usr/bin/env python3
"""KPT7: compact integer records, alignment prefixes and quoted identifiers."""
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
W=Path(tempfile.mkdtemp(prefix="kcc-lex-align-v63m.",dir=h.TMP))
f.W=h.WORK=W
regression=f.regression
support=f.support

def alignment(spelling):
    # Independent reference for the historical aligned() grammar.
    s=spelling.decode("ascii")
    base=10
    if s.startswith(("0x","0X")):
        base=16; s=s[2:]
    elif s.startswith("0"):
        base=8; s=s[1:]
    value=0
    for c in s:
        if c not in "0123456789abcdefABCDEF": break
        digit=int(c,16)
        if digit>=base: break
        value=value*base+digit
        if value>4: break
    return value

def compare_tokens(old,new):
    assert old[:4]==b"KPT6" and new[:4]==b"KPT7"
    count=0
    a=list(f.records(old)); b=list(f.records(new))
    assert len(a)==len(b)
    for (_,tag,payload,_),(_,kind,raw,_) in zip(a,b):
        assert tag==kind
        if raw==payload: continue
        assert payload[0]<=5
        prefix=12 if payload[0]>=4 else 7
        assert raw[:2]==payload[:2]
        assert raw[2]==alignment(payload[prefix:])
        assert raw[3:prefix+1]==payload[2:prefix]
        assert raw[prefix+1:]==(payload[prefix:] if payload[1]&6 else b"")
        count+=1
    return count

def guest(asm,directory):
    p10run=Path(os.environ["PDP10_PREFIX"])/"bin/p10run"
    h.run([p10run,"--machine","pdp6","--mode","deposit",
           "--exec-mode","step","--step-limit","3000000","--timeout","35",
           "--workdir",directory,"--name","lex-v63m","--expect","__test_exit=0",
           support/"crt0-upstream-v1.s",asm,support/"exit-v1.s",
           support/"abort-v1.s"],h.BASE,directory.with_suffix(".log"))

def oracle():
    spellings=["0","1","2","4","5","12","04","010","0x4","0xF",
               "0X4f","0b100","4U","4LL","1'2","34359738368LL",
               "68719476735UL","2361183241434822606847ULL",
               "0x","0b","0b2","09","1UU"]
    src=W/"oracle.c"
    src.write_text("\n".join("int v%d = %s;"%(i,s)
                  for i,s in enumerate(spellings))+"\n",encoding="ascii")
    old,new=W/"oracle-old.kpt",W/"oracle-new.kpt"
    f.cpp(src,"base","-O","pdp6",old)
    f.cpp(src,"cand","-O","pdp6",new)
    assert compare_tokens(old.read_bytes(),new.read_bytes())==len(spellings)
    data=new.read_bytes()
    for (a,tag,raw,b),(_,_,payload,_) in zip(f.records(data),f.records(old.read_bytes())):
        if raw!=payload: break
    variants=[raw[:7],raw[:2]+bytes([80])+raw[3:],
              raw[:3]+bytes([16])+raw[4:],raw+b"x",
              raw[:1]+bytes([2])+raw[2:]]
    for i,bad in enumerate(variants):
        kp=W/("bad%d.kpt"%i)
        kp.write_bytes(data[:a]+bytes([tag])+len(bad).to_bytes(2,"big")+bad+data[b:])
        f.parse(kp,"cand","-n","pdp6",kp.with_suffix(".kir"),fail=True)
        assert "Corrupt integer token" in kp.with_suffix(".parse.log").read_text()
    for ver,kp in (("base",new),("cand",old)):
        f.parse(kp,ver,"-n","pdp6",W/("mixed-"+ver+".kir"),fail=True)
    for i,spelling in enumerate(("0x","0b")):
        src=W/("diag%d.c"%i)
        src.write_text("int v="+spelling+";\n")
        for version in ("base","cand"):
            kpt=W/("diag%d-%s.kpt"%(i,version))
            f.cpp(src,version,"-n","pdp6",kpt)
            f.parse(kpt,version,"-n","pdp6",kpt.with_suffix(".kir"),fail=True)
            assert ("Illegal "+("hex" if i==0 else "binary")+" const "+spelling) in kpt.with_suffix(".parse.log").read_text()
    print("PASS",len(spellings),"alignment and integer payloads; five malformed records; two incompatible versions; two spelling diagnostics",flush=True)

def quoted():
    for mode in ("-O","-n"):
        d=W/("quoted"+mode);d.mkdir()
        src=HERE/"quoted-v63m.c"
        for version in ("base","cand"):
            kp=d/(version+".kpt")
            f.cpp(src,version,mode,"pdp6",kp)
            f.parse(kp,version,mode,"pdp6",kp.with_suffix(".kir"),fail=version=="base")
        assert "Undefined identifier" in (d/"base.parse.log").read_text()
        f.assemble(d/"cand.kir",mode,d/"cand.s")
        guest(d/"cand.s",d/"guest")
    print("PASS quoted identifier normalization: two baseline rejections, two candidate guest runs",flush=True)

def main():
    print("evidence:",W,flush=True)
    jobs=[(v+"-"+phase,src,phase) for v,src in (("base",h.BASE),("cand",h.CAND)) for phase in ("cpp","parse")]
    jobs += [("gen",h.CAND,"gen"),("opt",h.CAND,"opt")]
    with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
        list(pool.map(h.build,jobs))
    oracle()
    quoted()
    fixtures=[HERE/"string-v63m.c"]+[regression/n for n in (
        "kcc-size-attribute-v61n.c","kcc-wide-literal-v36b.c",
        "kcc-string-pool-v60w.c","kcc-wide-field-boundaries-v61i.c",
        "kcc-wide-constant-leaves-v61u.c","kcc-target-fp-constants-v62c.c")]
    count=converted=guests=0
    sizes=[0,0]
    for target in ("pdp6","ki10"):
        sources=fixtures+sorted(h.BASE.glob("*.c")) if target=="pdp6" else fixtures
        for source in sources:
            for mode in ("-O","-n"):
                d=W/("case-%03d"%(count+1));d.mkdir()
                src=source
                if len(str(src))>102:
                    src=d/"src.c";src.write_bytes(source.read_bytes())
                for idx,v in enumerate(("base","cand")):
                    kpt=d/(v+".kpt");kir=d/(v+".kir")
                    f.cpp(src,v,mode,target,kpt)
                    f.parse(kpt,v,mode,target,kir)
                    f.assemble(kir,mode,d/(v+".s"))
                    sizes[idx]+=kpt.stat().st_size
                converted+=compare_tokens((d/"base.kpt").read_bytes(),(d/"cand.kpt").read_bytes())
                assert (d/"base.s").read_bytes()==(d/"cand.s").read_bytes(),d
                assert (d/"base.kir").read_bytes()==(d/"cand.kir").read_bytes(),d
                count+=1
                print("identity",count,source.name,target,mode,flush=True)
                if target=="pdp6" and source in fixtures[:4]:
                    guest(d/"cand.s",d/"guest");guests+=1
    print("PASS",count,"KIR and assembly identities;",guests,"guest runs;",
          converted,"integer records; KPT bytes",sizes,flush=True)

if __name__=="__main__":
    main()
