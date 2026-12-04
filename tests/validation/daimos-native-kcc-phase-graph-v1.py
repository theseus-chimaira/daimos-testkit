#!/usr/bin/env python3
"""Check native guest phase membership and defines against host bootstrap."""
import os
import re
from pathlib import Path

root = Path(os.environ.get('KCC_REPO', str(Path.home() / 'git/kcc')))
common = (root / 'common.mk').read_text().replace('\\\n', ' ')
native = (root / 'native.mk').read_text().replace('\\\n', ' ')
guest = (root / 'daimos.mk').read_text().replace('\\\n', ' ')
rules = {}
recipes = {}
for line in guest.splitlines():
    if line.startswith('\t'):
        recipes.setdefault(target, []).append(line.strip())
    elif re.match(r'^BUILD/[^ ]+:', line):
        target, deps = line.split(':', 1)
        rules.setdefault(target, []).extend(deps.split())
    else:
        target = ''

def modules(target):
    result = []
    for dep in rules[target]:
        if dep.startswith('BUILD/') and dep.endswith('.DARC'):
            result.extend(modules(dep))
        elif dep.startswith('BUILD/') and dep.endswith('.DOBJ'):
            result.append(dep[6:-5].lower())
    return result

def inventory(text, variable, extension):
    items = []
    for value in re.findall(r'^' + variable + r'\s*\+?=\s*(.*)$', text, re.M):
        items.extend(re.findall(r'\$\(NATIVE_BUILD_DIR\)/([\w-]+)\.' + extension + r'\b', value))
    return items

for phase in ('CPP', 'PARSE', 'GEN', 'OPT'):
    expected = inventory(common, 'NATIVE_K' + phase + '_MODULES', 'c')
    actual = [name for name in modules('BUILD/K' + phase + '.DXR')
              if name.startswith('cc')]
    assert actual == expected, (phase, expected, actual)
    selected = inventory(native, 'NATIVE_' + phase + '_ASMS', 's')
    if phase == 'CPP':
        # Matching omissions in both build graphs are not sufficient:
        # ccpp.c must actually compile the macro-only split frontend.
        assert 'ccpp' in selected, 'CCPP must use KCC_PHASE_CPP'
    for name in expected:
        recipe, = recipes['BUILD/' + name.upper() + '.S']
        defines = set(re.findall(r'-D(KCC_[A-Z0-9_]+)=1', recipe))
        wanted = {'KCC_PHASE_' + phase} if name in selected else set()
        if wanted and phase == 'CPP':
            wanted.add('KCC_NATIVE_MERGED_V64J')
        if wanted and phase == 'GEN':
            wanted.add('KCC_GEN_HELPERS_V65A')
        assert defines == wanted, (phase, name, wanted, defines)
    print('PASS', phase, len(expected), 'ordered modules and phase defines')
assert 'BUILD/BOOT-GEN-V67C.DOBJ' in rules['BUILD/KGEN.DXR']
# The guest uses shorter versioned stems to fit D6FS's 24-character
# component limit; hosted runtime filenames remain independent.
assert 'chain-gen-v67c' in modules('BUILD/KGEN.DXR')
assert 'chain-parse-v63y' in modules('BUILD/KPARSE.DXR')
assert 'RUNTIME/DAIMOS-CHAIN.C' in rules['BUILD/CHAIN-GEN-V67C.S']
assert 'RUNTIME/DAIMOS-CHAIN.C' in rules['BUILD/CHAIN-PARSE-V63Y.S']
assert '-DKCC_BOOT_GEN_V67C=1' in recipes['BUILD/BOOT-GEN-V67C.S'][0]
assert '-DKCC_BOOT_BACKEND_V64V=1' in recipes['BUILD/BOOT-GEN-V67C.S'][0]
assert '-DKCC_CHAIN_GEN_V67C=1' in recipes['BUILD/CHAIN-GEN-V67C.S'][0]
assert '\t@$(NATIVE_DAS) -A -F -C -O $@ $<' in guest
print('PASS KGEN runtime selection and packed ASCII7 assembly')
