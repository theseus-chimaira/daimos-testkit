#!/usr/bin/env python3
"""Rebind V106's disabled V105 heap sampler to V385's dynamic APR gap.

Keep the existing read-only return-boundary observer and its validation.
Derive local free-list address from two independent linked instruction
pairs. Do not instrument allocator execution or change guest memory.
"""
import hashlib
import pathlib
import re
import struct
import sys

old, work = map(pathlib.Path, sys.argv[1:])
src=old/'observer/kx10_cpu-observer-v106.c'
s=src.read_text()
raw=(work/'retune/dsh.dxr').read_bytes()
assert raw==(old/'retune/dsh.dxr').read_bytes()
m={n:int(v,8) for n,v in (l.split() for l in
    (work/'retune/dsh.map').read_text().splitlines())}
assert (work/'retune/dsh.map').read_bytes()==(old/'retune/dsh.map').read_bytes()
_,h,_=struct.unpack_from('<3Q',raw)
image,bss=h>>18,h&0o77777
lo=m['dsh_heap_padding_v378']
assert h&0o200000 and lo==16+image+bss
def word(pc):
    return struct.unpack_from('<Q',raw,8*(3+pc-16))[0]
def locate(start,end,ops):
    found=[]
    for pc in range(start,end-1):
        a,b=word(pc),word(pc+1)
        if (a>>18,b>>18)==ops and (a&0o777777)==(b&0o777777):
            found.append(a&0o777777)
    assert len(found)==1,found
    return found[0]
head=locate(m['dsh_heap_alloc'],m['dsh_heap_grow'],(0o201100,0o336040))
assert head==locate(m['dsh_heap_free'],m['dsh_heap_free']+16,(0o201500,0o336140))
assert 16+image<=head<lo
start=s.index('static void das_obs_heap_v105(')
end=s.index('static void das_obs_instruction_v1(',start)
a=s[start:end]
for before,after in (
 ('025461ULL','0%oULL'%head),
 ('9228U',str(lo)+'U'),
 ('11012U','(o->heap_base-1024U)'),
 ('06076ULL','0%oULL'%m['dsh_heap_alloc']),
 ('06153ULL','0%oULL'%m['dsh_heap_grow']),
 ('06264ULL','0%oULL'%m['dsh_heap_free']),
 ('    else if(pc==01000000ULL)op=3;\n',''),
 ('if(!o->heap_base)o->heap_base=brk;',
  'if(!o->heap_base)o->heap_base=o->size;'),
 ):
    assert before in a,before
    a=a.replace(before,after)
s=s[:start]+a+s[end:]
needle='das_obs_brk_v28(slot, words);\n        /* V106: not measured. */'
assert s.count(needle)==1
s=s.replace(needle,'das_obs_brk_v28(slot, words);\n        das_obs_heap_v105(o,slot,sp,words);')
dest=work/'observer/kx10_cpu-observer-v107.c'
dest.write_text(s)
identity=(old/'observer/identity.txt').read_text()
(work/'observer/identity.txt').write_text(identity+
    'free_list=%06o\nAPR lower=%d upper=initial_vm-1024\n'% (head,lo))
cmd=(old/'observer/command.sh').read_text()
cmd=cmd.replace(str(src),str(dest)).replace(str(old/'observer/bin/pdp6'),str(work/'observer/bin/pdp6'))
(work/'observer/command.sh').write_text(cmd)
