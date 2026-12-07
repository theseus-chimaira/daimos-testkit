#!/usr/bin/env python3
"""Check one complete overlay startup per DSH lifetime in a matched trace.

This is a logical I/O test, not a tape-positioning measurement. The
observer must identify the exact image and report successful calls.
The interactive parent remains alive until the orderly system HALT.
"""
import argparse
import collections
from pathlib import Path
import re
import struct

p = argparse.ArgumentParser(description=__doc__)
p.add_argument('--log', required=True, type=Path)
p.add_argument('--bundle', required=True, type=Path)
p.add_argument('--results', required=True, type=Path)
p.add_argument('--parent', type=int, default=3)
p.add_argument('--workers', type=int, default=3)
a = p.parse_args()
raw = a.bundle.read_bytes()
assert len(raw) % 8 == 0
words = len(raw) // 8
primary = struct.unpack_from('<Q', raw, 24)[0] & 0o777777
assert 0 < primary < words
log = a.log.read_text(errors='replace')
for marker in ('STACK RANGE', 'DSHBRK INVALID', 'DSHIO LOW FD'):
    assert marker not in log, marker
results = a.results.read_text().splitlines()
assert results and all(s.startswith('PASS\t') for s in results)
assert any(s.startswith('PASS\torderly-halt\t') for s in results)
active = {}
finished = []
for line in log.splitlines():
    m = re.search(r'DSHBEGIN variant=(\d+) slot=(\d+)', line)
    if m:
        variant, slot = map(int, m.groups())
        assert slot not in active, 'duplicate lifetime'
        active[slot] = (variant, [])
    m = re.search(r'DSHIO variant=(\d+) slot=(\d+) op=(\d+) pos=(\d+) arg=(\d+) whence=(\d+) ret=([0-7]+)', line)
    if m:
        variant, slot, op, pos, arg, whence = map(int, m.groups()[:6])
        assert active[slot][0] == variant
        active[slot][1].append((op, pos, arg, whence, int(m[7], 8)))
    m = re.search(r'DSHEND variant=(\d+) slot=(\d+)', line)
    if m:
        variant, slot = map(int, m.groups())
        assert active[slot][0] == variant
        finished.append((slot, active.pop(slot)[1]))
assert set(active) == {a.parent}, 'interactive parent did not survive'
assert len(finished) == a.workers, 'unexpected worker count'
assert all(slot != a.parent for slot, _ in finished)
for slot, events in [(a.parent, active[a.parent][1])] + finished:
    expected = words if slot == a.parent else primary
    counts = collections.Counter(e[0] for e in events)
    assert counts[1] == counts[4] == 1 and counts[2] == 2, (slot, counts)
    assert set(counts) == {1, 2, 3, 4}
    assert events[0][0] == 1 and events[0][-1] >= 3
    assert events[-1] == (4, expected, 0, 0, 0)
    assert events[1] == (3, 0, 4, 0, 4)
    assert events[2] == (2, 4, 0, 2, words)
    assert events[3] == (2, words, 4, 0, 4)
    pos = 4
    for op, offset, arg, whence, ret in events[4:-1]:
        assert op == 3 and offset == pos and 0 < ret == arg <= 128
        pos += ret
    assert pos == expected, (slot, pos, expected)
    print('PASS slot=%d startup_words=%d reads=%d no_reload=1' %
          (slot, expected, counts[3]))
print('PASS %d probes, %d script lifetimes, one interactive lifetime' %
      (len(results), len(finished)))
