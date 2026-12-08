#!/usr/bin/env python3
"""Rebuild V85 parser and native range lookup on the exact V84 pair."""
import os
import pathlib
import shlex
import shutil
import struct
import subprocess
import sys
import tempfile

repo = pathlib.Path(os.environ['DAIMOS_REPO'])
pre = pathlib.Path(os.environ['PDP10_PREFIX']) / 'bin'
base = pathlib.Path(sys.argv[1]).resolve()  # V84 inputs
sources = pathlib.Path(sys.argv[2]).resolve()  # V84 retained overlay sources
link = pathlib.Path(sys.argv[3]).resolve()
tmp = pathlib.Path(os.environ.get('TMPDIR') or str(pathlib.Path.home() / 'tmp'))
w = pathlib.Path(tempfile.mkdtemp(prefix='dsh-range-link-v85.', dir=tmp))
print('Private candidate:', w, flush=True)
for name in ['build', 'archive-v74']:
    shutil.copytree(base / name, w / name)
for name in ['control.log', 'window.txt']:
    shutil.copy2(base / name, w / name)
for name in ['lexer-v63.c', 'dsh_overlay_stage-v63.c', 'dsh_overlay-v63.c',
             'dsh_overlay_v8.h', 'dsh_init.h']:
    shutil.copy2(sources / name, w / name)
d = w / 'build/userland/dsh'
q = w / 'build/userland/dsh-overlay-v32'
here = pathlib.Path(__file__).resolve().parent
shutil.copy2(sources/'parser-v63.c', w/'parser-v63.c')
# Verify old parser object before replacing it.



def compile_source(needle, source, target, window=None, entry=None):
    cmd = next(shlex.split(line) for line in (w/'control.log').read_text().splitlines() if needle in line)
    i = cmd.index('-S')
    cmd[i:] = ['-Idsh', '-I'+str(here), '-S', str(w/source), '-o', str(target)]
    if window is not None:
        cmd[cmd.index('-DDSH_OVERLAY_WINDOW=1875')] = '-DDSH_OVERLAY_WINDOW='+str(window)
    subprocess.run(cmd, cwd=repo/'userland', check=True)
    if entry:
        with target.open('a') as f:f.write('\n\t.entry '+entry+'\n')
    subprocess.run([str(pre/'das'), '-F', '-C', '-O', str(target.with_suffix('.dobj')), str(target)], check=True)

compile_source(' -DDSH_OVERLAY_STAGE=1 -S dsh/dsh_overlay_stage_v8.c ',
               'dsh_overlay_stage-v63.c', w/'parse-control-v85.s', entry='dsh_parse_entry_v8')
assert (w/'parse-control-v85.dobj').read_bytes() == (q/'parse.dobj').read_bytes()
shutil.copy2(here/'daimos-dsh-parser-list-20261208-v85.c', w/'parser-v63.c')
compile_source(' -DDSH_OVERLAY_STAGE=1 -S dsh/dsh_overlay_stage_v8.c ',
               'dsh_overlay_stage-v63.c', q/'parse.s', entry='dsh_parse_entry_v8')
# Include range lookup in the variable object, sharing the existing
# ephemeral scratch and common getter. Verify the actual V80 env control.
p = d/'dsh/dsh_var_pdp6.s'
with p.open('a') as f:f.write('\n'+(here/'daimos-dsh-var-range-20261208-v85.s').read_text())
subprocess.run([str(pre/'das'), '-F', '-C', '-O', str(p.with_suffix('.dobj')), str(p)], check=True)
cmd = next(shlex.split(line) for line in (w/'control.log').read_text().splitlines() if ' -S dsh/dsh_env.c ' in line)
i=cmd.index('-S')
control = w/'env-control-v85.c'
subprocess.run([sys.executable, here/'daimos-dsh-decimal-20261207-v80.py', repo/'userland/dsh/dsh_env.c', control], check=True)
cmd[i:]=['-Idsh','-S',str(control),'-o',str(w/'env-control-v85.s')]
subprocess.run(cmd,cwd=repo/'userland',check=True)
subprocess.run([str(pre/'das'),'-F','-C','-O',str(w/'env-control-v85.dobj'),str(w/'env-control-v85.s')],check=True)
assert (w/'env-control-v85.dobj').read_bytes()==(d/'dsh/dsh_env.dobj').read_bytes()
cmd[i:]=['-Idsh','-S',str(here/'daimos-dsh-expansion-20261208-v85.c'),'-o',str(d/'dsh/dsh_env.s')]
subprocess.run(cmd,cwd=repo/'userland',check=True)
p=d/'dsh/dsh_env.s'
subprocess.run([str(pre/'das'),'-F','-C','-O',str(p.with_suffix('.dobj')),str(p)],check=True)
head = struct.unpack('<5Q', (q/'parse.dobj').read_bytes()[:40])
window = (head[1] >> 18) + 3
assert head[1] & 0o777777 == 0 and head[2] >> 18 == 0
old_window = int((w/'window.txt').read_text())
assert window < old_window
compile_source(' -S dsh/dsh_overlay_v8.c ', 'dsh_overlay-v63.c', w/'dispatch-control-v85.s', window=old_window)
assert (w/'dispatch-control-v85.dobj').read_bytes() == (q/'dispatch.dobj').read_bytes()
compile_source(' -S dsh/dsh_overlay_v8.c ', 'dsh_overlay-v63.c', q/'dispatch.s', window=window)
(w/'window.txt').write_text(str(window)+'\n')
print('Parser window', old_window, '->', window, flush=True)
objects = [d / (n + '.dobj') for n in ('libc/crt0', 'libc/syscall', 'libc/gcc_startup',
           'dsh/dsh_var_pdp6', 'dsh/dsh_s6_pdp6_v20', 'libc/u', 'libc/text',
           'dsh/dsh_s6', 'dsh/dsh_env', 'dsh/dsh_heap', 'dsh/dsh_exec', 'dsh/dsh')]
objects += [q / (n + '.dobj') for n in ('dispatch', 'loader', 'interactive-dispatch')]
subprocess.run([str(pre / 'p10fold'), '-m', '2', '-P', str(q / 'resident.fold'),
                *map(str, objects)], check=True, stdout=subprocess.DEVNULL)
subprocess.run([sys.executable, here/'daimos-dlink-strip-dsh-20261207-v76.py', w, link], check=True)
