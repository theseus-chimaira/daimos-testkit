#!/usr/bin/env python3
"""Audit preserved native objects against hosted unoptimized DAS.

The native assembler currently omits the optional peepholer. Retain all
original source and object files; report differences without replacing any
native artifact with a hosted one.
"""
import collections
from pathlib import Path
import struct
import subprocess
import sys

fixtures, out, das = map(Path, sys.argv[1:])
objects = [name for name in (fixtures / 'completed-v1.list').read_text().splitlines()
           if name.endswith('.DOBJ')]
assert objects and len(objects) == len(set(objects))

def words(path):
    return [v[0] for v in struct.iter_unpack('<Q', path.read_bytes())]

with (out / 'audit.tsv').open('w') as report:
    for name in objects:
        src = name[:-5] + '.S'
        native = fixtures / 'completed-v1' / name
        packed = words(fixtures / 'completed-v1' / src)
        decoded = bytes((w >> shift) & 127 for w in packed
                        for shift in (29, 22, 15, 8, 1)).rstrip(b'\0')
        source = out / src
        source.write_bytes(decoded)
        ref = out / name
        subprocess.run([str(das), '-C', '-O', str(ref), str(source)], check=True)
        a, b = words(ref), words(native)
        diff = [i for i, (x, y) in enumerate(zip(a, b)) if x != y]
        if a == b:
            row = (name, 'SAME', len(a), 0, 'exact')
        else:
            head = a[:5] == b[:5]
            text_end = 5 + (a[1] >> 18)
            tail = head and a[text_end:] == b[text_end:]
            periodic = collections.Counter((i - 5) % 64 for i in diff
                                            if 5 <= i < text_end)
            row = (name, 'DIFF', len(b), len(diff),
                   f'host_words={len(a)} header={head} tail={tail} text_mod64={dict(sorted(periodic.items()))}')
        print(*row, sep='\t', flush=True)
        print(*row, sep='\t', file=report, flush=True)
