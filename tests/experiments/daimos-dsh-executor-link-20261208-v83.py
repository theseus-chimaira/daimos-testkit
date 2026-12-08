#!/usr/bin/env python3
"""Private V83: direct builtin operands, bounded executor and native equality."""
import os
import pathlib
import shlex
import shutil
import subprocess
import sys
import tempfile

repo = pathlib.Path(os.environ['DAIMOS_REPO']).resolve()
pre = pathlib.Path(os.environ['PDP10_PREFIX']) / 'bin'
base = pathlib.Path(sys.argv[1]).resolve()
link = pathlib.Path(sys.argv[2]).resolve()
here = pathlib.Path(__file__).resolve().parent
tmp = pathlib.Path(os.environ.get('TMPDIR') or str(pathlib.Path.home() / 'tmp'))
w = pathlib.Path(tempfile.mkdtemp(prefix='dsh-executor-link-v83.', dir=tmp))
print('Private candidate:', w, flush=True)
shutil.copytree(base / 'build', w / 'build')
for name in ['control.log', 'window.txt']:
    shutil.copy2(base / name, w / name)
d = w / 'build/userland/dsh'
q = w / 'build/userland/dsh-overlay-v32'

# Reproduce the exact original executor before compiling the candidate.
cmd = next(shlex.split(line) for line in (base/'control.log').read_text().splitlines() if ' -S dsh/dsh_exec.c ' in line)
i = cmd.index('-S')
cmd[i:] = ['-Idsh', '-I'+str(here), '-S', str(here/'dsh-v79-replay-20261207/source/dsh_exec.c'), '-o', str(w/'control-v83.s')]
subprocess.run(cmd, cwd=repo/'userland', check=True)
subprocess.run([str(pre/'das'), '-F', '-C', '-O', str(w/'control-v83.dobj'), str(w/'control-v83.s')], check=True)
assert (w/'control-v83.dobj').read_bytes() == (d/'dsh/dsh_exec.dobj').read_bytes()
cmd[i:] = ['-Idsh', '-I'+str(here), '-S', str(here/'daimos-dsh-executor-20261208-v83.c'), '-o', str(d/'dsh/dsh_exec.s')]
subprocess.run(cmd, cwd=repo/'userland', check=True)
p = d/'dsh/dsh_exec.s'
subprocess.run([str(pre/'das'), '-F', '-C', '-O', str(p.with_suffix('.dobj')), str(p)], check=True)
# Preserve the old DSH equality API; replace only its private emitted body.
p = d/'dsh/dsh_s6.s'
s = p.read_text()
a = s.index('\n\t.globl\tdsh_s6_eq_text\n')
b = s.index('; Fixed DSH SIXBIT object.', a)
p.write_text(s[:a]+'\n'+(here/'daimos-dsh-s6-eq-text-20261208-v83.s').read_text()+'\n'+s[b:])
subprocess.run([str(pre/'das'), '-F', '-C', '-O', str(p.with_suffix('.dobj')), str(p)], check=True)
shutil.copytree(base/'archive-v74',w/'archive-v74')
objects = [d/(n+'.dobj') for n in ('libc/crt0', 'libc/syscall', 'libc/gcc_startup',
           'dsh/dsh_var_pdp6', 'dsh/dsh_s6_pdp6_v20', 'libc/u', 'libc/text',
           'dsh/dsh_s6', 'dsh/dsh_env', 'dsh/dsh_heap', 'dsh/dsh_exec', 'dsh/dsh')]
objects += [q/(n+'.dobj') for n in ('dispatch', 'loader', 'interactive-dispatch')]
subprocess.run([str(pre/'p10fold'), '-m', '2', '-P', str(q/'resident.fold'), *map(str, objects)], check=True, stdout=subprocess.DEVNULL)
subprocess.run([sys.executable, here/'daimos-dlink-strip-dsh-20261207-v76.py', w, link], check=True)
