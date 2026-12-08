#!/usr/bin/env python3
"""Private V82: native output archive members, exact V81 non-output inputs."""
import os
import pathlib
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
w = pathlib.Path(tempfile.mkdtemp(prefix='dsh-output-link-v82.', dir=tmp))
print('Private candidate:', w, flush=True)
shutil.copytree(base / 'build', w / 'build')
for name in ['control.log', 'window.txt']:
    shutil.copy2(base / name, w / name)
d = w / 'build/userland/dsh'
q = w / 'build/userland/dsh-overlay-v32'

# Keep the already audited private V81 non-output code. Move four exact
# exported bodies out to independently selected real libc archive members.
p = d/'libc/u.s'
s = p.read_text()
a = s.index('\n\t.globl\tu_puts\n')
b = s.index('\n\t.globl\tu_crlf\n', a)
s = s[:a]+s[b:]
a = s.index('; Preserve u_put_uint')
b = s.index('\n\t.bss', a)
assert [l.strip().split()[-1] for l in s[a:b].splitlines() if '.globl' in l] == ['u_put_uint','u_put_octal']
p.write_text(s[:a]+s[b:])
# DSH's public fixed-object wrapper has different invalid-input behavior;
# preserve even the legacy malformed 65/66-character cases.
s6 = d/'dsh/dsh_s6.s'
s = s6.read_text()
a = s.index('\n\t.globl\tdsh_s6_put\n')
assert s[a:].rstrip().endswith('popj 17,')
s6.write_text(s[:a]+'\n'+(here/'daimos-dsh-s6-put-20261207-v82.s').read_text())
for src in (p, s6):
    subprocess.run([str(pre/'das'), '-F', '-C', '-O', str(src.with_suffix('.dobj')), str(src)], check=True)
subprocess.run(['make', '-s', '-j4', 'CC=kcc', 'BUILD_ROOT='+str(w/'archive-v74'), 'build'], cwd=repo/'userland/libc', check=True)
objects = [d/(n+'.dobj') for n in ('libc/crt0', 'libc/syscall', 'libc/gcc_startup',
           'dsh/dsh_var_pdp6', 'dsh/dsh_s6_pdp6_v20', 'libc/u', 'libc/text',
           'dsh/dsh_s6', 'dsh/dsh_env', 'dsh/dsh_heap', 'dsh/dsh_exec', 'dsh/dsh')]
objects += [q/(n+'.dobj') for n in ('dispatch', 'loader', 'interactive-dispatch')]
subprocess.run([str(pre/'p10fold'), '-m', '2', '-P', str(q/'resident.fold'), *map(str, objects)], check=True, stdout=subprocess.DEVNULL)
subprocess.run([sys.executable, here/'daimos-dlink-strip-dsh-20261207-v76.py', w, link], check=True)
