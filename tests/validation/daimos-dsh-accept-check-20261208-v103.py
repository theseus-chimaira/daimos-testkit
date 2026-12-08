#!/usr/bin/env python3
"""Check V103 pressure witness without trusting a fixed-width COMM name.

Return 1 if the agreed runtime ceiling is exceeded, 2 for invalid
measurement/evidence. Functional success is not a memory-gate pass.
"""
import argparse
from pathlib import Path
import re
import sys

p = argparse.ArgumentParser(description=__doc__)
p.add_argument('work', type=Path)
p.add_argument('--ceiling', type=int, default=12288)
p.add_argument('--slot', type=int, default=3)
a = p.parse_args()

try:
    results = (a.work/'run/results.tsv').read_text().splitlines()
    assert len(results) == 9 and all(s.startswith('PASS\t') for s in results)
    assert any(s.startswith('PASS\torderly-halt\t') for s in results)
    assert 'state=CLEAN' in (a.work/'postflight.log').read_text()
    terminal = (a.work/'run/dcs0.log').read_text(errors='replace')
    expected = {'V103-A:0'} | {'V103-V%02d:0'%i for i in range(55)} | {'V103-Z%d:0'%i for i in range(8)}
    assert expected <= set(terminal.splitlines())
    assert 'N:23' in terminal.splitlines()
    # The first nine columns are numeric. COMM may contain spaces.
    rows = [s.split(None, 9) for s in terminal.splitlines()]
    rows = [r for r in rows if len(r) == 10 and all(v.isdecimal() for v in r[:9])]
    parents = {int(r[1]) for r in rows if r[9].strip() == 'PS'}
    assert parents == {a.slot}, parents
    ps = max(int(r[3]) for r in rows if int(r[0]) == a.slot)
    log = (a.work/'run/simh.log').read_text(errors='replace')
    assert 'STACK RANGE' not in log and 'DSHBRK INVALID' not in log
    assert 'DSHIO LOW FD' not in log
    match = 'variant=1 slot=%d '%a.slot
    initial = int(re.search('DSHBEGIN '+match+r'vm=(\d+)',log)[1])
    vm = max(map(int,re.findall('DSHVM '+match+r'words=(\d+)',log)))
    brk = max(map(int,re.findall('DSHBRK '+match+r'floor=\d+ brk=(\d+)',log)))
    sp = max(map(int,re.findall('DSHSTACK '+match+r'pc=[0-7]+ sp=(\d+)',log)))
    assert ((brk+1023)//1024)*1024 == vm and vm >= ps
    assert initial-1024 <= sp < initial
except (AssertionError, OSError, TypeError, ValueError, IndexError) as e:
    print('INVALID V103 evidence:', e, file=sys.stderr)
    sys.exit(2)
print('Functional probes %d/%d; all 64 assignment status witnesses; CLEAN'%(len(results),len(results)))
print('Initial rounded=%d BRK peak=%d heap extent=%d VM peak=%d PS=%d stack max=%d'%(initial,brk,brk-initial,vm,ps,sp))
if vm > a.ceiling:
    print('FAIL runtime ceiling=%d excess=%d raw BRK excess=%d'%(a.ceiling,vm-a.ceiling,max(0,brk-a.ceiling)))
    sys.exit(1)
print('PASS runtime ceiling=%d for this workload (not worst-case proof)'%a.ceiling)
