#!/usr/bin/env python3
"""Run the actual KCC-generated loader and overlays on PDP-6 SIMH.
The fixture monitor reads a word file from core outside the tested user
extent. This proves target execution and ABI, not DAIMOS filesystem/VM.
"""
import argparse
import os
from pathlib import Path
import re
import struct
import subprocess

MASK = (1 << 36) - 1
HALF = (1 << 18) - 1


def read(path):
    return [v for v, in struct.iter_unpack("<Q", path.read_bytes())]


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--work", type=Path, required=True)
    p.add_argument("--simh", type=Path, required=True)
    a = p.parse_args()
    w = a.work
    v = read(w / "resident-v1.dxr")
    n, b = v[1] >> 18, v[1] & 0o77777
    stack = 0o20 + n + b
    if stack + 1024 > 0o40000 or any(v[3+n:]):
        raise ValueError("unexpected resident extent or relocation")
    r = next(int(l.split()[1], 8) for l in
             (w / "resident-v1.map").read_text().splitlines()
             if l.startswith("probe_result_v1 "))
    bundle = read(w / "bundle-v1/DOVL02")
    # Stream records immediately precede payloads, physical order A,B,C.
    off_a,size_a = bundle[4:6]
    pos_b = off_a+size_a
    off_b,size_b = bundle[pos_b:pos_b+2]
    pos_c = off_b+size_b
    off_c,size_c,entry_c = bundle[pos_c:pos_c+3]
    if size_c != 7168 or entry_c != 7164:
        raise ValueError("full-window boundary fixture incorrect")
    bad_b = bundle.copy()
    bad_b[off_b+size_b-1] ^= 1
    bad_c = bundle.copy()
    bad_c[off_c+size_c//2] ^= 1
    cases = [
        ("good", bundle, 0),
        ("bad-payload", bad_b, 7),
        ("bad-full-window", bad_c, 10),
        ("bad-header", [bundle[0] ^ 1] + bundle[1:], 1),
        ("bad-directory", bundle[:pos_b+1] + [bundle[pos_b+1] ^ 1] + bundle[pos_b+2:], 7),
        ("truncated", bundle[:-1], 1),
    ]
    cases.append(("failed-parent-restore", bundle, 126))
    cases.append(("failed-parent-record-restore", bundle, 126))
    for name, data, expected in cases:
        commands = ["set cpu 64k",
                    "deposit 17 %012o" % (((-1024 & HALF) << 18) | (stack - 1))]
        commands += ["deposit %06o %012o" % (0o20+i, x)
                     for i, x in enumerate(v[3:3+n])]
        commands += ["deposit 050000 %012o" % len(data)]
        commands += ["deposit %06o %012o" % (0o50001+i, x)
                     for i, x in enumerate(data) if x]
        if name == "failed-parent-restore":
            commands += ["deposit 047777 %012o" % off_a]
        if name == "failed-parent-record-restore":
            commands += ["deposit 047777 %012o" % (off_a-4)]
        commands += ["go 000020", f"examine {r:06o}", "quit"]
        ini = w / f"{name}-v1.ini"
        ini.write_text("\n".join(commands) + "\n", encoding="ascii")
        proc = subprocess.run([str(a.simh), str(ini)], capture_output=True,
                              text=True, timeout=15, env=dict(os.environ,
                              TERM="dumb", SDL_VIDEODRIVER="dummy",
                              SDL_AUDIODRIVER="dummy"))
        log = proc.stdout + proc.stderr
        (w / f"{name}-v1.log").write_text(log)
        match = re.search(rf"^{r:o}:\s+([0-7]+)\s*$", log, re.M)
        if proc.returncode or not match or int(match[1], 8) != expected:
            raise RuntimeError(f"{name}: expected status {expected}:\n{log}")
        if "HALT instruction" not in log:
            raise RuntimeError(f"{name}: missing target HALT")
        print(f"PASS {name}: status={expected}")
    print(f"CPU fixture image={n} BSS={b} stack=1024, logical end={stack+1024:o}")


if __name__ == "__main__":
    main()
