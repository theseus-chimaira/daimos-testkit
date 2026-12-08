#!/usr/bin/env python3
"""Private V102: combine the qualified function/evaluator candidate
with a parser specialized to the existing null-diagnostic overlay ABI.
Args: V100b input directory (containing gcc322, headers, source), dlink.
"""
import hashlib
import os
import pathlib
import shlex
import shutil
import struct
import subprocess as sp
import sys
import tempfile

repo = pathlib.Path(os.environ['DAIMOS_REPO']).resolve()
pre = pathlib.Path(os.environ['PDP10_PREFIX']) / 'bin'
here = pathlib.Path(__file__).resolve().parent
base = pathlib.Path(sys.argv[1]).resolve()
link = pathlib.Path(sys.argv[2]).resolve()
tmp = os.environ.get('TMPDIR') or str(pathlib.Path.home() / 'tmp')
w = pathlib.Path(tempfile.mkdtemp(prefix='dsh-size-link-v102.', dir=tmp))
print('Private candidate:', w, flush=True)
shutil.copytree(base / 'gcc322', w / 'input')
shutil.copytree(base / 'source', w / 'source')
shutil.copytree(base / 'headers', w / 'headers')
root = w / 'input'
d = root / 'build/userland/dsh'
q = root / 'build/userland/dsh-overlay-v32'
source = w / 'source'
header = w / 'headers/dsh.h'
lines = (root / 'control.log').read_text().splitlines()
gcc = pre / 'pdp10-dec-none-gcc'
cc1 = sp.check_output([gcc, '-print-prog-name=cc1'], text=True).strip()
assert hashlib.sha256(pathlib.Path(cc1).read_bytes()).hexdigest() == 'de3b1fa515fba2cb970c81f70f114146caff54d8be6756fab378f320f58d7403'


def compile_unit(needle, src, out, window=None, entry=None, native=None):
    cmd = next(shlex.split(line) for line in lines if needle in line)
    cmd[0] = str(gcc)
    i = cmd.index('-S')
    cmd[i:] = ['-include', str(header), '-I'+str(header.parent),
               '-I'+str(source), '-I'+str(here/'dsh-v79-replay-20261207/source'),
               '-Idsh', '-I'+str(here), '-S', str(src), '-o', str(out)]
    if window is not None:
        cmd[cmd.index('-DDSH_OVERLAY_WINDOW=1875')] = '-DDSH_OVERLAY_WINDOW='+str(window)
    sp.run(cmd, cwd=repo/'userland', check=True)
    if entry:
        with out.open('a') as f:
            f.write('\n\t.entry '+entry+'\n')
    if native:
        with out.open('a') as f:
            f.write('\n'+native.read_text())
    obj = out.with_suffix('.dobj')
    sp.run([pre/'das', '-C', '-F', '-O', obj, out], check=True)
    h = struct.unpack('<5Q', obj.read_bytes()[:40])
    return h[1] >> 18, h[1] & 0o777777, h[2] >> 18

native = here/'daimos-dsh-argv-native-20261208-v87.s'
compile_unit(' -S dsh/dsh_exec.c ', here/'daimos-dsh-executor-20261208-v100.c',
             w/'exec-control.s', native=native)
assert (w/'exec-control.dobj').read_bytes() == (d/'dsh/dsh_exec.dobj').read_bytes()
compile_unit(' -DDSH_OVERLAY_STAGE=1 -S dsh/dsh_overlay_stage_v8.c ',
             source/'dsh_overlay_stage-v63.c', w/'parse-control.s', entry='dsh_parse_entry_v8')
assert (w/'parse-control.dobj').read_bytes() == (q/'parse.dobj').read_bytes()
compile_unit(' -S dsh/dsh_overlay_v8.c ', source/'dsh_overlay-v63.c',
             w/'dispatch-control.s', window=1578)
assert (w/'dispatch-control.dobj').read_bytes() == (q/'dispatch.dobj').read_bytes()
print('Exact V100b controls reproduced', flush=True)
assert compile_unit(' -S dsh/dsh_exec.c ', here/'daimos-dsh-executor-20261208-v101b.c',
                    d/'dsh/dsh_exec.s', native=native) == (4821, 7, 7)
shutil.copy2(here/'daimos-dsh-parser-compact-20261208-v102.c', source/'parser-v63.c')
shutil.copy2(here/'daimos-dsh-overlay-stage-20261208-v102.c', source/'dsh_overlay_stage-v63.c')
text, data, bss = compile_unit(' -DDSH_OVERLAY_STAGE=1 -S dsh/dsh_overlay_stage_v8.c ',
        source/'dsh_overlay_stage-v63.c', q/'parse.s', entry='dsh_parse_entry_v8')
assert (text, data, bss) == (1477, 0, 0)
window = text + 3
compile_unit(' -S dsh/dsh_overlay_v8.c ', source/'dsh_overlay-v63.c', q/'dispatch.s', window=window)
(root/'window.txt').write_text(str(window)+'\n')
print('Parser window 1578 ->', window, flush=True)
objects = [d/(n+'.dobj') for n in ('libc/crt0', 'libc/syscall', 'libc/gcc_startup',
           'dsh/dsh_var_pdp6', 'dsh/dsh_s6_pdp6_v20', 'libc/u', 'libc/text',
           'dsh/dsh_s6', 'dsh/dsh_env', 'dsh/dsh_heap', 'dsh/dsh_exec', 'dsh/dsh')]
objects += [q/(n+'.dobj') for n in ('dispatch', 'loader', 'interactive-dispatch')]
sp.run([pre/'p10fold', '-m', '2', '-P', q/'resident.fold', *objects],
       check=True, stdout=sp.DEVNULL)
result = sp.run([sys.executable, here/'daimos-dlink-strip-dsh-20261207-v76.py',
                 root, link], check=True, capture_output=True, text=True)
print(result.stdout, end='')
image_dir = pathlib.Path(next(line.split(': ', 1)[1] for line in result.stdout.splitlines()
                              if line.startswith('Evidence: ')))
expected = {
    'control-v76': ('d498bf86a054f0d4695e3d2dd0adf075e120fd326384e2a368519804815e8899',
                    'b70ce3ac7db3e804b44d1cea31fd75ff210fce345f51982fd90aeb372eca3c8b'),
    'strip-v76': ('3efea0767ddad73006f921633075097dbb12a45b342fd7c76bd145c5bf83d7af',
                  '50c4336667afd084e97e8ccd69f6f097e8bb1b8c59f26402be168f4a2b1d432f')}
for variant, hashes in expected.items():
    for name, digest in zip(('dsh.dxr', 'DSHOVL02'), hashes):
        path = image_dir/variant/name
        assert hashlib.sha256(path.read_bytes()).hexdigest() == digest, path
print('PASS: V102 all four source-rebuild hashes', flush=True)
