#!/usr/bin/env python3
"""Rebuild private V78 on exact V77 inputs, preserving both overlay bundles."""
import os
import pathlib
import re
import shlex
import shutil
import subprocess
import sys
import tempfile

repo = pathlib.Path(os.environ['DAIMOS_REPO'])
pre = pathlib.Path(os.environ['PDP10_PREFIX']) / 'bin'
base = pathlib.Path(sys.argv[1]).resolve()  # V77 inputs
source = pathlib.Path(sys.argv[2]).resolve()
link = pathlib.Path(sys.argv[3]).resolve()
tmp = pathlib.Path(os.environ.get('TMPDIR') or str(pathlib.Path.home() / 'tmp'))
w = pathlib.Path(tempfile.mkdtemp(prefix='dsh-glob-link-v78.', dir=tmp))
print('Private candidate:', w, flush=True)
for name in ['build', 'archive-v74']:
    shutil.copytree(base / name, w / name)
for name in ['control.log', 'window.txt']:
    shutil.copy2(base / name, w / name)
d = w / 'build/userland/dsh'
q = w / 'build/userland/dsh-overlay-v32'
here = pathlib.Path(__file__).resolve().parent
executor = w / 'executor-v78.c'
subprocess.run([sys.executable, here / 'daimos-dsh-glob-range-20261207-v78.py', source, executor], check=True)
cmd = next(shlex.split(line) for line in (base / 'control.log').read_text().splitlines()
           if ' -S dsh/dsh_exec.c ' in line)
idx = cmd.index('-S')
cmd[idx:]=['-Idsh', '-I'+str(here), '-S', str(executor), '-o', str(d/'dsh/dsh_exec.s')]
subprocess.run(cmd, cwd=repo/'userland', check=True)

def assemble(src, obj):
    subprocess.run([str(pre / 'das'), '-F', '-C', '-O', str(obj), str(src)], check=True)

assemble(d/'dsh/dsh_exec.s', d/'dsh/dsh_exec.dobj')
# The private V77 profile has no other caller of this conversion.
# Retain the full libc source for other consumers. Check resident and
# overlay assembly before removing its exact emitted function extent.
for p in list(d.glob('*/*.s')) + list(q.glob('*.s')):
    if p == d/'libc/u.s':
        continue
    assert not re.search(r'\bu_s6_from_dirent\b', p.read_text()), p
src = d / 'libc/u.s'
s = src.read_text()
a = re.search(r'^\s*\.globl\s+u_s6_from_dirent\s*$', s, re.M).start()
b = s.index('\n\t.bss', a)
assert s[a:b].count('u_s6_from_dirent') == 2
src.write_text(s[:a] + '\n' + s[b:])
assemble(src, src.with_suffix('.dobj'))
objects = [d / (n + '.dobj') for n in ('libc/crt0', 'libc/syscall', 'libc/gcc_startup',
           'dsh/dsh_var_pdp6', 'dsh/dsh_s6_pdp6_v20', 'libc/u', 'libc/text',
           'dsh/dsh_s6', 'dsh/dsh_env', 'dsh/dsh_heap', 'dsh/dsh_exec', 'dsh/dsh')]
objects += [q / (n + '.dobj') for n in ('dispatch', 'loader', 'interactive-dispatch')]
subprocess.run([str(pre / 'p10fold'), '-m', '2', '-P', str(q / 'resident.fold'),
                *map(str, objects)], check=True, stdout=subprocess.DEVNULL)
subprocess.run([sys.executable, here/'daimos-dlink-strip-dsh-20261207-v76.py', w, link], check=True)
