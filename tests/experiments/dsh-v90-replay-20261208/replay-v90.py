#!/usr/bin/env python3
"""Rebuild the measured private V90 image without the original scratch tree.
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
w = pathlib.Path(tempfile.mkdtemp(prefix='dsh-v90-replay.', dir=tmp))
print('Replay:', w, flush=True)
d = w / 'build/userland/dsh'
q = w / 'build/userland/dsh-overlay-v32'
# Layer the exact V81, V83, V85, V87, V89 and V90 changes over V79.
original = here.parent/'dsh-v79-replay-20261207/asm'
previous = here.parent/'dsh-v81-replay-20261207/asm'
latest = here.parent/'dsh-v83-replay-20261208/asm'
prev85 = here.parent/'dsh-v85-replay-20261208/asm'
prev87 = here.parent/'dsh-v87-replay-20261208/asm'
prev89 = here.parent/'dsh-v89-replay-20261208/asm'
for old in sorted(original.glob('*/*.s')):
    rel = old.relative_to(original)
    src = next(p for p in (here/'asm'/rel, prev89/rel, prev87/rel, prev85/rel, latest/rel, previous/rel, old) if p.is_file())
    out = q if src.parent.name == 'overlay' else d/src.parent.name
    out.mkdir(parents=True, exist_ok=True)
    subprocess.run([str(pre/'das'), '-C', '-F', '-O', str(out/src.with_suffix('.dobj').name), str(src)], check=True)
(w/'control.log').write_text(shlex.quote(str(gcc))+' -S dsh/dsh_exec.c -o unused.s\n')
(w/'window.txt').write_text('1618\n')
subprocess.run(['make', '-s', '-j4', 'CC=kcc', 'BUILD_ROOT='+str(w/'archive-v74'), 'build'], cwd=repo/'userland/libc', check=True)
link = w/'dlink-v90'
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
expected = {
    'control-v76': {
        'dsh.dxr': 'a42c8089300dff1ec1d5ad86d6dfadbfec2190267020634b937f964552ca3501',
        'DSHOVL02': '0a057313cbe974f87f6a8136ac6273f984afa9e2fa79215340bc9d555a088853'},
    'strip-v76': {
        'dsh.dxr': '5157e4a5701d13d59d0d3453c3178726586f3c727c28af94f8a736d9e1763d58',
        'DSHOVL02': '7a62d6fe2ab0c14053a4127c161b91220efbe8fb9c33bcdbe1b12f8037f35c5d'}}
for variant, files in expected.items():
    for name, digest in files.items():
        got = hashlib.sha256((result/variant/name).read_bytes()).hexdigest()
        assert got == digest, (variant, name, got, digest)
print('PASS: V90 exact normal and STRIP DXR and overlay bundle hashes')
