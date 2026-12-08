#!/usr/bin/env python3
"""Rebuild the measured private V81 image without the original scratch tree.
The target assembler inputs are frozen test fixtures, not production code.
Use a compatible DAS/DARC and the original GCC libgcc ABI (v260 r4).
"""
import hashlib
import os
import pathlib
import shlex
import subprocess
import sys
import tempfile

here = pathlib.Path(__file__).resolve().parent
repo = pathlib.Path(os.environ['DAIMOS_REPO']).resolve()
gcc = pathlib.Path(os.environ['DSH_GCC']).resolve()
pre = pathlib.Path(os.environ['PDP10_PREFIX']) / 'bin'
tmp = pathlib.Path(os.environ.get('TMPDIR') or str(pathlib.Path.home() / 'tmp'))
tmp.mkdir(parents=True, exist_ok=True)
w = pathlib.Path(tempfile.mkdtemp(prefix='dsh-v81-replay.', dir=tmp))
print('Replay:', w, flush=True)
d = w / 'build/userland/dsh'
q = w / 'build/userland/dsh-overlay-v32'
# Keep the sixteen unchanged inputs from the qualified V79 checkpoint.
original = here.parent/'dsh-v79-replay-20261207/asm'
for old in sorted(original.glob('*/*.s')):
    replacement = here/'asm'/old.relative_to(original)
    src = replacement if replacement.is_file() else old
    out = q if src.parent.name == 'overlay' else d/src.parent.name
    out.mkdir(parents=True, exist_ok=True)
    subprocess.run([str(pre/'das'), '-C', '-F', '-O', str(out/src.with_suffix('.dobj').name), str(src)], check=True)
(w/'control.log').write_text(shlex.quote(str(gcc))+' -S dsh/dsh_exec.c -o unused.s\n')
(w/'window.txt').write_text('1809\n')
subprocess.run(['make', '-s', '-j4', 'CC=kcc', 'BUILD_ROOT='+str(w/'archive-v74'), 'build'], cwd=repo/'userland/libc', check=True)
link = w/'dlink-v81'
subprocess.run([os.environ.get('HOST_CC', 'cc'), '-std=c99', '-O2', '-Wall', '-Wextra', '-Werror',
                str(repo/'tools/host/dlink.c'), str(repo/'tools/host/dobj.c'), '-o', str(link)], check=True)
objects = [d/(n+'.dobj') for n in ('libc/crt0', 'libc/syscall', 'libc/gcc_startup',
           'dsh/dsh_var_pdp6', 'dsh/dsh_s6_pdp6_v20', 'libc/u', 'libc/text',
           'dsh/dsh_s6', 'dsh/dsh_env', 'dsh/dsh_heap', 'dsh/dsh_exec', 'dsh/dsh')]
objects += [q/(n+'.dobj') for n in ('dispatch', 'loader', 'interactive-dispatch')]
subprocess.run([str(pre/'p10fold'), '-m', '2', '-P', str(q/'resident.fold'), *map(str, objects)], check=True, stdout=subprocess.DEVNULL)
r = subprocess.run([sys.executable, here.parent/'daimos-dlink-strip-dsh-20261207-v76.py', w, link], check=True, capture_output=True, text=True)
print(r.stdout, end='')
result = pathlib.Path(next(line.split(': ', 1)[1] for line in r.stdout.splitlines() if line.startswith('Evidence: ')))
expected = {'dsh.dxr': 'e877ce6392256e5bce99cdb0003c435d74656985892c25feefc725bb9fd2ef85',
            'DSHOVL02': 'f07ccd5e3e2d5c62ef08a36d0171fd8ec2c9470fdf35a17d41493697fb70edc1'}
for name, digest in expected.items():
    for variant in ('control-v76', 'strip-v76'):
        got = hashlib.sha256((result/variant/name).read_bytes()).hexdigest()
        assert got == digest, (variant, name, got, digest)
print('PASS: V81 exact DXR and overlay bundle hashes, with and without strip')
