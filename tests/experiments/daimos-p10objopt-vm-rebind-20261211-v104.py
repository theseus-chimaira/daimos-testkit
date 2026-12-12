#!/usr/bin/env python3
"""Rebind the existing V74 read-only observer to the V100 DSH image.

Only VM/BRK/stack sampling is in scope. Heap allocator-specific probes
are not enabled, because their private BSS/entry coordinates changed.
The same kernel map and existing instruction hook are retained.
"""
import hashlib
import pathlib
import re
import struct
import sys

old, work, kernel = map(pathlib.Path, sys.argv[1:])


def read_map(path):
    return {n: int(v, 8) for n, v in
            (l.split() for l in path.read_text().splitlines())}


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def word(raw, pc):
    return struct.unpack_from('<Q', raw, 8*(3+pc-0o20))[0]


source = old/'observer/kx10_cpu-observer-v74.c'
text = source.read_text()
original = (old/'retune/dsh.dxr').read_bytes()
raw = (work/'retune/dsh.dxr').read_bytes()
old_map = read_map(old/'retune/dsh.map')
new_map = read_map(work/'retune/dsh.map')
km = read_map(kernel)
for n, addr in [('proc_current_slot',0o26651),('proc_table',0o26643),
                ('proc_slots',0o26645),('mm_extent_count',0o26257),
                ('mm_extents',0o26672),('proc_exit_current',0o15050)]:
    assert km[n]==addr, n
names=('_start','dsh_pipeline_worker_v140','dsh_heap_alloc',
       'dsh_execute_line','main')
pattern=r'static const struct \{ unsigned addr; uint64 value; \} signature_v244\[\] = \{\n(.*?)\n\};'
match=re.search(pattern,text,re.S)
assert match
previous=[(int(a,8),int(v,8)) for a,v in
          re.findall(r'\{(0[0-7]+)U,(0[0-7]+)ULL\}',match[1])]
assert len(previous)==40
assert previous==[(old_map[n]+i,word(original,old_map[n]+i))
                 for n in names for i in range(8)]
rows=[(new_map[n]+i,word(raw,new_map[n]+i))
      for n in names for i in range(8)]
assert len({pc for pc,v in rows})==40
assert all(0o20<=pc<0o20+(struct.unpack_from('<Q',raw,8)[0]>>18)
           for pc,v in rows)
binding='\n'.join('    {0%oU,0%oULL},'%(pc,v) for pc,v in rows)
text=text[:match.start(1)]+binding+text[match.end(1):]
needle='        das_obs_heap_v105(o,slot,sp,words);'
assert text.count(needle)==1
text=text.replace(needle,'        /* V104: VM, BRK and stack only; no stale heap coordinates. */')
dest=work/'observer/kx10_cpu-observer-v104.c'
dest.write_text(text)
(work/'observer/identity.txt').write_text(
    'DXR SHA256 '+sha(work/'retune/dsh.dxr')+'\nMAP SHA256 '+
    sha(work/'retune/dsh.map')+'\nKERNEL MAP SHA256 '+sha(kernel)+'\n'+
    '\n'.join('%06o %012o'%row for row in rows)+'\n')
cmd=(old/'observer/command.sh').read_text()
cmd=cmd.replace(str(source),str(dest)).replace(str(old/'observer/bin/pdp6'),str(work/'observer/bin/pdp6'))
(work/'observer/command.sh').write_text(cmd)
