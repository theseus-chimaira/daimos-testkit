#!/usr/bin/env python3
"""Rebuild V118 EXEC against exact V116 objects.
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
v = '118'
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
control = 'daimos-dsh-executor-command-20261208-v116.c'
candidate = 'daimos-dsh-executor-exec-20261208-v118.c'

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

assert build(here/control,w/'control.s').read_bytes() == (d/('dsh/'+unit+'.dobj')).read_bytes()
obj = build(here/candidate,d/('dsh/'+unit+'.s'))
h = struct.unpack('<5Q',obj.read_bytes()[:40])
print('Executor TEXT/DATA/BSS',h[1]>>18,h[1]&0o777777,h[2]>>18,flush=True)
# Reproduce the V116 compact sink exactly, including its deliberate unused
# entry cuts. EXEC now uses flush; retain its compiler-generated entry.
def build_sink(src, out, keep_flush):
    cmd = next(shlex.split(line) for line in lines if ' -S libc/u.c ' in line)
    cmd[0] = str(gcc)
    cmd[cmd.index('-S'):] = ['-S', str(src), '-o', str(out)]
    sp.run(cmd, cwd=repo/'userland', check=True)
    asm = out.read_text()
    def cut(a, b):
        nonlocal asm
        i = asm.index('\n\t.globl\t'+a+'\n')
        j = asm.index('\n\t.globl\t'+b+'\n', i)
        asm = asm[:i] + asm[j:]
    if not keep_flush:
        cut('u_text_sink_flush', 'u_text_sink_detach')
    cut('u_puts', 'u_crlf')
    i = asm.index('\n\t.globl\tu_put_uint\n')
    j = asm.index('\n\t.bss', i)
    asm = asm[:i] + asm[j:]
    out.write_text(asm)
    obj = out.with_suffix('.dobj')
    sp.run([pre/'das','-C','-F','-O',obj,out],check=True)
    return obj
old_sink=w/'u-control.c'
old_sink.write_bytes(sp.check_output(['git','show','eeaabe7c748bab5f6f168b31b0cecef7e5cb9f44:userland/libc/u.c'],cwd=repo))
assert build_sink(old_sink,w/'sink-control.s',False).read_bytes() == (d/'libc/u.dobj').read_bytes()
build_sink(repo/'userland/libc/u.c',d/'libc/u.s',True)
# Select the existing EXEC veneer from the authoritative syscall.s, not a
# copied syscall implementation. Preserve the existing compact subset.
old_asm = d/'libc/syscall-selected-v1.s'
sp.run([pre/'das','-C','-F','-O',w/'syscall-control.dobj',old_asm],check=True)
assert (w/'syscall-control.dobj').read_bytes() == (d/'libc/syscall.dobj').read_bytes()
with (w/'exec-veneer.s').open('w') as f:
    sp.run(['awk','-v','names=dsys_exec','-f',repo/'userland/libc/syscall-select-v1.awk',repo/'userland/libc/syscall.s'],stdout=f,check=True)
old_asm.write_text(old_asm.read_text()+'\n'+(w/'exec-veneer.s').read_text())
sp.run([pre/'das','-C','-F','-O',d/'libc/syscall.dobj',old_asm],check=True)
print('Exact V116 executor, sink and syscall controls reproduced',flush=True)
objects = [d/(n+'.dobj') for n in ('libc/crt0','libc/syscall','libc/gcc_startup',
    'dsh/dsh_var_pdp6','dsh/dsh_s6_pdp6_v20','libc/u','libc/text','dsh/dsh_s6',
    'dsh/dsh_env','dsh/dsh_heap','dsh/dsh_exec','dsh/dsh')]
objects += [q/(n+'.dobj') for n in ('dispatch','loader','interactive-dispatch')]
sp.run([pre/'p10fold','-m','2','-P',q/'resident.fold',*objects],check=True,stdout=sp.DEVNULL)
r=sp.run([sys.executable,here/'daimos-dlink-prompt-20261208-v115.py',root,link],
    check=True,capture_output=True,text=True)
print(r.stdout,end='')
result=Path(next(line.split(': ',1)[1] for line in r.stdout.splitlines() if line.startswith('Evidence: ')))
