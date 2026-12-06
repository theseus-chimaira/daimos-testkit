#!/usr/bin/env python3
"""Verify physical allocation and instruction-boundary stack evidence.

The user-mode PC can equal a kernel breakpoint address. Exclude all
such false matches by the PDP-6 USER flag (000200 in SIMH). The trace
generator independently verifies the linked allocation commit sequence.
"""
import argparse
from collections import Counter
from pathlib import Path
import re

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--log", type=Path, required=True)
    p.add_argument("--map", type=Path, required=True)
    p.add_argument("--expected", type=int, required=True)
    p.add_argument("--vm-words", type=int, default=15360)
    p.add_argument("--stack-observer", action="store_true")
    a = p.parse_args()
    m = {n: int(v, 8) for n,v in
         (l.split() for l in a.map.read_text().splitlines())}
    s = a.log.read_text()
    addr = f'{m["proc_current_slot"]:o}'
    pat = (r'FLAGS:\s*([0-7]+)\s+FM2:\s*([0-7]+)\s+'
           r'FM3:\s*([0-7]+)\s+'+addr+r':\s*([0-7]+)')
    valid = []
    rejected = 0
    for hit in re.finditer(pat,s):
        flags, span, meta, current = (int(x,8) for x in hit.groups())
        if flags & 0o200:
            rejected += 1
            continue
        size, base = span >> 18, span & 0o777777
        kind, owner = (meta >> 18)&7, meta&0o777777
        if not size or not base or not 1 <= kind <= 4:
            raise ValueError(f"invalid committed allocation: {hit.group()}")
        valid.append((size, kind, owner, current))
    targets = Counter(owner for size,kind,owner,current in valid
                      if kind == 1 and size == a.vm_words)
    if sum(targets.values()) != a.expected:
        raise ValueError(f"target VM allocation count: {targets}")
    print(f"Committed inserts {len(valid)}, rejected user PC hits {rejected}")
    for owner,n in targets.items():
        areas = sum(1 for size,kind,o,current in valid
                    if size == 328 and kind == 3 and o == owner+0o1000)
        if areas < n:
            raise ValueError(f"missing u-area allocations for slot {owner}")
        # Strict conservative control: reject *any* new committed
        # extent while a target slot is executing, even for later
        # non-DAS commands reusing that slot. It can be shared, but
        # must not silently disappear from the budget.
        extra = [(size,kind,o) for size,kind,o,current in valid
                 if current == owner]
        if extra:
            raise ValueError(f"new extents while slot {owner} runs: {extra}")
        print(f"slot {owner}: {n} target VM allocations, {areas} u-area allocations, no new extents from active slot")
    own = a.vm_words + 328
    if own > 16384:
        raise ValueError(f"direct ownership exceeds 16K: {own}")
    print(f"Direct ownership {own} words, budget remainder {16384-own}")
    if a.stack_observer:
        pat = (r'DASOBS V1 slot=(\d+) vm=(\d+) own_peak=(\d+) '
               r'sp_initial=(\d+) sp_max=(\d+) insn=(\d+) bad=(\d+)')
        rows = [tuple(map(int,m.groups())) for m in re.finditer(pat,s)]
        if len(rows) != a.expected:
            raise ValueError(f"stack observer rows: {len(rows)}")
        for slot,vm,peak,initial,high,insn,bad in rows:
            if (slot not in targets or vm != a.vm_words or peak != own or
                bad or not vm-1024 <= initial <= high < vm or not insn):
                raise ValueError(f"invalid stack observation: {(slot,vm,peak,initial,high,insn,bad)}")
            used = high - (vm-1024) + 1
            print(f"slot {slot}: stack including startup {used}/1024, post-startup growth {high-initial}, user boundaries {insn}")
        high = max(r[4] for r in rows) - (a.vm_words-1024) + 1
        print(f"Max observed stack {high}/1024; free {1024-high}")
    print("PASS: measured disk-backed workload direct ownership and allocation control")

if __name__ == "__main__":
    main()
