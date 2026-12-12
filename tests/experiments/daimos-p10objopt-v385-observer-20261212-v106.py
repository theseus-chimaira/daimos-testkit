#!/usr/bin/env python3
"""Bind existing V74 read-only VM/BRK/stack sampling to V385.

The old allocator-specific and physical accounting hooks are disabled.
Reuse the existing kernel field checks, with map-derived addresses.
"""
import hashlib
import pathlib
import re
import struct
import sys
old,work,kernel,header=map(pathlib.Path,sys.argv[1:])
def mp(p):
    return {n:int(v,8) for n,v in (l.split() for l in p.read_text().splitlines())}
def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()
source=old/'observer/kx10_cpu-observer-v74.c'
text=source.read_text()
begin=text.index('/* Test-only observer. Does not write guest memory or CPU registers. */')
end=text.index('\n#endif',begin)
helper=text[begin:end]
m=mp(work/'retune/dsh.map');k=mp(kernel)
raw=(work/'retune/dsh.dxr').read_bytes()
names=('_start','dsh_pipeline_worker_v140','dsh_heap_alloc','dsh_execute_line','main')
rows=[(m[n]+i,struct.unpack_from('<Q',raw,8*(3+m[n]+i-0o20))[0]) for n in names for i in range(8)]
assert len({pc for pc,v in rows})==40
assert all(0o20<=pc<0o20+(struct.unpack_from('<Q',raw,8)[0]>>18) for pc,v in rows)
pat=r'(signature_v244\[\] = \{\n).*?(\n\};)'
helper,n=re.subn(pat,lambda a:a[1]+'\n'.join('    {0%oU,0%oULL},'%r for r in rows)+a[2],helper,flags=re.S)
assert n==1
for name,addr in [('proc_current_slot',0o26651),('proc_table',0o26643),
                  ('proc_slots',0o26645),('mm_extent_count',0o26257),
                  ('mm_extents',0o26672),('proc_exit_current',0o15050)]:
    pattern='0%oULL'%addr
    assert pattern in helper
    helper=helper.replace(pattern,'0%oULL'%k[name])
h=header.read_text()
for key,value in [('PROC_WORDS',3),('PROC_F_UAREA',2),('PROC_FLAGS_SHIFT',16),('PROC_BRK_OFFSET',0o507)]:
    c=re.search(r'^#define\s+'+key+r'\s+([0-9]+)[UL]*\s*$',h,re.M)
    assert c and int(c[1],8 if c[1].startswith('0') else 10)==value,key
for needle in ('das_obs_heap_v105(o,slot,sp,words);','das_obs_mm_v1(slot);'):
    assert needle in helper
    helper=helper.replace(needle,'/* V106: not measured. */')
dest=work/'observer/kx10_cpu-observer-v106.c'
dest.write_text(text[:begin]+helper+text[end:])
(work/'observer/identity.txt').write_text('DXR SHA256 '+sha(work/'retune/dsh.dxr')+'\nMAP SHA256 '+sha(work/'retune/dsh.map')+'\nKERNEL MAP SHA256 '+sha(kernel)+'\nPROC HEADER SHA256 '+sha(header)+'\n'+'\n'.join('%06o %012o'%r for r in rows)+'\n')
cmd=(old/'observer/command.sh').read_text().replace(str(source),str(dest)).replace(str(old/'observer/bin/pdp6'),str(work/'observer/bin/pdp6'))
(work/'observer/command.sh').write_text(cmd)
