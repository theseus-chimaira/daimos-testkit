#!/usr/bin/env python3
"""Private V88: shared native RUN encoding and compact job operations."""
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
w = pathlib.Path(tempfile.mkdtemp(prefix='dsh-executor-link-v88.', dir=tmp))
print('Private candidate:', w, flush=True)
shutil.copytree(base / 'build', w / 'build')
for name in ['control.log', 'window.txt']:
    shutil.copy2(base / name, w / name)
d = w / 'build/userland/dsh'
q = w / 'build/userland/dsh-overlay-v32'

# Reproduce the exact original executor before compiling the candidate.
cmd = next(shlex.split(line) for line in (base/'control.log').read_text().splitlines() if ' -S dsh/dsh_exec.c ' in line)
i = cmd.index('-S')
cmd[i:] = ['-Idsh', '-I'+str(here), '-S', str(here/'daimos-dsh-executor-20261208-v87.c'), '-o', str(w/'control-v88.s')]
subprocess.run(cmd, cwd=repo/'userland', check=True)
with (w/'control-v88.s').open('a') as f:f.write('\n'+(here/'daimos-dsh-argv-native-20261208-v87.s').read_text())
subprocess.run([str(pre/'das'), '-F', '-C', '-O', str(w/'control-v88.dobj'), str(w/'control-v88.s')], check=True)
assert (w/'control-v88.dobj').read_bytes() == (d/'dsh/dsh_exec.dobj').read_bytes()
cmd[i:] = ['-Idsh', '-I'+str(here), '-S', str(here/'daimos-dsh-executor-20261208-v88.c'), '-o', str(d/'dsh/dsh_exec.s')]
subprocess.run(cmd, cwd=repo/'userland', check=True)
p = d/'dsh/dsh_exec.s'
with p.open('a') as f:
    for name in ('daimos-dsh-argv-native-20261208-v87.s', 'daimos-dsh-run-append-pdp6-20261207-v65.s', 'daimos-dsh-job-fields-20261208-v88.s', 'daimos-dsh-run-env-20261208-v88.s'):
        f.write('\n'+(here/name).read_text())
subprocess.run([str(pre/'das'), '-F', '-C', '-O', str(p.with_suffix('.dobj')), str(p)], check=True)
shutil.copytree(base/'archive-v74',w/'archive-v74')
objects = [d/(n+'.dobj') for n in ('libc/crt0', 'libc/syscall', 'libc/gcc_startup',
           'dsh/dsh_var_pdp6', 'dsh/dsh_s6_pdp6_v20', 'libc/u', 'libc/text',
           'dsh/dsh_s6', 'dsh/dsh_env', 'dsh/dsh_heap', 'dsh/dsh_exec', 'dsh/dsh')]
objects += [q/(n+'.dobj') for n in ('dispatch', 'loader', 'interactive-dispatch')]
subprocess.run([str(pre/'p10fold'), '-m', '2', '-P', str(q/'resident.fold'), *map(str, objects)], check=True, stdout=subprocess.DEVNULL)
subprocess.run([sys.executable, here/'daimos-dlink-strip-dsh-20261207-v76.py', w, link], check=True)
