#!/usr/bin/env python3
"""Private V80: exact V79 input set, native decimal library and expansion."""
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
w = pathlib.Path(tempfile.mkdtemp(prefix='dsh-decimal-link-v80.', dir=tmp))
print('Private candidate:', w, flush=True)
shutil.copytree(base / 'build', w / 'build')
for name in ['control.log', 'window.txt']:
    shutil.copy2(base / name, w / name)
d = w / 'build/userland/dsh'
q = w / 'build/userland/dsh-overlay-v32'
source = w / 'env-v80.c'
subprocess.run([sys.executable, here/'daimos-dsh-decimal-20261207-v80.py', repo/'userland/dsh/dsh_env.c', source], check=True)
cmd = next(shlex.split(line) for line in (base/'control.log').read_text().splitlines() if ' -S dsh/dsh_env.c ' in line)
idx = cmd.index('-S')
cmd[idx:] = ['-Idsh', '-S', str(repo/'userland/dsh/dsh_env.c'), '-o', str(w/'env-control.s')]
subprocess.run(cmd, cwd=repo/'userland', check=True)

def assemble(src, obj):
    subprocess.run([str(pre/'das'), '-F', '-C', '-O', str(obj), str(src)], check=True)

assemble(w/'env-control.s', w/'env-control.dobj')
assert (w/'env-control.dobj').read_bytes() == (d/'dsh/dsh_env.dobj').read_bytes()
cmd[idx:] = ['-Idsh', '-S', str(source), '-o', str(d/'dsh/dsh_env.s')]
subprocess.run(cmd, cwd=repo/'userland', check=True)
assemble(d/'dsh/dsh_env.s', d/'dsh/dsh_env.dobj')
# Replace only the old emitted u_put_uint body. Other V79 audited entries
# stay exactly as before. This is a private size experiment, not a source
# change to the production u.c or an alternative installed ABI.
p = d/'libc/u.s'
s = p.read_text()
a = s.index('\n\t.globl\tu_put_uint\n')
b = s.index('\n\t.globl\tu_put_octal\n', a)
p.write_text(s[:a]+'\n'+(here/'daimos-dsh-put-uint-20261207-v80.s').read_text()+s[b:])
assemble(p, p.with_suffix('.dobj'))
subprocess.run(['make', '-s', '-j4', 'CC=kcc', 'BUILD_ROOT='+str(w/'archive-v74'), 'build'], cwd=repo/'userland/libc', check=True)
objects = [d/(n+'.dobj') for n in ('libc/crt0', 'libc/syscall', 'libc/gcc_startup',
           'dsh/dsh_var_pdp6', 'dsh/dsh_s6_pdp6_v20', 'libc/u', 'libc/text',
           'dsh/dsh_s6', 'dsh/dsh_env', 'dsh/dsh_heap', 'dsh/dsh_exec', 'dsh/dsh')]
objects += [q/(n+'.dobj') for n in ('dispatch', 'loader', 'interactive-dispatch')]
subprocess.run([str(pre/'p10fold'), '-m', '2', '-P', str(q/'resident.fold'), *map(str, objects)], check=True, stdout=subprocess.DEVNULL)
subprocess.run([sys.executable, here/'daimos-dlink-strip-dsh-20261207-v76.py', w, link], check=True)
