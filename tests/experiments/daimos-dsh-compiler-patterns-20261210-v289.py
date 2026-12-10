#!/usr/bin/env python3
"""Inventory GCC output and raw DOBJ patterns; not a legality checker."""
from pathlib import Path
import re
import struct
import sys

root = Path(sys.argv[1])
names = {'dsh', 'dsh_env', 'dsh_exec', 'dsh_heap', 'dsh_init',
         'dsh_interactive', 'dsh_lex', 'dsh_postfix_parse_v197',
         'dsh_s6', 'dsh_s6_text_v257', 's6_getopt-v1', 'text'}
totals = [0, 0, 0, 0]
for p in sorted(root.rglob('*.s')):
    if p.stem not in names:
        continue
    lines = [line.strip() for line in p.read_text().splitlines() if line.strip()]
    calls = sum(bool(re.match(r'pushj\s+0?17,', line)) for line in lines)
    blt = sum(line.startswith('blt ') for line in lines)
    pairs = 0
    for a, b in zip(lines, lines[1:]):
        m = re.fullmatch(r'move\s+(0?[0-7]{1,2}),(0?[0-7]{1,2})', a)
        if m and re.fullmatch(r'addi\s+' + re.escape(m[1]) + r',(?:0?[0-7]+)', b):
            pairs += 1
    raw = p.with_suffix('.dobj').read_bytes()
    h = struct.unpack_from('<5Q', raw)
    words = struct.unpack_from('<%dQ' % (h[1] >> 18), raw, 40)
    # Raw opcode matching may include constants; no control/data-flow proof.
    raw_pairs = sum(a >> 27 == 0o200 and b >> 27 == 0o271
                    and ((a >> 23) & 15) == ((b >> 23) & 15)
                    and (a & ((1 << 23) - 1)) < 16
                    and (b & (31 << 18)) == 0
                    for a, b in zip(words, words[1:]))
    row = [calls, blt, pairs, raw_pairs]
    totals = [x + y for x, y in zip(totals, row)]
    print(p.name, *row)
print('TOTAL calls, BLT, source copy/add, raw opcode pairs:', *totals)
