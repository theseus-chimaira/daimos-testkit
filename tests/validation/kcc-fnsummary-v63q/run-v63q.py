#!/usr/bin/env python3
"""Verify KIR3 semantic summaries against the v63p generator."""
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
W=Path(tempfile.mkdtemp(prefix="kcc-fnsummary-v63q.",dir=h.TMP))
f.W=h.WORK=W
regression=f.regression
support=f.support

def cpp(src, version, mode, target, out):
    # The historical arithmetic sentries use the KCC-specific insns.h.
    args=[W/(version+"-cpp"),"-Pgnu99",mode,"-x="+target,"-m=gas",
          "-DHOST_DAIMOS=1","-DHOST_UNIX=0",
          "-Iself/include/","-Hself/include/",
          "-I"+str(support/"common"),"-I"+str(support/"include"),
          "-I"+str(support/"kcc"),"-I"+str(src.parent),src]
    with out.open("wb") as stream:
        h.run(args,h.BASE,out.with_suffix(".cpp.log"),stdout=stream)

def guest(asm,directory):
    p10run=Path(os.environ["PDP10_PREFIX"])/"bin/p10run"
    crt=support/"crt0-upstream-v1.s"
    if "__test_exit:" in asm.read_text():
        crt=f.root/"misc/kcc-regression/semantic-crt0.s"
    h.run([p10run,"--machine","pdp6","--mode","deposit",
           "--exec-mode","step","--step-limit","3000000","--timeout","35",
           "--workdir",directory,"--name","fnsummary-v63q","--expect","__test_exit=0",
           crt,asm,h.BASE/"runtime/kccrt-dimode-div.s",support/"exit-v1.s",support/"abort-v1.s"],
          h.BASE,directory.with_suffix(".log"))

def records(data, version):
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

def compare_kir(a,b):
    old=list(records(a,2)); new=list(records(b,3))
    assert len(old)==len(new)
    summaries=[]
    for (_,k,x,_),(_,l,y,_) in zip(old,new):
        assert k==l
        if k==1:
            assert len(y)==len(x)+1
            assert y[19]<=0o777777
            summaries.append(y[19])
            y=y[:19]+y[20:]
        assert x==y
    return summaries

def reject_records(d):
    data=(d/"cand.kir").read_bytes()
    a,k,w,b=next(r for r in records(data,3) if r[1]==1)
    for i,words in enumerate((w[:19]+w[20:],w[:19]+[0o1000000]+w[20:])):
        p=W/("bad%d.kir"%i)
        rec=b"".join(v.to_bytes(5,"big") for v in [k,len(words),*words])
        p.write_bytes(data[:a]+rec+data[b:])
        h.run([W/"cand-gen",p,"-R="+str(p.with_suffix(".kp"))],
              h.BASE,p.with_suffix(".log"),fail=True)
    for version,name in (("base","cand"),("cand","base")):
        p=W/("mixed-"+version+".kir")
        p.write_bytes((d/(name+".kir")).read_bytes())
        h.run([W/(version+"-gen"),p,"-R="+str(p.with_suffix(".kp"))],
              h.BASE,p.with_suffix(".log"),fail=True)
    print("PASS two malformed summary records and two version rejections",flush=True)

def check_stride():
    src=W/"stride.c"
    src.write_bytes((HERE/"stride-v63q.c").read_bytes())
    for target in ("pdp6","ki10"):
        for mode in ("-O","-n"):
            d=W/("stride-"+target+"-"+mode[1:])
            d.mkdir()
            kpt=d/"input.kpt"; kir=d/"input.kir"
            cpp(src,"base",mode,target,kpt)
            f.parse(kpt,"base",mode,target,kir)
            old=kir.read_bytes()
            kp=d/"base.kp"
            h.run([W/"base-gen",*(["-n"] if mode=="-n" else []),
                   kir,"-R="+str(kp)],h.BASE,d/"base.gen.log")
            cpp(src,"cand",mode,target,kpt)
            f.parse(kpt,"cand",mode,target,kir)
            ss=compare_kir(old,kir.read_bytes())
            assert ss[0]==0x20000,ss
            kp=d/"cand.kp"
            h.run([W/"cand-gen",*(["-n"] if mode=="-n" else []),
                   kir,"-R="+str(kp)],h.BASE,d/"cand.gen.log")
            assert kp.read_bytes()==(d/"base.kp").read_bytes()
            h.run([W/"cand-opt",kp,"-R="+str(d/"cand.s")],
                  h.BASE,d/"cand.opt.log")
            if target=="pdp6":
                guest(d/"cand.s",d/"guest")
            print("PASS CPU-dependent scratch summary",target,mode,flush=True)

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
    fixtures += [regression/n for n in (
        "kcc-vla-parameter-bounds-v61w.c","kcc-raw-pair-abi-v61i.c",
        "kcc-wide-abi-boundaries-v38.c","kcc-loop-induction-lifetime-v59w.c",
        "divmod-di-sentry.c","pdp10-divmod-native-widths-v1.c")]
    fixtures.insert(0,HERE/"summary-v63q.c")
    count=guests=0
    summaries=0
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
                    cpp(src,v,mode,target,kpt)
                    f.parse(kpt,v,mode,target,kir)
                    # The module-begin record embeds the KIR filename.
                    # Give both producers the same path for a true wire comparison.
                    common_kir=d/"input.kir"
                    common_kir.write_bytes(kir.read_bytes())
                    h.run([W/(v+"-gen"),*(["-n"] if mode=="-n" else []),
                           common_kir,"-R="+str(kp)],h.BASE,d/(v+".gen.log"))
                    h.run([W/(v+"-opt"),kp,"-R="+str(asm)],
                          h.BASE,d/(v+".opt.log"))
                summaries+=len(compare_kir((d/"base.kir").read_bytes(),(d/"cand.kir").read_bytes()))
                for suffix in (".kpt",".kp",".s"):
                    assert (d/("base"+suffix)).read_bytes()==(d/("cand"+suffix)).read_bytes(),(d,suffix)
                if count==0:
                    reject_records(d)
                    ss=compare_kir((d/"base.kir").read_bytes(),(d/"cand.kir").read_bytes())
                    assert ss[:5]==[0x30011,0x31100,0,0,0x30000],ss
                count+=1
                print("identity",count,source.name,target,mode,flush=True)
                if target=="pdp6" and (source in fixtures[:7] or source.name=="kcc-vla-parameter-bounds-v61w.c"):
                    guest(d/"cand.s",d/"guest");guests+=1
    check_stride()
    print("PASS",count,"stream identities;",summaries,"summary headers;",guests,"guest runs",flush=True)

if __name__=="__main__":
    main()
