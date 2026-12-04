#!/usr/bin/env python3
"""Decode the executive-mode SIMH physical memory snapshot after GO.

Use the map of the exact booted kernel. Refuse incomplete snapshots and
out-of-range pointers rather than interpreting missing words as zeros.
"""
import argparse
import re
from pathlib import Path

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('map', type=Path)
parser.add_argument('log', type=Path)
args = parser.parse_args()
syms = {}
for line in args.map.read_text().splitlines():
    fields = line.split()
    if len(fields) == 2 and re.fullmatch(r'[0-7]{6}', fields[1]):
        syms[fields[0]] = int(fields[1], 8)
s = args.log.read_text(errors='replace')
assert 'SNAPSHOT-BEGIN-V2' in s and 'SNAPSHOT-END-V2' in s
s = s.rsplit('SNAPSHOT-BEGIN-V2', 1)[1].split('SNAPSHOT-END-V2', 1)[0]
# The PTY may echo the harness's stop character during a natural HALT
# snapshot. Strip only that known terminal echo before parsing addresses.
s = re.sub(r'^\^E(?=[0-7]{1,6}:)', '', s, flags=re.M)
m = {int(a, 8): int(v, 8) for a, v in re.findall(r'^([0-7]{1,6}):\s+([0-7]{12})\s*$', s, re.M)}
assert len(m) == 0o1000000, ('incomplete 256K snapshot', len(m))
mask = 0o777777

def word(name):
    return m[syms[name]]

def fmt(v):
    return f'{v:012o}'

for name in ('proc_current_slot', 'proc_current_ptr', 'proc_high_slot',
             'proc_slots', 'proc_table', 'proc_runq_head', 'proc_sched_cursor',
             'proc_sched_kick', 'proc_timer_clock', 'proc_stack_highwater',
             'proc_exec_resv_head_v1933', 'mm_extent_count', 'mm_extent_capacity'):
    print(name, fmt(word(name)))
base = word('proc_table')
high = word('proc_high_slot')
assert 0 < high <= word('proc_slots') <= 64
assert 0 < base <= mask - 3 * high
extents = {}
count = word('mm_extent_count')
assert count <= word('mm_extent_capacity') <= 136
for i in range(count):
    p = syms['mm_extents'] + 2 * i
    span, meta = m[p], m[p + 1]
    b, size = span & mask, span >> 18
    kind, owner, pins = (meta >> 18) & 7, meta & mask, (meta >> 21) & 255
    assert b not in extents
    extents[b] = (size, kind, owner, pins)
    print(f'MM base={b:06o} words={size} type={kind} owner={owner:o} pins={pins}')
for slot in range(1, high):
    p = base + 3 * slot
    meta, vm, sched = (m[p + i] for i in range(3))
    state = sched >> 33
    print(f'slot={slot} state={state} transition={bool(meta & 0o200000)} meta={fmt(meta)} vm={fmt(vm)} sched={fmt(sched)}')
    if meta & 0o400000:
        u = meta >> 18
        assert 0 < u <= mask - 0o510
        print(f'  uarea={u:06o} extent={extents.get(u)} ctx_pc={fmt(m[u+0o20])} ctl={fmt(m[u+0o24])} finalize={fmt(m[u+0o67])} backing={fmt(m[u+0o506])} brk={fmt(m[u+0o507])}')
        print('  open FILE indices:', [i for i in range(16) if m[u + 0o26 + 2*i]])
    if vm != (1 << 36) - 1 and vm & mask:
        print('  vm extent:', extents.get(vm & mask))
head = word('proc_exec_resv_head_v1933')
seen = set()
while head:
    if head >= mask or head in seen:
        print('invalid/cyclic EXEC reservation link', fmt(head))
        break
    seen.add(head)
    print(f'EXEC reservation {head:06o} next={fmt(m[head])} vnode={fmt(m[head+1])}')
    head = m[head]
