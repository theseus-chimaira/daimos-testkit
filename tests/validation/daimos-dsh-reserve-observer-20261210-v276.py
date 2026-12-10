#!/usr/bin/env python3
"""Bind the existing V105 read-only observer to one exact monolithic DXR.

Reuse its heap/BRK/stack/MM observation code and SIMH build path. Replace
only overlay matching, overlay I/O, and the obsolete folded-heap binding.
No guest instrumentation or simulator installation.
"""
import argparse
import hashlib
from pathlib import Path
import struct
import re
import sys

p=argparse.ArgumentParser(description=__doc__)
p.add_argument('--map',type=Path,required=True)
p.add_argument('--dxr',type=Path,required=True)
p.add_argument('--sims',type=Path,required=True)
p.add_argument('--kernel-map',type=Path,required=True)
p.add_argument('--proc-header',type=Path,required=True)
p.add_argument('--work',type=Path,required=True)
p.add_argument('--template',type=Path,default=Path(__file__).with_name('daimos-dsh-heap-observer-20261208-v105.py'))
a=p.parse_args()
# Match several independent text windows in the actual resident image,
# as the existing V1426 monolithic console capture does. No mutable BSS.
d={n:int(v,8) for n,v in (l.split() for l in a.map.read_text().splitlines())}
raw=a.dxr.read_bytes()
assert len(raw)%8==0
magic,extent,layout=struct.unpack_from('<3Q',raw)
image=extent>>18;text=layout>>18;bss=extent&0o777777
assert magic>>18==0o447062 and 0<text<=image and len(raw)>=8*(3+image)
def word(pc):
    assert 0o20<=pc<0o20+text
    return struct.unpack_from('<Q',raw,8*(3+pc-0o20))[0]
signature=[]
for n in ('_start','dsh_state_init','dsh_heap_alloc','dsh_execute_line','main'):
    for i in range(8):
        pc=d[n]+i
        signature.append((pc,word(pc)))
# Match the two ordered calls to the same free-list search helper,
# in the exact V276 compiled alloc. Second call is the BRK list.
found=[]
for pc in range(d['dsh_heap_alloc'],d['dsh_heap_grow']-2):
    x,y,z=word(pc),word(pc+1),word(pc+2)
    if x>>18==0o201040 and y==0o200100000012 and z>>18==0o260740:
        found.append((x&0o777777,z&0o777777))
assert len(found)==2 and found[0][1]==found[1][1] and found[0][0]!=found[1][0],found
assert all(0o20+image<=x<0o20+image+bss for x,_ in found),found
free_list=found[1][0]
s=a.template.read_text()
start=s.index('    pairs = []');end=s.index('    source = a.sims',start)
s=s[:start]+'''    d = read_map(a.pair[0][0])
    free_list = FREE_LIST_V244
    (a.work/'heap-layout.txt').write_text('free_list=%06o\\n'%free_list)
    (a.work/'identity.txt').write_text(IDENTITY_V244)
'''+s[end:]
s=s.replace('FREE_LIST_V244',repr(free_list)).replace('IDENTITY_V244',repr('DXR SHA256 '+hashlib.sha256(raw).hexdigest()+'\nMAP SHA256 '+hashlib.sha256(a.map.read_bytes()).hexdigest()+'\n'+''.join('%06o %012o\n'%x for x in signature)))
start=s.index('static const struct { unsigned addr; uint64 magic, identity;');end=s.index('static int das_obs_match_v1',start)
s=s[:start]+'''static const struct { unsigned addr; uint64 value; } signature_v244[] = {
'''+''.join('    {0%oU,0%oULL},\n'%x for x in signature)+'''};
'''+s[end:]
start=s.index('    for (i=0;i<sizeof(pairs)');end=s.index('\n    return 0;\n}',start)
s=s[:start]+'''    for (i=0;i<sizeof(signature_v244)/sizeof(signature_v244[0]);++i) {
        if (signature_v244[i].addr >= size ||
            M[base+signature_v244[i].addr] != signature_v244[i].value)
            return 0;
    }
    *slotp=slot; *wordsp=size; *variant=1U;
    return 1;'''+s[end:]
s=s.replace('    return 1;\n    return 0;\n}', '    return 1;\n}',1)
start=s.index('        /* Actual returned overlay syscall counts');end=s.index('        if (sp > o->high)',start)
s=s[:start]+s[end:]
start=s.index('    helper = helper.replace("PAIR_TABLE"');end=s.index('    for key, value in replace.items():',start)
s=s[:start]+s[end:]
# Keep old diagnostics, distinguish exact raw high water and stable heap peak.
s=s.replace('bad=%u high_pc=%o\\n', 'bad=%u high_pc=%o brk_peak=%u heap_live_peak=%u brk_bad=%u\\n')
s=s.replace('o->count,o->bad,o->high_pc);','o->count,o->bad,o->high_pc,o->brk_peak,o->heap_max_live,o->brk_bad);')
s=s.replace('kx10_cpu-observer-v32.c','kx10_cpu-observer-v244.c')
# The V105 code and its build remain unchanged apart from bindings above.
# Store the exact generated adapter as evidence before executing it.
args=['--sims',str(a.sims),'--kernel-map',str(a.kernel_map),'--proc-header',str(a.proc_header),'--work',str(a.work),'--pair',str(a.map),str(a.dxr)]
(a.work.parent/('observer-binding-'+a.work.name+'-v244.py')).write_text(s)
sys.argv=[str(a.template)]+args
exec(compile(s,str(a.template),'exec'),{'__name__':'__main__'})
