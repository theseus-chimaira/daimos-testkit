#!/usr/bin/env python3
"""Rebind the existing V106 read-only SIMH stack/MM observer to LOGIN.
No kernel changes or new guest verification. Source and binary are private.
"""
import hashlib
from pathlib import Path
import re
import struct
import sys

old, work, dxr, login_map, kernel_map = map(Path, sys.argv[1:])
work.mkdir()
(work / 'bin').mkdir()
source = old / 'kx10_cpu-observer-v106.c'
text = source.read_text()
def read_map(path):
    return {n: int(v, 8) for n, v in (row.split() for row in path.read_text().splitlines())}

m = read_map(login_map)
k = read_map(kernel_map)
raw = dxr.read_bytes()
magic, count, tag = struct.unpack_from('<3Q', raw)
assert magic >> 18 == 0o447062 and tag & 0o777777 == 0o647022
assert tag >> 18 == count >> 18
# Match exact immutable text at four linked symbols, not process names.
rows = [(m[n]+i, struct.unpack_from('<Q', raw, 8*(3+m[n]+i-0o20))[0])
        for n in ('_start', 'u_s6_join', 'ulog_event', 'main') for i in range(8)]
assert len({pc for pc,v in rows}) == 32
assert all(0o20 <= pc < 0o20+(count >> 18) for pc,v in rows)
begin = text.index('/* Test-only observer. Does not write guest memory or CPU registers. */')
end = text.index('\n#endif', begin)
helper = text[begin:end]
helper, n = re.subn(r'(signature_v244\[\] = \{\n).*?(\n\};)',
    lambda a:a[1]+'\n'.join('    {0%oU,0%oULL},'%r for r in rows)+a[2], helper, flags=re.S)
assert n == 1
for name, addr in [('proc_current_slot',0o22561),('proc_table',0o22553),
                   ('proc_slots',0o22555),('mm_extent_count',0o22167),
                   ('mm_extents',0o22602),('proc_exit_current',0o13076)]:
    old_address = '0%oULL'%addr
    assert old_address in helper
    helper = helper.replace(old_address, '0%oULL'%k[name])
# Measure MM only while the matching LOGIN image is executing. A later
# DSH with the same PID must not contribute to LOGIN's physical peak.
needle = '/* V106: not measured. */'
assert helper.count(needle) == 3
helper = helper.replace(needle, 'das_obs_mm_v1(slot);', 2)
helper = helper.replace('unsigned i, sum = 0, count =',
                        'unsigned i, sum = 0, user = 0, uarea = 0, count =', 1)
a = '''        if ((type == 1U && owner == slot) ||
            (type == 3U && owner == 01000U+slot))
            sum += (span >> 18) & RMASK;'''
b = '''        if (type == 1U && owner == slot) user += (span >> 18) & RMASK;
        if (type == 3U && owner == 01000U+slot) uarea += (span >> 18) & RMASK;'''
assert a in helper
helper = helper.replace(a,b,1)
helper = helper.replace('    if (sum > o->peak) o->peak = sum;', '''    sum = user + uarea;
    if (sum > o->peak) {
        o->peak = sum;
        printf("\\nLOGINMM slot=%u user=%u uarea=%u total=%u\\n",slot,user,uarea,sum);
        fflush(stdout);
    }''',1)
for a,b in [('DSHBEGIN','LOGINBEGIN'),('DSHSTACK','LOGINSTACK'),('DSHEND','LOGINEND'),('DSHVM','LOGINVM')]:
    helper = helper.replace(a,b)
dest = work / 'kx10_cpu-observer-login-v7.c'
dest.write_text(text[:begin]+helper+text[end:])
cmd = (old/'command.sh').read_text().replace(str(source),str(dest)).replace(str(old/'bin/pdp6'),str(work/'bin/pdp6'))
assert str(dest) in cmd and str(work/'bin/pdp6') in cmd
(work/'command.sh').write_text(cmd)
(work/'identity.txt').write_text('DXR SHA256 '+hashlib.sha256(raw).hexdigest()+'\n'+
    'KERNEL MAP SHA256 '+hashlib.sha256(kernel_map.read_bytes()).hexdigest()+'\n'+
    '\n'.join('%06o %012o'%r for r in rows)+'\n')
