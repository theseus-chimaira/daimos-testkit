#!/usr/bin/env python3
"""Recheck the retained V46 literal audit, not a general TEXT folder.

Usage: script V47_EVIDENCE V46_OVERLAY_BUILD NEW_PLAN
Inputs: byte-matched DOBJ files, DAS LPOOL/LREC and label traces, exact
resident object order. The original source-corpus identity is mandatory.
No installed tools or production build are changed.
"""
import collections
import hashlib
from pathlib import Path
import shlex
import struct
import sys

HALF = 0o777777
READ_ONLY = {0o200, 0o270, 0o274, 0o312, 0o315, 0o316, 0o317}


def eligible(text, pos, size, base, relocs, incoming, labels, protected):
    if size != 1 or relocs[pos] or pos in labels or pos in protected:
        return False
    refs = incoming[pos]
    return bool(refs) and all(
        sec == 1 and typ == 1 and off < base and
        text[off] >> 27 in READ_ONLY and (text[off] >> 18 & 31) == 0
        for sec, off, typ in refs)


def negative_controls():
    words = [0o200040000002, 0o263740000000, 42]
    relocs = collections.defaultdict(list)
    incoming = collections.defaultdict(list, {2: [(1, 0, 1)]})
    assert eligible(words, 2, 1, 2, relocs, incoming, set(), set())
    for word in (0o202040000002, 0o200041000002, 0o200060000002):
        assert not eligible([word] + words[1:], 2, 1, 2, relocs,
                            incoming, set(), set())
    assert not eligible(words, 2, 2, 2, relocs, incoming, set(), set())
    assert not eligible(words, 2, 1, 2, relocs, incoming, {2}, set())
    assert not eligible(words, 2, 1, 2, relocs, incoming, set(), {2})
    relocs[2] = [(1, 1, 0, 0)]
    assert not eligible(words, 2, 1, 2, relocs, incoming, set(), set())
    relocs.clear()
    incoming[2] = [(2, 0, 1)]
    assert not eligible(words, 2, 1, 2, relocs, incoming, set(), set())


def read_object(path):
    raw = path.read_bytes()
    assert len(raw) % 8 == 0
    a = struct.unpack('<%dQ' % (len(raw) // 8), raw)
    assert all(v < 1 << 36 for v in a)
    t, d = a[1] >> 18, a[1] & HALF
    p = 5 + t + d
    labels = set()
    for _ in range(a[2] & HALF):
        h, v = a[p:p+2]
        p += 2 + ((h >> 18 & 0o77) + 3) // 4
        if h >> 33 & 7 == 1 and h >> 30 & 7 == 1:
            labels.add(v)
    relocs = collections.defaultdict(list)
    incoming = collections.defaultdict(list)
    for _ in range(a[3] >> 18):
        r0, r1, add = a[p:p+3]
        p += 3
        sec, typ, target = r0 >> 33 & 7, r0 >> 30 & 7, r0 >> 27 & 7
        off = r0 & HALF
        assert typ in (1, 2, 3, 4)
        if sec == 1:
            relocs[off].append((typ, target, r1 & HALF, add))
        if typ in (1, 3) and target == 1:
            incoming[add].append((sec, off, typ))
    assert p == len(a)
    return a[5:5+t], labels, relocs, incoming


def records(path):
    lines = path.read_text().splitlines()
    headers = [l.split() for l in lines if l.startswith('LPOOL ')]
    assert len(headers) == 1
    base, words, count = map(int, headers[0][1:])
    spans = []
    end = base
    for line in lines:
        if line.startswith('LREC '):
            _, pos, size, expr = line.split(' ', 3)
            pos, size = int(pos), int(size)
            assert pos == end and size in (1, 2)
            spans.append((pos, size, expr))
            end += size
    assert end == base + words and len(spans) == count
    return base, spans


def main():
    work, overlay, dest = map(Path, sys.argv[1:])
    assert hashlib.sha256((overlay/'dsh.dxr').read_bytes()).hexdigest() == \
        '071733cf2461a66a97f0105e59ba3beb52c45d96cc43acee28b33a629596ec72'
    negative_controls()
    objs = [Path(p) for p in shlex.split((work/'link-objects.txt').read_text())]
    assert objs.pop().suffix == '.a' and len(objs) == 15
    plan = (overlay/'resident.fold').read_text()
    protected = collections.defaultdict(set)
    assert plan.splitlines()[0] == 'P10FOLD1'
    for line in plan.splitlines()[1:]:
        kind, donor, do, anchor, ao, n = line.split('\t')
        assert kind == 'FOLD'
        for obj, off in ((donor, do), (anchor, ao)):
            protected[Path(obj)].update(range(int(off, 8), int(off, 8)+int(n, 8)))
    groups = collections.defaultdict(list)
    total = collections.Counter()
    for obj in sorted(objs, key=lambda x: x.stem):
        audited = work/'objects'/obj.name
        assert audited.read_bytes() == obj.read_bytes(), obj
        text, labels, relocs, incoming = read_object(audited)
        labels.update(int(l.split()[-1], 8) for l in audited.with_suffix('.labels').read_text().splitlines())
        base, spans = records(audited.with_suffix('.literals'))
        assert base + sum(size for _, size, _ in spans) == len(text)
        if spans:
            assert text[base-1] in (0o263740000000, 0o254000000000)
        for pos, size, _ in spans:
            total['words'] += size
            if size == 1 and not relocs[pos]:
                total['absolute'] += 1
            if eligible(text, pos, size, base, relocs, incoming, labels, protected[obj]):
                groups[text[pos]].append((obj, pos))
    extra = []
    for group in groups.values():
        anchor, ap = group[0]
        for obj, pos in group[1:]:
            extra.append(f'FOLD\t{obj}\t{pos:o}\t{anchor}\t{ap:o}\t1\n')
    assert total == {'words': 113, 'absolute': 87} and len(extra) == 26
    # Refuse overwriting a retained artifact.
    with dest.open('x') as out:
        out.write(plan + ''.join(extra))
    print('PASS 15 matched objects, 113 literals, 87 absolute, 26 folds; 8 negative controls')


if __name__ == '__main__':
    main()
