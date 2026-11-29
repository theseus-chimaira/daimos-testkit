#!/usr/bin/env python3
"""KPCODE v17 ABI stack-map relocation: actual split phases and PDP-6."""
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
W = Path(tempfile.mkdtemp(prefix="kcc-abi-restack-v64n.", dir=h.TMP))
f.W = h.WORK = W
support = f.support
regression = f.regression
p10run = Path(os.environ["PDP10_PREFIX"]) / "bin/p10run"

def guest(asm, directory):
    h.run([p10run, "--machine", "pdp6", "--mode", "deposit",
           "--exec-mode", "step", "--step-limit", "3000000",
           "--timeout", "35", "--workdir", directory, "--name", "abi-restack-v64n",
           "--expect", "__test_exit=0", support/"crt0-upstream-v1.s",
           asm, support/"exit-v1.s", support/"abort-v1.s"],
          h.BASE, directory.with_suffix(".log"))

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
            ("cand-cpp",h.CAND,"cpp"),("cand-parse",h.CAND,"parse")]
    with concurrent.futures.ThreadPoolExecutor(max_workers=6) as pool:
        list(pool.map(h.build,jobs))
    fixtures = [regression/"kcc-pair-push-v61z.c",
                regression/"kcc-raw-pair-abi-v61i.c",
                regression/"kcc-va-builtins-v61j.c",
                regression/"kcc-va-packed-slots-v61j.c",
                regression/"kcc-oldstyle-argument-abi-v61l.c",
                HERE.parent/"kcc-packed-v63d/abi-v63d.c",
                HERE.parent/"kcc-pointer-arith-v64l/fixture-v64l.c",
                HERE/"fixture-v64n.c"]
    count = 0
    for fixture in fixtures:
        for mode in ("-O","-n"):
            d = W/("case-%02d"%count)
            d.mkdir()
            src = d/"probe.c"
            src.write_bytes(fixture.read_bytes())
            kpt, kir = d/"input.kpt", d/"input.kir"
            f.cpp(src,"cand",mode,"pdp6",kpt)
            f.parse(kpt,"cand",mode,"pdp6",kir)
            for v in ("base","cand"):
                kp, asm = d/(v+".kp"), d/(v+".s")
                h.run([W/(v+"-gen"),*(["-n"] if mode=="-n" else []),
                       kir,"-R="+str(kp)],h.BASE,d/(v+".gen.log"))
                h.run([W/(v+"-opt"),kp,"-R="+str(asm)],h.BASE,d/(v+".opt.log"))
                guest(asm,d/(v+"-guest"))
            print("PASS",fixture.name,mode,"baseline and candidate",flush=True)
            count += 1
    streams = [p.read_bytes() for p in sorted(W.glob("case-*/cand.kp"))]
    rejected = 0
    for op in (34,35):
        data, (pos,kind,w,end) = next((data,rec) for data in streams
            for rec in records(data) if rec[1]==22 and rec[2][0]==op)
        invalid = [w[:-1], [op,0,w[2]], [op,1+(1<<9),w[2]],
                   [op,w[1],257], [op,257,w[2]]]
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
    print("PASS", count*2, "guest runs,", rejected, "malformed records and two version rejections")

if __name__ == "__main__":
    main()
