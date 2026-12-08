#!/usr/bin/env python3
"""Private V99: typed shared glob scratch and streaming alias masks."""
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
w = pathlib.Path(tempfile.mkdtemp(prefix='dsh-scratch-link-v99.', dir=tmp))
print('Private candidate:', w, flush=True)
shutil.copytree(base / 'build', w / 'build')
for name in ['control.log', 'window.txt']:
    shutil.copy2(base / name, w / name)
d = w / 'build/userland/dsh'
q = w / 'build/userland/dsh-overlay-v32'

# Compare the exact V98 executor object before replacing it.
cmd=next(shlex.split(line) for line in (base/'control.log').read_text().splitlines() if ' -S dsh/dsh_exec.c ' in line)
i=cmd.index('-S')
# Extend the existing union with a layout-compatible private view.
headers=w/'headers-v99';headers.mkdir()
header=(repo/'userland/dsh/dsh.h').read_text()
marker='union dsh_transient_v43 {\n'
assert header.count(marker)==1
header=header.replace(marker,(here/'daimos-dsh-glob-scratch-20261208-v99.h').read_text()+'\n'+marker+'        struct dsh_glob_scratch_v99 glob;\n')
(headers/'dsh.h').write_text(header)
for version in (98,99):
    src=here/('daimos-dsh-executor-20261208-v%d.c'%version)
    out=w/'executor-control-v99.s' if version==98 else d/'dsh/dsh_exec.s'
    cmd[i:]=['-I'+str(here/'dsh-v79-replay-20261207/source'),'-Idsh','-I'+str(here),'-S',str(src),'-o',str(out)]
    if version==99:cmd.insert(i,'-I'+str(headers))
    subprocess.run(cmd,cwd=repo/'userland',check=True)
    with out.open('a') as f:f.write('\n'+(here/'daimos-dsh-argv-native-20261208-v87.s').read_text())
    subprocess.run([str(pre/'das'),'-F','-C','-O',str(out.with_suffix('.dobj')),str(out)],check=True)
    if version==98:assert out.with_suffix('.dobj').read_bytes()==(d/'dsh/dsh_exec.dobj').read_bytes()
# The defining TU must use the same union view. Prove that its object
# is unchanged, including the reserved transient object's extent.
cmd=next(shlex.split(line) for line in (base/'control.log').read_text().splitlines() if ' -S dsh/dsh.c ' in line)
i=cmd.index('-S')
cmd[i:]=['-I'+str(headers),'-I'+str(here/'dsh-v79-replay-20261207/source'),'-Idsh','-I'+str(here),'-S',str(here/'daimos-dsh-main-20261208-v90.c'),'-o',str(w/'main-v99.s')]
subprocess.run(cmd,cwd=repo/'userland',check=True)
subprocess.run([str(pre/'das'),'-F','-C','-O',str(w/'main-v99.dobj'),str(w/'main-v99.s')],check=True)
assert (w/'main-v99.dobj').read_bytes()==(d/'dsh/dsh.dobj').read_bytes()
shutil.copytree(base/'archive-v74',w/'archive-v74')
objects = [d/(n+'.dobj') for n in ('libc/crt0', 'libc/syscall', 'libc/gcc_startup',
           'dsh/dsh_var_pdp6', 'dsh/dsh_s6_pdp6_v20', 'libc/u', 'libc/text',
           'dsh/dsh_s6', 'dsh/dsh_env', 'dsh/dsh_heap', 'dsh/dsh_exec', 'dsh/dsh')]
objects += [q/(n+'.dobj') for n in ('dispatch', 'loader', 'interactive-dispatch')]
subprocess.run([str(pre/'p10fold'), '-m', '2', '-P', str(q/'resident.fold'), *map(str, objects)], check=True, stdout=subprocess.DEVNULL)
subprocess.run([sys.executable, here/'daimos-dlink-strip-dsh-20261207-v76.py', w, link], check=True)
