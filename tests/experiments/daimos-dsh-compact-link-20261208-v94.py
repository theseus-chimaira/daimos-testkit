#!/usr/bin/env python3
"""Private V94: shared record normalization and bounded executor loops."""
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
w = pathlib.Path(tempfile.mkdtemp(prefix='dsh-compact-link-v94.', dir=tmp))
print('Private candidate:', w, flush=True)
shutil.copytree(base / 'build', w / 'build')
for name in ['control.log', 'window.txt']:
    shutil.copy2(base / name, w / name)
d = w / 'build/userland/dsh'
q = w / 'build/userland/dsh-overlay-v32'

# Compare the exact V93 executor object before replacing it.
cmd=next(shlex.split(line) for line in (base/'control.log').read_text().splitlines() if ' -S dsh/dsh_exec.c ' in line)
i=cmd.index('-S')
for version in (93,94):
    src=here/('daimos-dsh-executor-20261208-v%d.c'%version)
    out=w/'executor-control-v94.s' if version==93 else d/'dsh/dsh_exec.s'
    cmd[i:]=['-I'+str(here/'dsh-v79-replay-20261207/source'),'-Idsh','-I'+str(here),'-S',str(src),'-o',str(out)]
    subprocess.run(cmd,cwd=repo/'userland',check=True)
    with out.open('a') as f:f.write('\n'+(here/'daimos-dsh-argv-native-20261208-v87.s').read_text())
    subprocess.run([str(pre/'das'),'-F','-C','-O',str(out.with_suffix('.dobj')),str(out)],check=True)
    if version==93:assert out.with_suffix('.dobj').read_bytes()==(d/'dsh/dsh_exec.dobj').read_bytes()
shutil.copytree(base/'archive-v74',w/'archive-v74')
objects = [d/(n+'.dobj') for n in ('libc/crt0', 'libc/syscall', 'libc/gcc_startup',
           'dsh/dsh_var_pdp6', 'dsh/dsh_s6_pdp6_v20', 'libc/u', 'libc/text',
           'dsh/dsh_s6', 'dsh/dsh_env', 'dsh/dsh_heap', 'dsh/dsh_exec', 'dsh/dsh')]
objects += [q/(n+'.dobj') for n in ('dispatch', 'loader', 'interactive-dispatch')]
subprocess.run([str(pre/'p10fold'), '-m', '2', '-P', str(q/'resident.fold'), *map(str, objects)], check=True, stdout=subprocess.DEVNULL)
subprocess.run([sys.executable, here/'daimos-dlink-strip-dsh-20261207-v76.py', w, link], check=True)
