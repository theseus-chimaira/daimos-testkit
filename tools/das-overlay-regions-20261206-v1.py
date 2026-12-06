#!/usr/bin/env python3
"""Inventory native KCC assembler regions and static references.

Input: unmodified compiler assembly, corresponding DAS -L labels and DOBJ.
Addresses are assembled offsets (not source-line estimates). A named text
span can include local tables, helper routines and implicit literal pool.
The graph is static, not a proof of indirect call targets or live ranges.
"""
import argparse
import bisect
import collections
import pathlib
import re
import struct

NAMED = re.compile(r'^([A-Za-z_$][\w$]*):')
LABEL = re.compile(r'^([A-Za-z_$%][\w$%]*):')
TOKEN = re.compile(r'(?<![\w$%])([A-Za-z_$%][\w$%]*)')
SECTIONS = {'.text', '.data', '.bss'}


def inventory(asm, labels, dobj):
    words = struct.unpack('<5Q', dobj.read_bytes()[:40])
    if words[0] != 0o445742522100:
        raise ValueError('expected untagged DOBJ1')
    text, data, bss = words[1] >> 18, words[1] & 0o777777, words[2] >> 18
    limits = {'.text': (0, text), '.data': (text, text + data),
              '.bss': (text + data, text + data + bss)}
    offsets = {}
    for line in labels.read_text(encoding='ascii').splitlines():
        name, address = line.split()
        if name in offsets:
            raise ValueError('duplicate label ' + name)
        offsets[name] = int(address, 8)
    entries = collections.defaultdict(list)
    refs = collections.Counter()
    calls = collections.Counter()
    lines = asm.read_text(encoding='ascii').splitlines()
    section = None
    for line_number, line in enumerate(lines, 1):
        stripped = line.strip()
        if stripped in SECTIONS:
            section = stripped
            continue
        match = NAMED.match(line)
        if match:
            name = match[1]
            if section is None or name not in offsets:
                raise ValueError('missing section/address for ' + name)
            entries[section].append((offsets[name], name, line_number))
    regions = {}
    for sec, (start, end) in limits.items():
        current = sorted(entries[sec])
        if not current:
            if start != end:
                raise ValueError('unaccounted section ' + sec)
            continue
        if current[0][0] != start:
            raise ValueError('unaccounted leading span in ' + sec)
        for (addr, name, lineno), (next_addr, _, _) in zip(current, current[1:] + [(end, '', 0)]):
            if not start <= addr <= next_addr <= end:
                raise ValueError('invalid section span ' + name)
            regions[name] = (sec, addr, next_addr - addr, lineno)
    # Resolve local labels by assembled address rather than by their
    # textual placement. KCC may switch to DATA then back to TEXT, and
    # anonymous code/table labels can precede the next named region.
    local_owners = {}
    ranges = {}
    for sec in SECTIONS:
        ranges[sec] = sorted((addr, name) for name, (s, addr, _, _) in
                             regions.items() if s == sec)
    section = None
    for line in lines:
        stripped = line.strip()
        if stripped in SECTIONS:
            section = stripped
            continue
        match = LABEL.match(line)
        if not match or section is None:
            continue
        name = match[1]
        if name not in offsets:
            continue
        addr = offsets[name]
        es = ranges[section]
        idx = bisect.bisect_right(es, (addr, chr(127))) - 1
        if idx >= 0:
            local_owners[name] = name if name in regions else es[idx][1]
    # Named references include routine pointers and global data accesses.
    # This is not a complete dynamic call graph or liveness proof.
    section = owner = None
    for line in lines:
        stripped = line.strip()
        if stripped in SECTIONS:
            section, owner = stripped, None
            continue
        match = LABEL.match(line)
        if match:
            owner = local_owners.get(match[1], owner)
            stripped = line[match.end():].strip()
        if not owner or not stripped or stripped.startswith(('.globl', '.extern')):
            continue
        mnemonic = stripped.split(None, 1)[0].upper()
        operands = stripped[len(mnemonic):]
        targets = TOKEN.findall(operands)
        for target in targets:
            dst = local_owners.get(target, target)
            if dst != owner and (dst in regions or target.startswith('dsys_')):
                refs[owner, dst] += 1
                if mnemonic in ('PUSHJ', 'JRST'):
                    calls[owner, dst] += 1
        if mnemonic == 'PUSHJ' and (not any(
                n in local_owners or n.startswith('dsys_') for n in targets)
                or '@' in operands or '(' in operands):
            calls[owner, '<indirect-or-unclassified>'] += 1
    return regions, refs, calls, (text, data, bss)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ('asm', 'labels', 'dobj', 'out'):
        parser.add_argument('--' + name, required=True, type=pathlib.Path)
    args = parser.parse_args()
    regions, refs, calls, counts = inventory(args.asm, args.labels, args.dobj)
    args.out.mkdir(parents=True, exist_ok=False)
    with (args.out / 'regions.tsv').open('w', encoding='ascii') as f:
        f.write('name\tsection\taddress_octal\twords\tasm_line\n')
        for name, (sec, addr, size, line) in sorted(regions.items(), key=lambda x: (x[1][0], x[1][1])):
            f.write(f'{name}\t{sec}\t{addr:06o}\t{size}\t{line}\n')
    for filename, edges in [('references.tsv', refs), ('calls.tsv', calls)]:
        with (args.out / filename).open('w', encoding='ascii') as f:
            f.write('source\ttarget\tsites\n')
            for (a, b), count in sorted(edges.items()):
                f.write(f'{a}\t{b}\t{count}\n')
    for sec, count in zip(('.text', '.data', '.bss'), counts):
        assert sum(v[2] for v in regions.values() if v[0] == sec) == count
        print(f'{sec}: {count} words')
    print(f'{len(regions)} regions; {len(refs)} named reference edges; '
          f'{len(calls)} call/tail-transfer edges (static; not execution counts)')


if __name__ == '__main__':
    main()
