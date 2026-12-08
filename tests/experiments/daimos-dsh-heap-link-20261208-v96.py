#!/usr/bin/env python3
"""Private V96: bounded native heap extents and addresses."""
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
w = pathlib.Path(tempfile.mkdtemp(prefix='dsh-heap-link-v96.', dir=tmp))
print('Private candidate:', w, flush=True)
shutil.copytree(base / 'build', w / 'build')
for name in ['control.log', 'window.txt']:
    shutil.copy2(base / name, w / name)
d = w / 'build/userland/dsh'
q = w / 'build/userland/dsh-overlay-v32'

# Reproduce the exact V95 heap object, including V77 removal of the
# unused minimal-profile try entry. Keep the public routine in source.
import re
cmd=next(shlex.split(line) for line in (base/'control.log').read_text().splitlines() if ' -S dsh/dsh_heap.c ' in line)
i=cmd.index('-S')
for src,out in ((here/'daimos-dsh-heap-control-20261208-v96.c',w/'heap-control-v96.s'),
                (here/'daimos-dsh-heap-20261208-v96.c',d/'dsh/dsh_heap.s')):
    cmd[i:]=['-Idsh','-S',str(src),'-o',str(out)]
    subprocess.run(cmd,cwd=repo/'userland',check=True)
    s=out.read_text()
    start=re.search(r'^\s*\.globl\s+dsh_heap_try\s*$',s,re.M).start()
    end=re.search(r'^\s*\.globl\s+dsh_heap_grow\s*$',s,re.M).start()
    assert start<end and s[start:end].count('dsh_heap_try')==2
    out.write_text(s[:start]+'\n'+s[end:])
    subprocess.run([str(pre/'das'),'-F','-C','-O',str(out.with_suffix('.dobj')),str(out)],check=True)
    if out.parent==w:assert out.with_suffix('.dobj').read_bytes()==(d/'dsh/dsh_heap.dobj').read_bytes()
shutil.copytree(base/'archive-v74',w/'archive-v74')
objects = [d/(n+'.dobj') for n in ('libc/crt0', 'libc/syscall', 'libc/gcc_startup',
           'dsh/dsh_var_pdp6', 'dsh/dsh_s6_pdp6_v20', 'libc/u', 'libc/text',
           'dsh/dsh_s6', 'dsh/dsh_env', 'dsh/dsh_heap', 'dsh/dsh_exec', 'dsh/dsh')]
objects += [q/(n+'.dobj') for n in ('dispatch', 'loader', 'interactive-dispatch')]
subprocess.run([str(pre/'p10fold'), '-m', '2', '-P', str(q/'resident.fold'), *map(str, objects)], check=True, stdout=subprocess.DEVNULL)
subprocess.run([sys.executable, here/'daimos-dlink-strip-dsh-20261207-v76.py', w, link], check=True)
