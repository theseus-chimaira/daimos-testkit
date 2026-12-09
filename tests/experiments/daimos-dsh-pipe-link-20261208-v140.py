#!/usr/bin/env python3
"""Rebuild V140 bounded pipeline worker against exact V139.
Usage: script V102-source-directory V108-input-directory host-dlink
"""
import hashlib
import os
from pathlib import Path
import shlex
import shutil
import struct
import subprocess as sp
import sys
import tempfile

base, old, link = map(lambda x: Path(x).resolve(), sys.argv[1:4])
v = '140'
repo = Path(os.environ['DAIMOS_REPO']).resolve()
here = Path(__file__).resolve().parent
pre = Path(os.environ['PDP10_PREFIX'])/'bin'
tmp = Path(os.environ.get('TMPDIR') or str(Path.home()/'tmp'))
tmp.mkdir(parents=True, exist_ok=True)
w = Path(tempfile.mkdtemp(prefix='dsh-heap-source-v'+v+'.', dir=tmp))
print('Input:', w, flush=True)
shutil.copytree(old, w/'input')
root = w/'input'
d = root/'build/userland/dsh'
q = root/'build/userland/dsh-overlay-v32'
header = base/'headers/dsh.h'
lines = (root/'control.log').read_text().splitlines()
gcc = pre/'pdp10-dec-none-gcc'
cc1 = Path(sp.check_output([gcc, '-print-prog-name=cc1'],text=True).strip())
assert hashlib.sha256(cc1.read_bytes()).hexdigest() == 'de3b1fa515fba2cb970c81f70f114146caff54d8be6756fab378f320f58d7403'
heap = False
unit = 'dsh_heap' if heap else 'dsh_exec'
control = 'daimos-dsh-executor-here-20261208-v139.c'
candidate = 'daimos-dsh-executor-pipe-20261208-v140.c'

def build(src, out):
    needle = ' -S dsh/'+unit+'.c '
    cmd = next(shlex.split(line) for line in lines if needle in line)
    cmd[0] = str(gcc)
    cmd[cmd.index('-S'):] = ['-include',str(header),'-I'+str(header.parent),
        '-I'+str(base/'source'),'-I'+str(here/'dsh-v79-replay-20261207/source'),
        '-Idsh','-I'+str(here),'-S',str(src),'-o',str(out)]
    sp.run(cmd,cwd=repo/'userland',check=True)
    asm = out.read_text()
    if heap:
        # Preserve V77's existing private unused-entry omission exactly.
        i = asm.index('\n\t.globl\tdsh_heap_try\n')
        j = asm.index('\n\t.globl\tdsh_heap_grow\n',i)
        asm = asm[:i]+asm[j:]
    else:
        asm += '\n'+(here/'daimos-dsh-argv-native-20261208-v87.s').read_text()
    out.write_text(asm)
    obj = out.with_suffix('.dobj')
    sp.run([pre/'das','-C','-F','-O',obj,out],check=True)
    return obj

old_header=header
headers=w/'headers';shutil.copytree(header.parent,headers)
header=headers/'dsh.h';h=header.read_text().replace('dsh_expand_record(const struct dsh_state *st','dsh_expand_record(struct dsh_state *st')
h+='\nint dsh_assign_var(struct dsh_state *, const struct dsh_s6 *, const struct dsh_s6 *, int);\n'
h+='\nint dsh_trap_collect(void);\nint dsh_trap_poll(struct dsh_state *);\nint dsh_trap_finish(struct dsh_state *,int);\n'
h+='\n#define DSH_VAR_LOCAL 0040000000000UL\n#define DSH_VAR_HIDDEN 0100000000000UL\n'
header.write_text(h)
lex_header=headers/'dsh_lex.h'
new_lex=(repo/'userland/dsh/dsh_lex.h').read_text()
old_lex=new_lex.replace('#define DSH_T_HERE           15\n#define DSH_HERE_WORDS        8U /* native PIPE_BUFFER_WORDS */\n','').replace('(t)<=DSH_T_HERE','(t)<=DSH_T_OUT_DUP')
lex_header.write_text(new_lex)
assert build(here/control,w/'control.s').read_bytes() == (d/('dsh/'+unit+'.dobj')).read_bytes()
lex_header.write_text(new_lex)
obj = build(here/candidate,d/('dsh/'+unit+'.s'))
h = struct.unpack('<5Q',obj.read_bytes()[:40])
print('Executor TEXT/DATA/BSS',h[1]>>18,h[1]&0o777777,h[2]>>18,flush=True)
# Rebuild only the parser overlay and window-dependent dispatcher, with
# exact controls and the existing 48-word scratch allocation.
source=w/'source';shutil.copytree(base/'source',source)
shutil.copy2(here/'daimos-dsh-overlay-stage-20261208-v110.c',source/'stage-v137.c')
def overlay(needle,src,out,win=None,entry=None):
    cmd=next(shlex.split(line) for line in lines if needle in line)
    cmd[0]=str(gcc)
    cmd[cmd.index('-S'):]=['-include',str(header),'-I'+str(header.parent),'-I'+str(source),'-I'+str(here/'dsh-v79-replay-20261207/source'),'-Idsh','-I'+str(here),'-S',str(src),'-o',str(out)]
    if win is not None:cmd[cmd.index('-DDSH_OVERLAY_WINDOW=1875')]='-DDSH_OVERLAY_WINDOW='+str(win)
    sp.run(cmd,cwd=repo/'userland',check=True)
    if entry:
        with out.open('a') as f:f.write('\n\t.entry '+entry+'\n')
    obj=out.with_suffix('.dobj');sp.run([pre/'das','-C','-F','-O',obj,out],check=True)
    return obj
# The parser window and parser object are unchanged. Rebuild INIT and
# main for the new versioned worker entry, with exact V139 controls.
needle=' -DDSH_OVERLAY_STAGE=0 -S dsh/dsh_overlay_stage_v8.c '
assert overlay(needle,source/'stage-v137.c',w/'init-control.s',entry='dsh_init_entry_v8').read_bytes()==(q/'init.dobj').read_bytes()
shutil.copy2(here/'daimos-dsh-init-pipe-20261208-v140.c',source/'dsh_init.c')
h=source/'dsh_init.h'
h.write_text(h.read_text()+'\n#define DSH_START_PIPE140 5\nint dsh_pipeline_worker_v140(struct dsh_state *,int,kword_t **);\n')
overlay(needle,source/'stage-v137.c',q/'init.s',entry='dsh_init_entry_v8')
needle=' -S dsh/dsh.c '
assert overlay(needle,here/'daimos-dsh-main-trap-20261208-v133.c',w/'main-control.s').read_bytes()==(d/'dsh/dsh.dobj').read_bytes()
overlay(needle,here/'daimos-dsh-main-pipe-20261208-v140.c',d/'dsh/dsh.s')
objects = [d/(n+'.dobj') for n in ('libc/crt0','libc/syscall','libc/gcc_startup',
    'dsh/dsh_var_pdp6','dsh/dsh_s6_pdp6_v20','libc/u','libc/text','dsh/dsh_s6',
    'dsh/dsh_env','dsh/dsh_heap','dsh/dsh_exec','dsh/dsh','libc/s6_getopt-v1')]
objects += [q/(n+'.dobj') for n in ('dispatch','loader','interactive-dispatch')]
sp.run([pre/'p10fold','-m','2','-P',q/'resident.fold',*objects],check=True,stdout=sp.DEVNULL)
r=sp.run([sys.executable,here/'daimos-dlink-pipe-20261208-v140.py',root,link],
    check=True,capture_output=True,text=True)
print(r.stdout,end='')
result=Path(next(line.split(': ',1)[1] for line in r.stdout.splitlines() if line.startswith('Evidence: ')))
