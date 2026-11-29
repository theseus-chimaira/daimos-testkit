#!/usr/bin/env python3
"""Compare finalized scalar and pointer emission against v64v."""
import concurrent.futures
import importlib.util
from pathlib import Path
import tempfile
import os
import subprocess

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location(
    "phase_harness", HERE.parent / "kcc-kopt-wide-v63a/run-v63a.py")
h = importlib.util.module_from_spec(spec)
spec.loader.exec_module(h)
h.WORK = Path(tempfile.mkdtemp(prefix="kcc-static-init-v64w.", dir=h.TMP))
W = h.WORK


def records(data):
    assert data[:7] == b"KPCODED"
    pos=37
    while pos < len(data):
        kind=int.from_bytes(data[pos:pos+5],"big")
        n=int.from_bytes(data[pos+5:pos+10],"big")
        end=pos+10+5*n
        assert end<=len(data)
        yield pos,kind,[int.from_bytes(data[j:j+5],"big")
                        for j in range(pos+10,end,5)],end
        pos=end


def main():
    print("evidence:", W, flush=True)
    jobs=[("cpp",h.BASE,"cpp"),("parse",h.BASE,"parse"),
          ("base-gen",h.BASE,"gen"),("base-opt",h.BASE,"opt"),
          ("cand-gen",h.CAND,"gen"),("cand-opt",h.CAND,"opt")]
    with concurrent.futures.ThreadPoolExecutor(max_workers=6) as pool:
        list(pool.map(h.build,jobs))
    regression=h.STUB.parent.parent.parent/"tests/semantic/regression"
    patterns=("kcc-static-*.c","*initializer*.c","kcc-packed-tag-layout*.c",
              "kcc-wide-field-boundaries*.c","global_packed_init*.c",
              "kcc-wide-literal*.c","gcc-wide-bitfield-static*.c",
              "pdp10-static-pointer*.c")
    fixtures=[HERE.parent/"kcc-init-v63g/zero-v63g.c",
              HERE.parent/"kcc-kopt-init-v63c/fixture-v63c.c",
              HERE.parent/"kcc-initlayout-v64q/fixture-v64q.c"]+sorted(set(
                  p for pattern in patterns for p in regression.glob(pattern)))
    count=rejected=0
    sizes=[0,0]
    examples={}
    special={}
    for src in fixtures+sorted(h.BASE.glob("*.c")):
        for mode in ("-O","-n"):
            p=W/("case-%03d"%(count+rejected))
            p.mkdir()
            kpt,kir=p/"x.kpt",p/"x.kir"
            common=["-Pgnu99",mode,"-x=pdp6","-m=gas",
                    "-DHOST_DAIMOS=1","-DHOST_UNIX=0",
                    "-Iself/include/","-Hself/include/",
                    "-I"+str(regression.parent.parent.parent/"support/common"),
                    "-I"+str(regression.parent.parent.parent/"support/include")]
            input_path=src
            if len(str(src))>102:
                input_path=p/"source.c"
                input_path.write_bytes(src.read_bytes())
                common.append("-I"+str(src.parent))
            with kpt.open("wb") as stream:
                h.run([W/"cpp",*common,input_path],h.BASE,p/"cpp.log",stdout=stream)
            pa=[W/"parse","-Pgnu99",mode,"-x=pdp6","-m=gas","-S",kpt,"-o",kir]
            if src.name=="pdp10-flexible-string-initializers-v1.c":
                h.run(pa,h.BASE,p/"parse.log",fail=True)
                rejected+=1
                continue
            h.run(pa,h.BASE,p/"parse.log")
            for idx,v in enumerate(("base","cand")):
                kp=p/(v+".kp")
                h.run([W/(v+"-gen"),*(["-n"] if mode=="-n" else []),
                       kir,"-R="+str(kp)],h.BASE,p/(v+"-gen.log"))
                h.run([W/(v+"-opt"),kp,"-R="+str(p/(v+".s"))],
                      h.BASE,p/(v+"-opt.log"))
                sizes[idx]+=kp.stat().st_size
            assert (p/"base.s").read_bytes()==(p/"cand.s").read_bytes(),(src,mode,p)
            data=(p/"cand.kp").read_bytes()
            for off,kind,words,end in records(data):
                if kind==23:
                    examples[words[0]]=(data,off,kind,words,end)
                if kind==11 or (kind==24 and len(words)==4):
                    special[kind]=(data,off,kind,words,end)
            count+=1
            print("IDENTICAL",count,src.name,mode,flush=True)
            if src.name in ("fixture-v64q.c", "kcc-static-label-difference-v61o.c"):
                support=regression.parent.parent.parent/"support"
                p10run=Path(os.environ["PDP10_PREFIX"])/"bin/p10run"
                for v in ("base","cand"):
                    h.run([p10run,"--machine","pdp6","--mode","deposit",
                           "--exec-mode","step","--step-limit","3000000",
                           "--timeout","35","--workdir",p/(v+"-guest"),
                           "--name","initlayout-v64q","--expect","__test_exit=0",
                           support/"crt0-upstream-v1.s",p/(v+".s"),
                           support/"exit-v1.s",support/"abort-v1.s"],
                          h.BASE,p/(v+"-guest.log"))
    # Corrupt actual layout events, including the nesting state.
    badcount=0
    for op,index,value in [(9,2,37),(13,3,0),(14,0,15),(15,0,12),
                           (16,2,0),(6,1,1),(4,3,262144)]:
        data,off,kind,words,end=examples[op]
        bad=words[:]
        bad[index]=value
        if bad==words: raise AssertionError((op,index,value))
        kp=W/("bad-%d.kp"%badcount)
        kp.write_bytes(data[:off]+h.wire_record(kind,bad)+data[end:])
        h.run([W/"cand-opt",kp,"-R="+str(kp.with_suffix(".s"))],
              h.BASE,kp.with_suffix(".log"),fail=True)
        badcount+=1
    for kind,index,value in ((11,1,37),(24,2,0),(24,3,4)):
        data,off,kind,words,end=special[kind]
        bad=words[:];bad[index]=value
        kp=W/("bad-%d.kp"%badcount)
        kp.write_bytes(data[:off]+h.wire_record(kind,bad)+data[end:])
        h.run([W/"cand-opt",kp,"-R="+str(kp.with_suffix(".s"))],
              h.BASE,kp.with_suffix(".log"),fail=True)
        badcount+=1
    for consumer,producer in (("base","cand"),("cand","base")):
        kp=W/"case-000"/(producer+".kp")
        h.run([W/(consumer+"-opt"),kp,"-R="+str(W/"mixed.s")],
              h.BASE,W/(consumer+"-mixed.log"),fail=True)
    print("PASS",count,"assembly identities,",badcount,"bad events, two version rejections;",
          rejected,"existing parser rejections; transport bytes",sizes)


if __name__=="__main__":
    main()
