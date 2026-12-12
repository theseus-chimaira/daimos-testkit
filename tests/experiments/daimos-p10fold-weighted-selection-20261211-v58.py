#!/usr/bin/env python3
"""Compare V58 weighted selection with exhaustive enumeration on small inputs."""
import importlib.util
import itertools
import random
from pathlib import Path
import sys

path = Path(sys.argv[1]) if len(sys.argv) > 1 else Path.home() / 'git/daimos-tools/research/p10super-p10fold-20261211-v58/select-weighted-v58.py'
spec = importlib.util.spec_from_file_location('selector_v37', path)
v37 = importlib.util.module_from_spec(spec)
spec.loader.exec_module(v37)


def overlap(a, b):
    return a[0] == b[0] and max(a[1], b[1]) < min(a[1] + a[2], b[1] + b[2])


def check(groups, cost):
    choices = {}
    for group in groups:
        for a, removable in group:
            if removable:
                choices.setdefault(a, set()).update(b for b, _ in group if not overlap(a, b))
    best = 0
    for n in range(len(choices) + 1):
        for donors in itertools.combinations(choices, n):
            if any(overlap(a, b) for a, b in itertools.combinations(donors, 2)):
                continue
            if all(any(not any(overlap(b, d) for d in donors) for b in choices[a]) for a in donors):
                best = max(best, sum(a[2]-cost for a in donors))
    score, rules, _, complete, _ = v37.select(groups, 100000, cost)
    assert complete and score == best, (groups, score, best)
    assert sum(a[2]-cost for a, _ in rules) == score
    assert not any(overlap(a, b) for a, b in itertools.combinations([a for a, _ in rules], 2))
    assert all(b in choices[a] and not any(overlap(b, d) for d, _ in rules) for a, b in rules)


# Shared retained anchor, conflicting donors, donor-as-anchor cycles,
# disconnected components, and empty input.
check([], 1)
check([[((0, 0, 2), 1), ((1, 0, 2), 0)], [((2, 0, 2), 1), ((1, 1, 2), 0)]], 1)
check([[((0, 0, 2), 1), ((1, 0, 2), 1)], [((0, 1, 3), 1), ((2, 0, 3), 0)]], 1)
rng = random.Random(37)
for _ in range(500):
    groups = []
    for _ in range(rng.randrange(1, 5)):
        n = rng.randrange(1, 4)
        occurrences = {(rng.randrange(3), rng.randrange(5), n): rng.randrange(2) for _ in range(rng.randrange(2, 5))}
        groups.append(list(occurrences.items()))
    for cost in (0, 1, 2, 3):
        check(groups, cost)
print('p10fold-weighted-selection-v58: PASS (2003 exhaustive comparisons)')
