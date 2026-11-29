#!/usr/bin/env python3
"""KPCODE v16 polymorphic packed access relocation: actual split phases and PDP-6."""
import concurrent.futures
import importlib.util
import os
from pathlib import Path
import tempfile

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location(
    "lex_harness", HERE.parent / "kcc-lex-float-v63k/run-v63k.py")
f = importlib.util.module_from_spec(spec)
spec.loader.exec_module(f)
h = f.h
W = Path(tempfile.mkdtemp(prefix="kcc-packed-access-v64m.", dir=h.TMP))
f.W = h.WORK = W
support = f.support
regression = f.regression
p10run = Path(os.environ["PDP10_PREFIX"]) / "bin/p10run"

def guest(asm, directory, extra=(), fail=False):
    h.run([p10run, "--machine", "pdp6", "--mode", "deposit",
           "--exec-mode", "step", "--step-limit", "3000000",
           "--timeout", "35", "--workdir", directory, "--name", "packed-v64m",
           "--expect", "__test_exit=0", support/"crt0-upstream-v1.s",
           asm, *extra, support/"exit-v1.s", support/"abort-v1.s"],
          h.BASE, directory.with_suffix(".log"), fail=fail)

def records(data):
    assert data[:7] == b"KPCODED"
    pos = 37
    while pos < len(data):
        kind = int.from_bytes(data[pos:pos+5], "big")
        n = int.from_bytes(data[pos+5:pos+10], "big")
        end = pos+10+5*n
        assert end <= len(data)
        yield pos, kind, [int.from_bytes(data[j:j+5], "big")
                          for j in range(pos+10,end,5)], end
        pos = end

def main():
    print("evidence:", W, flush=True)
    jobs = [("base-gen",h.BASE,"gen"),("base-opt",h.BASE,"opt"),
            ("cand-gen",h.CAND,"gen"),("cand-opt",h.CAND,"opt"),
            ("cand-cpp",h.CAND,"cpp"),("cand-parse",h.CAND,"parse"),
            ("base-cpp",h.BASE,"cpp"),("base-parse",h.BASE,"parse")]
    with concurrent.futures.ThreadPoolExecutor(max_workers=6) as pool:
        list(pool.map(h.build,jobs))
    fixtures = [HERE.parent/"kcc-pointer-arith-v64l/fixture-v64l.c",
                regression/"kcc-byte-cast-packed-v62g.c",
                regression/"gcc-exact32-pointer-representations-v51a.c",
                HERE.parent/"kcc-packed-v63e/scalar-v63e.c",
                HERE.parent/"kcc-packed-v63d/fixture-v63d.c",
                HERE/"fixture-v64m.c"]
    count = 0
    for fixture in fixtures:
        for mode in ("-O","-n"):
            d = W/("case-%02d"%count)
            d.mkdir()
            src = d/"probe.c"
            src.write_bytes(fixture.read_bytes())
            for v in ("base","cand"):
                kpt, kir = d/(v+".kpt"), d/(v+".kir")
                f.cpp(src,v,mode,"pdp6",kpt)
                f.parse(kpt,v,mode,"pdp6",kir)
                kp, asm = d/(v+".kp"), d/(v+".s")
                h.run([W/(v+"-gen"),*(["-n"] if mode=="-n" else []),
                       kir,"-R="+str(kp)],h.BASE,d/(v+".gen.log"))
                h.run([W/(v+"-opt"),kp,"-R="+str(asm)],h.BASE,d/(v+".opt.log"))
                guest(asm,d/(v+"-guest"))
            print("PASS",fixture.name,mode,"baseline and candidate",flush=True)
            count += 1
    # Assembly caller explicitly checks callee preservation of AC16.
    for mode in ("-O","-n"):
        d = W/("scratch-"+mode[1:])
        d.mkdir()
        src = d/"probe.c"
        src.write_bytes((HERE/"scratch-v64m.c").read_bytes())
        for v in ("base","cand"):
            kpt, kir = d/(v+".kpt"), d/(v+".kir")
            f.cpp(src,v,mode,"pdp6",kpt)
            f.parse(kpt,v,mode,"pdp6",kir)
            kp, asm = d/(v+".kp"), d/(v+".s")
            h.run([W/(v+"-gen"),*(["-n"] if mode=="-n" else []),
                   kir,"-R="+str(kp)],h.BASE,d/(v+".gen.log"))
            h.run([W/(v+"-opt"),kp,"-R="+str(asm)],h.BASE,d/(v+".opt.log"))
            guest(asm,d/(v+"-guest"),(HERE/"scratch-v64m.s",),fail=(v=="base"))
            if v=="base":
                # Do not count a build failure or unrelated simulator error
                # as the expected baseline failure.
                assert "got 000000000001" in (d/"base-guest.log").read_text()
        print("PASS AC16 preservation; baseline reproduced",mode,flush=True)
    streams = [p.read_bytes() for p in sorted(W.glob("case-*/cand.kp"))]
    rejected = 0
    for op in (4,5):
        data, (pos,kind,w,end) = next((data,rec) for data in streams
            for rec in records(data) if rec[1]==25 and rec[2][0]==op
            and rec[2][5]==6)
        invalid = [w[:-1], [w[0],0,*w[2:]],
                   [w[0],w[1],w[1],*w[3:]],
                   [*w[:4],37,*w[5:]], [*w[:6],1,w[7]],
                   [*w[:7],2], [*w[:3],1,*w[4:]]]
        for i,bad in enumerate(invalid):
            kp = W/("bad-%d-%d.kp"%(op,i))
            kp.write_bytes(data[:pos]+h.wire_record(kind,bad)+data[end:])
            h.run([W/"cand-opt",kp,"-R="+str(kp.with_suffix(".s"))],
                  h.BASE,kp.with_suffix(".log"),fail=True)
            rejected += 1
    d = W/"case-00"
    for consumer,producer in (("base","cand"),("cand","base")):
        h.run([W/(consumer+"-opt"),d/(producer+".kp"),"-R="+str(W/"mixed.s")],
              h.BASE,W/(consumer+"-mixed.log"),fail=True)
    for consumer,producer in (("base","cand"),("cand","base")):
        h.run([W/(consumer+"-gen"),d/(producer+".kir"),"-R="+str(W/"mixed.kp")],
              h.BASE,W/(consumer+"-mixed-kir.log"),fail=True)
    print("PASS", count*2+2, "guest runs,", rejected,
          "malformed records, four version rejections and two baseline failures")

if __name__ == "__main__":
    main()
