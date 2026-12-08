#!/usr/bin/env python3
"""Rebuild the measured private V97 image without the original scratch tree.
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
w = pathlib.Path(tempfile.mkdtemp(prefix='dsh-v97-replay.', dir=tmp))
print('Replay:', w, flush=True)
d = w / 'build/userland/dsh'
q = w / 'build/userland/dsh-overlay-v32'
# Layer the exact V81, V83, V85, V87, V89, V90, V93, V94, V95, V96 and V97 changes over V79.
original = here.parent/'dsh-v79-replay-20261207/asm'
previous = here.parent/'dsh-v81-replay-20261207/asm'
latest = here.parent/'dsh-v83-replay-20261208/asm'
prev85 = here.parent/'dsh-v85-replay-20261208/asm'
prev87 = here.parent/'dsh-v87-replay-20261208/asm'
prev89 = here.parent/'dsh-v89-replay-20261208/asm'
prev90 = here.parent/'dsh-v90-replay-20261208/asm'
prev93 = here.parent/'dsh-v93-replay-20261208/asm'
prev94 = here.parent/'dsh-v94-replay-20261208/asm'
prev95 = here.parent/'dsh-v95-replay-20261208/asm'
prev96 = here.parent/'dsh-v96-replay-20261208/asm'
for old in sorted(original.glob('*/*.s')):
    rel = old.relative_to(original)
    src = next(p for p in (here/'asm'/rel, prev96/rel, prev95/rel, prev94/rel, prev93/rel, prev90/rel, prev89/rel, prev87/rel, prev85/rel, latest/rel, previous/rel, old) if p.is_file())
    out = q if src.parent.name == 'overlay' else d/src.parent.name
    out.mkdir(parents=True, exist_ok=True)
    subprocess.run([str(pre/'das'), '-C', '-F', '-O', str(out/src.with_suffix('.dobj').name), str(src)], check=True)
(w/'control.log').write_text(shlex.quote(str(gcc))+' -S dsh/dsh_exec.c -o unused.s\n')
(w/'window.txt').write_text('1578\n')
subprocess.run(['make', '-s', '-j4', 'CC=kcc', 'BUILD_ROOT='+str(w/'archive-v74'), 'build'], cwd=repo/'userland/libc', check=True)
link = w/'dlink-v97'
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
        'dsh.dxr': 'af17192170487b5d676e2cfebc673c33fd3ce2923efdde82f64284e8ff999086',
        'DSHOVL02': '2cf0922cacd8b74c199c9730e233996a4711cc435f4bb3c0aa609f4be56a9bcb'},
    'strip-v76': {
        'dsh.dxr': '584fa59a8a16d759f7c5165f2f769b73be10db480cce3988ca7b8d025da865a0',
        'DSHOVL02': '85cdc3dac29f51e4bccb344ee51ba401e23332c561ff912b80247cb42219890d'}}
for variant, files in expected.items():
    for name, digest in files.items():
        got = hashlib.sha256((result/variant/name).read_bytes()).hexdigest()
        assert got == digest, (variant, name, got, digest)
print('PASS: V97 exact normal and STRIP DXR and overlay bundle hashes')
