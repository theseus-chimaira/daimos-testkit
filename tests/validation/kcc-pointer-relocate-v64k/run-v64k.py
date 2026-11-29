#!/usr/bin/env python3
"""KPCODE v14 pointer cast relocation: actual split phases and PDP-6."""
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
W = Path(tempfile.mkdtemp(prefix="kcc-pointer-relocate-v64k.", dir=h.TMP))
f.W = h.WORK = W
support = f.support
regression = f.regression
p10run = Path(os.environ["PDP10_PREFIX"]) / "bin/p10run"

def guest(asm, directory):
    h.run([p10run, "--machine", "pdp6", "--mode", "deposit",
           "--exec-mode", "step", "--step-limit", "3000000",
           "--timeout", "35", "--workdir", directory, "--name", "ptrcast-v64k",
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
    fixtures = [HERE/"fixture-v64k.c",
                regression/"pdp10-void-pointer-roundtrip-locator-v1.c",
                regression/"kcc-byte-cast-packed-v62g.c",
                regression/"gcc-exact32-pointer-representations-v51a.c",
                regression/"kcc-wide-pointer-cast-v61a.c",
                HERE.parent/"kcc-packed-v63e/scalar-v63e.c"]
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
    d = W/"case-00"
    data = (d/"cand.kp").read_bytes()
    # Existing ASM record kind 22, new operation 31.
    rec = next((p,k,w,e) for p,k,w,e in records(data) if k==22 and w[0]==31)
    pos,kind,w,end = rec
    for i,bad in enumerate((w[:-1], [w[0],0,*w[2:]], [w[0],0o16,*w[2:]],
                            [*w[:4],37,w[5]], [*w[:5],8])):
        kp = W/("bad-%d.kp"%i)
        kp.write_bytes(data[:pos]+h.wire_record(kind,bad)+data[end:])
        h.run([W/"cand-opt",kp,"-R="+str(kp.with_suffix(".s"))],
              h.BASE,kp.with_suffix(".log"),fail=True)
    for consumer,producer in (("base","cand"),("cand","base")):
        h.run([W/(consumer+"-opt"),d/(producer+".kp"),"-R="+str(W/"mixed.s")],
              h.BASE,W/(consumer+"-mixed.log"),fail=True)
    print("PASS", count*2, "guest runs, five malformed records and two version rejections")

if __name__ == "__main__":
    main()
