#!/usr/bin/env python3
"""Build V115 against exact V114; verify old env and interactive objects."""
import hashlib
import os
from pathlib import Path
import shlex
import shutil
import struct
import subprocess as sp
import sys
import tempfile

base, old, link = (Path(p).resolve() for p in sys.argv[1:4])
repo = Path(os.environ['DAIMOS_REPO']).resolve()
here = Path(__file__).resolve().parent
pre = Path(os.environ['PDP10_PREFIX']) / 'bin'
tmp = Path(os.environ.get('TMPDIR') or str(Path.home()/'tmp'))
w = Path(tempfile.mkdtemp(prefix='dsh-prompt-source-v115.', dir=tmp))
print('Input:', w, flush=True)
shutil.copytree(old, w/'input')
root = w/'input'
d = root/'build/userland/dsh'
q = root/'build/userland/dsh-overlay-v32'
header = base/'headers/dsh.h'
lines = (root/'control.log').read_text().splitlines()
gcc = pre/'pdp10-dec-none-gcc'
cc1 = Path(sp.check_output([gcc, '-print-prog-name=cc1'], text=True).strip())
assert hashlib.sha256(cc1.read_bytes()).hexdigest() == 'de3b1fa515fba2cb970c81f70f114146caff54d8be6756fab378f320f58d7403'
# Preserve both the historical compact layout and the new API declaration.
headers = w/'headers'
shutil.copytree(base/'headers', headers)
h = headers/'dsh.h'
s = h.read_text()
s += '\nint dsh_expand_prompt(const struct dsh_state *, const struct dsh_s6 *, struct dsh_s6 *);\n'
h.write_text(s)


def size(p):
    h = struct.unpack('<5Q', p.read_bytes()[:40])
    return h[1] >> 18, h[1] & 0o777777, h[2] >> 18


def build(needle, src, out, hdr, entry=None, extra=()):
    cmd = next(shlex.split(line) for line in lines if needle in line)
    cmd[0] = str(gcc)
    cmd[cmd.index('-S'):] = ['-include', str(hdr), '-I'+str(hdr.parent),
        '-I'+str(base/'source'), '-I'+str(here/'dsh-v79-replay-20261207/source'),
        '-Idsh', '-I'+str(here), *extra, '-S', str(src), '-o', str(out)]
    sp.run(cmd, cwd=repo/'userland', check=True)
    if entry:
        with out.open('a') as f:
            f.write('\n\t.entry '+entry+'\n')
    obj = out.with_suffix('.dobj')
    sp.run([pre/'das', '-C', '-F', '-O', obj, out], check=True)
    return obj

# Obtain the exact old interactive source from HEAD (V114 predates V115).
control = w/'control-interactive'
control.mkdir()
for name in ('dsh_interactive.c', 'dsh_interactive_overlay_v31.c'):
    (control/name).write_bytes(sp.check_output(['git', 'show', 'eeaabe7c748bab5f6f168b31b0cecef7e5cb9f44:userland/dsh/'+name], cwd=repo))
# The old source has a relative edcore include; provide that same header path.
(w/'edcore').symlink_to(repo/'userland/edcore', target_is_directory=True)
units = [
    (' -S dsh/dsh_env.c ', here/'daimos-dsh-expansion-20261208-v100.c',
     here/'daimos-dsh-expansion-prompt-20261208-v115.c', d/'dsh/dsh_env.s', None),
    (' -S dsh/dsh_interactive_overlay_v31.c ', control/'dsh_interactive_overlay_v31.c',
     repo/'userland/dsh/dsh_interactive_overlay_v31.c', q/'interactive.s', 'dsh_interactive_entry_v31')]
for i, (needle, src, new, out, entry) in enumerate(units):
    p = build(needle, src, w/('control-%d.s'%i), header, entry)
    assert p.read_bytes() == out.with_suffix('.dobj').read_bytes(), (src, size(p))
    obj = build(needle, new, out, h, entry)
    print(out.name, size(p), '->', size(obj), flush=True)
    if entry:
        # The chained window has the exact linked payload size (no BSS).
        n, data, bss = size(obj)
        assert data == bss == 0
        (root/'interactive-window.txt').write_text(str(n)+'\n')
objects = [d/(n+'.dobj') for n in ('libc/crt0','libc/syscall','libc/gcc_startup',
    'dsh/dsh_var_pdp6','dsh/dsh_s6_pdp6_v20','libc/u','libc/text','dsh/dsh_s6',
    'dsh/dsh_env','dsh/dsh_heap','dsh/dsh_exec','dsh/dsh')]
objects += [q/(n+'.dobj') for n in ('dispatch','loader','interactive-dispatch')]
sp.run([pre/'p10fold','-m','2','-P',q/'resident.fold',*objects],check=True,stdout=sp.DEVNULL)
sp.run([sys.executable, here/'daimos-dlink-prompt-20261208-v115.py', root, link], check=True)
