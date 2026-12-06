#!/usr/bin/env python3
"""Trace committed MM allocations without adding any guest code or RAM."""
import argparse
from pathlib import Path
import struct

p = argparse.ArgumentParser(description=__doc__)
p.add_argument("--build", type=Path, required=True)
p.add_argument("--out", type=Path, required=True)
a = p.parse_args()
m = {n: int(v, 8) for n, v in
     (l.split() for l in (a.build / "kcore.map").read_text().splitlines())}
v = [x for x, in struct.iter_unpack("<Q", (a.build / "kcore.dxr").read_bytes())]
# Derive origin from the distinctive entry instruction, not a guessed
# address. Validate the complete five-instruction commit sequence.
entry = m["mm_extent_insert"]
matches = [i for i, x in enumerate(v[3:], 3)
           if x == (0o200340 << 18) | m["mm_extent_count"]]
if len(matches) != 1:
    raise ValueError("ambiguous MM insert entry")
origin = entry - (matches[0] - 3)
off = matches[0] + 0o24
expected = [
    0o200106000000, 0o200146000001,
    (0o202104 << 18) | m["mm_extents"],
    (0o202144 << 18) | (m["mm_extents"] + 1),
    (0o350000 << 18) | m["mm_extent_count"]]
if v[off:off+5] != expected:
    raise ValueError("MM insert commit sequence changed")
pc = origin + off + 5 - 3
s = (a.build / "boot.ini").read_text()
if s.count("go 020\n") != 1:
    raise ValueError("unexpected boot entry")
s = s.replace("go 020\n",
    f"break {pc:o};examine FLAGS;examine FM2;examine FM3;examine {m['proc_current_slot']:o};go\ngo 020\n")
a.out.write_text(s)
print(f"allocation trace PC {pc:06o}; origin {origin:06o}")
