#!/usr/bin/env python3
"""Rebuild V154 scoped pipeline stages against exact V149.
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
v = '154'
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
control = 'daimos-dsh-executor-controlpipe-20261208-v149.c'
candidate = 'daimos-dsh-executor-scope-20261208-v154.c'

def build(src, out):
    needle = ' -S dsh/'+unit+'.c '
    cmd = next(shlex.split(line) for line in lines if needle in line)
    cmd[0] = str(gcc)
    # Redirect historical absolute include paths into this private source snapshot.
    original=str(Path.home()/'git/DAIMOS')
    cmd=[('-I'+str(repo)+arg[len('-I'+original):]) if arg.startswith('-I'+original+'/') else arg for arg in cmd]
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
# V154 adds a native sleep veneer for the explicit transition-retry path.
# Retain the exact old selected object plus the generated new leaf.
veneer=d/'libc/syscall-selected-v1.s'
with veneer.open('a') as f:
    sp.run(['awk','-v','names=dsys_sleep','-f',str(repo/'userland/libc/syscall-select-v1.awk'),str(repo/'userland/libc/syscall.s')],check=True,stdout=f)
sp.run([pre/'das','-C','-F','-O',d/'libc/syscall.dobj',veneer],check=True)
objects = [d/(n+'.dobj') for n in ('libc/crt0','libc/syscall','libc/gcc_startup',
    'dsh/dsh_var_pdp6','dsh/dsh_s6_pdp6_v20','libc/u','libc/text','dsh/dsh_s6',
    'dsh/dsh_env','dsh/dsh_heap','dsh/dsh_exec','dsh/dsh','libc/s6_getopt-v1')]
objects += [q/(n+'.dobj') for n in ('dispatch','loader','interactive-dispatch')]
sp.run([pre/'p10fold','-m','2','-P',q/'resident.fold',*objects],check=True,stdout=sp.DEVNULL)
r=sp.run([sys.executable,here/'daimos-dlink-scope-20261208-v154.py',root,link],
    check=True,capture_output=True,text=True)
print(r.stdout,end='')
result=Path(next(line.split(': ',1)[1] for line in r.stdout.splitlines() if line.startswith('Evidence: ')))
