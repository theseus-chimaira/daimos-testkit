#!/usr/bin/env python3
"""Select valid native artifacts, reconstruct references and recovery probes.

Do not promote host objects to native build artifacts. The exact source
inventory and audit decide which native objects must be reassembled.
"""
import hashlib
from pathlib import Path
import re
import shutil
import subprocess
import sys

original, audit, verified, bootrefs, work = map(Path, sys.argv[1:])
fixtures = work / 'fixtures'
completed = fixtures / 'completed-v1'
refs = work / 'reference-v1'
completed.mkdir(parents=True)
refs.mkdir()
old = (original / 'completed-v1.list').read_text().splitlines()
rows = [line.split('\t') for line in (audit / 'audit.tsv').read_text().splitlines()]
assert len(rows) == 25
status = {row[0]: row[1] for row in rows}
assert set(status) == {n for n in old if n.endswith('.DOBJ')}
assert list(status.values()).count('SAME') == 3
assert list(status.values()).count('DIFF') == 22
subprocess.run(['sha256sum', '-c', str(original / 'completed-v1.sha256')], check=True)
source_names = [n for n in old if n.endswith('.S')]
assert len(source_names) == 26
objects = [n[:-2] + '.DOBJ' for n in source_names]
new = 'CCKIRWRITE-PARSE.DOBJ'
assert set(objects) == set(status) | {new}
for name in source_names:
    shutil.copyfile(original / 'completed-v1' / name, completed / name)
for name in status:
    shutil.copyfile(audit / name, refs / name)
    if status[name] == 'SAME':
        assert (original / 'completed-v1' / name).read_bytes() == (refs / name).read_bytes()
        shutil.copyfile(original / 'completed-v1' / name, completed / name)
shutil.copyfile(original / 'host-noopt-v1.dobj', refs / new)
assert (verified / new).read_bytes() == (refs / new).read_bytes()
shutil.copyfile(verified / new, completed / new)
names = [n for n in old if (completed / n).is_file()] + [new]
assert len(names) == 30
(fixtures / 'completed-v1.list').write_text('\n'.join(names) + '\n')
(fixtures / 'completed-v1.sha256').write_text(''.join(hashlib.sha256((completed / n).read_bytes()).hexdigest() + '  ' + str(completed / n) + '\n' for n in names))
(fixtures / 'link-build-v3').symlink_to((original / 'link-build-v3').resolve())
rules = {}
for line in (original / 'DAIMOS-MK-v1.txt').read_text().replace('\\\n',' ').splitlines():
    m = re.fullmatch(r'BUILD/([A-Z0-9.-]+\.DARC):\s+(.*)', line)
    if m:
        rules[m[1]] = m[2].split()
archives = [n for n in rules if all(dep.startswith('BUILD/') and dep[6:] in objects for dep in rules[n])]
assert archives == ['KCPP1.DARC','KCPP2.DARC','KCPP3.DARC','KPARSE1.DARC','KPARSE2.DARC','KPARSE3.DARC','KPARSE4.DARC']
for name in archives:
    subprocess.run(['darc','-o',str(refs / name)] + [str(refs / d[6:]) for d in rules[name]], check=True)
subprocess.run(['dlink','--daimos-uuo-relax','-b','020','-o',str(refs / 'KCPP.DXR'),'-M',str(work / 'KCPP-reference-v1.map')] + [str(bootrefs / name) for name in ('CRT0.DOBJ','BOOT.DOBJ','SYS.DOBJ','HELP.DOBJ')] + [str(refs / name) for name in ('DAIMOS-DRIVER.DOBJ','KCPP1.DARC','KCPP2.DARC','KCPP3.DARC')] + [str(bootrefs / 'LIBC.DARC')], check=True)
subprocess.run(['dxrcheck', str(refs / 'KCPP.DXR')], check=True)
with (work / 'probes').open('w') as f:
    def probe(name, cmd, extra='', timeout=600):
        cmd += '; ECHO STATUS:$?'
        assert len(cmd) <= 180, cmd
        f.write(f'probe {name}\ncommand {cmd}\nline ^STATUS:0$\n{extra}timeout {timeout}\nend\n')
    probe('recovery-cwd-v1','CD /OPTION/SOURCE/KCC')
    for name in objects:
        if status.get(name) == 'DIFF':
            probe('reassemble-' + name, 'DAS -A -F -C -O BUILD/'+name+' BUILD/'+name[:-5]+'.S', timeout=3600)
        probe('verify-'+name, 'CMP BUILD/'+name+' /CONFIG/REF/'+name)
    for name in archives:
        probe('archive-'+name,'DARC -O BUILD/'+name+' '+' '.join(rules[name]),timeout=3600)
        probe('verify-'+name,'CMP BUILD/'+name+' /CONFIG/REF/'+name)
    # All repaired objects and archives now exist, so restore timestamps
    # after the final directory mutation, in dependency order.
    inventory = source_names + objects + archives
    for n in inventory:
        probe('touch-before-link-'+n,'TOUCH BUILD/'+n)
    def forbidden(names):
        return ''.join('not_line ^MAKE: BUILD BUILD/'+n.replace('.',r'\.')+'$\n' for n in names)
    probe('kcpp-dry-v1','MAKE -N BUILD/KCPP.DXR', forbidden(inventory)+'contains MAKE: BUILD BUILD/KCPP.DXR\n',3600)
    probe('kcpp-link-v1','MAKE BUILD/KCPP.DXR', forbidden(inventory)+'contains MAKE: BUILD BUILD/KCPP.DXR\n',3600)
    probe('kcpp-compare-v1','CMP BUILD/KCPP.DXR /CONFIG/REF/KCPP.DXR')
    for n in inventory + ['KCPP.DXR']:
        probe('touch-resume-'+n,'TOUCH BUILD/'+n)
    probe('resume-dry-v1','MAKE -N NATIVE',forbidden(inventory+['KCPP.DXR']),3600)
    probe('resume-native-build-v1','MAKE NATIVE',forbidden(inventory+['KCPP.DXR'])+'not_contains RECIPE FAILED\nnot_contains Internal error\n',43200)
print('Prepared 26 assembly sources, 4 verified native objects, 22 reassemblies, 7 archives, KCPP link and full resume.',flush=True)
