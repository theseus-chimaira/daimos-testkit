#!/usr/bin/env python3
"""Append exact packed-word comparisons for the reachable native assemblies.

Follow NATIVE's dependency closure, including all runtime variants.  Do not
compare only a directory listing or glob: a missing output must fail the test.
The .S -> .DOBJ suffix rule is the only implicit dependency in this graph.
"""
import argparse
import re
from pathlib import Path

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('makefile', type=Path)
parser.add_argument('probes', type=Path)
args = parser.parse_args()

rules = {}
for line in args.makefile.read_text().replace('\\\n', ' ').splitlines():
    match = re.match(r'^(NATIVE|BUILD(?:/[A-Z0-9.-]+)?):\s*(.*)$', line)
    if match:
        rules.setdefault(match[1], []).extend(match[2].split())

assemblies = set()
visited = set()


def visit(target):
    if target in visited:
        return
    visited.add(target)
    if target.startswith('BUILD/') and target.endswith('.DOBJ'):
        visit(target[:-5] + '.S')
    elif target.startswith('BUILD/') and target.endswith('.S'):
        if target not in rules:
            raise ValueError('missing assembly recipe: ' + target)
        assemblies.add(target[6:])
    elif target == 'NATIVE' or target.startswith('BUILD/'):
        if target not in rules:
            raise ValueError('missing native build rule: ' + target)
        for dep in rules[target]:
            if dep == 'BUILD' or dep.startswith('BOOT/'):
                continue
            if not dep.startswith('BUILD/'):
                raise ValueError('unsupported native dependency: ' + dep)
            visit(dep)


visit('NATIVE')
if not assemblies:
    raise ValueError('empty assembly inventory')
if 'probe native-generation2-v1\n' not in args.probes.read_text():
    raise ValueError('generation-2 build must precede assembly comparisons')
if 'probe native-generation2-asm-' in args.probes.read_text():
    raise ValueError('assembly probes already present')

with args.probes.open('a') as out:
    out.write('\n# Exact 36-bit words, including ASCII7 padding and comments.\n')
    for name in sorted(assemblies):
        command = ('CD /OPTION/SOURCE/KCC AND CMP BUILD-G1/' + name
                   + ' BUILD/' + name + '; ECHO STATUS:$?')
        if len(command) > 180:
            raise ValueError('native DSH command length: ' + command)
        out.write('probe native-generation2-asm-' + name[:-2] + '-v1\n'
                  + 'command ' + command + '\n'
                  + 'line ^STATUS:0$\ntimeout 600\nend\n')
print('Assembly comparison inventory: %d files' % len(assemblies))
