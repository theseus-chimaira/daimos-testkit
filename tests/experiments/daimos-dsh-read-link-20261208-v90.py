#!/usr/bin/env python3
"""Private V90: shared-stream S6REC READ and stdin record ownership."""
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
w = pathlib.Path(tempfile.mkdtemp(prefix='dsh-read-link-v90.', dir=tmp))
print('Private candidate:', w, flush=True)
shutil.copytree(base / 'build', w / 'build')
for name in ['control.log', 'window.txt']:
    shutil.copy2(base / name, w / name)
d = w / 'build/userland/dsh'
q = w / 'build/userland/dsh-overlay-v32'

# Verify the existing objects before replacing them. The real libc
# and V54 production changes must be integrated before replaying V90.
old_text=w/'text-control-v90.c'
old_text.write_bytes(subprocess.check_output(['git','show','b4e28ef1:userland/libc/text.c'],cwd=repo))
for obj,needle,old,new in (
        ('libc/text',' -S libc/text.c ', old_text, repo/'userland/libc/text.c'),
        ('dsh/dsh',' -S dsh/dsh.c ', here/'dsh-v79-replay-20261207/source/dsh-v59.c', here/'daimos-dsh-main-20261208-v90.c'),
        ('dsh/dsh_exec',' -S dsh/dsh_exec.c ', here/'daimos-dsh-executor-20261208-v89.c', here/'daimos-dsh-executor-20261208-v90.c')):
    cmd=next(shlex.split(line) for line in (base/'control.log').read_text().splitlines() if needle in line)
    i=cmd.index('-S')
    for variant,src in (('control',old),('new',new)):
        out=w/(obj.replace('/','-')+'-control-v90.s') if variant=='control' else d/(obj+'.s')
        cmd[i:]=['-I'+str(here/'dsh-v79-replay-20261207/source'),'-Idsh','-I'+str(here),'-S',str(src),'-o',str(out)]
        subprocess.run(cmd,cwd=repo/'userland',check=True)
        if obj=='dsh/dsh_exec':
            with out.open('a') as f:f.write('\n'+(here/'daimos-dsh-argv-native-20261208-v87.s').read_text())
        subprocess.run([str(pre/'das'),'-F','-C','-O',str(out.with_suffix('.dobj')),str(out)],check=True)
        if variant=='control':assert out.with_suffix('.dobj').read_bytes()==(d/(obj+'.dobj')).read_bytes()
shutil.copytree(base/'archive-v74',w/'archive-v74')
objects = [d/(n+'.dobj') for n in ('libc/crt0', 'libc/syscall', 'libc/gcc_startup',
           'dsh/dsh_var_pdp6', 'dsh/dsh_s6_pdp6_v20', 'libc/u', 'libc/text',
           'dsh/dsh_s6', 'dsh/dsh_env', 'dsh/dsh_heap', 'dsh/dsh_exec', 'dsh/dsh')]
objects += [q/(n+'.dobj') for n in ('dispatch', 'loader', 'interactive-dispatch')]
subprocess.run([str(pre/'p10fold'), '-m', '2', '-P', str(q/'resident.fold'), *map(str, objects)], check=True, stdout=subprocess.DEVNULL)
subprocess.run([sys.executable, here/'daimos-dlink-strip-dsh-20261207-v76.py', w, link], check=True)
