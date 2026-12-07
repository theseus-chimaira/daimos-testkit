#!/usr/bin/env python3
"""Bounded V74 size experiment: remove individually audited unused entries.

This is not a general assembly splitter or a production source change.
The V76 experiment rebuilds and validates the complete overlay pair.
"""
import os
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile

base = pathlib.Path(sys.argv[1]).resolve()
link = pathlib.Path(sys.argv[2]).resolve()
pre = pathlib.Path(os.environ['PDP10_PREFIX']) / 'bin'
tmp = pathlib.Path(os.environ.get('TMPDIR') or str(pathlib.Path.home() / 'tmp'))
w = pathlib.Path(tempfile.mkdtemp(prefix='dsh-unused-routines-v77.', dir=tmp))
print('Private candidate:', w, flush=True)
for name in ['build', 'archive-v74']:
    shutil.copytree(base / name, w / name)
for name in ['control.log', 'window.txt']:
    shutil.copy2(base / name, w / name)
d = w / 'build/userland/dsh'
q = w / 'build/userland/dsh-overlay-v32'


def assemble(src, obj):
    subprocess.run([str(pre / 'das'), '-F', '-C', '-O', str(obj), str(src)], check=True)


for name, entry, following in [('dsh/dsh_heap', 'dsh_heap_try', 'dsh_heap_grow'),
                               ('dsh/dsh_s6', 'dsh_tok_kw', 'dsh_record_kw'),
                               ('libc/u', 'u_text_sink_flush', 'u_text_sink_detach')]:
    src = d / (name + '.s')
    s = src.read_text()
    start = re.search(r'^\s*\.globl\s+' + entry + r'\s*$', s, re.M).start()
    end = re.search(r'^\s*\.globl\s+' + following + r'\s*$', s, re.M).start()
    assert start < end
    assert s[start:end].count(entry) == 2
    src.write_text(s[:start] + '\n' + s[end:])
    assemble(src, src.with_suffix('.dobj'))
src = d / 'libc/syscall-selected-v1.s'
s = src.read_text()
# getcwd has no reference; the remaining entries are direct resident
# calls covered by DLINK's UUO relaxation, with no overlay import.
for suffix in ['getcwd', 'exit', 'open', 'chdir', 'dirread', 'read_words',
               'write_words', 'writechar', 'dup', 'run', 'wait', 'getpid']:
    n = 'dsys_' + suffix
    s, count = re.subn(r'^\s*\.globl\s+' + n + r'\s*\n', '\n', s, flags=re.M)
    assert count == 1, n
    s, count = re.subn(r'^' + n + r':[^\n]*\n[^\n]*popj 17,\s*\n', '\n', s, flags=re.M)
    assert count == 1, n
src.write_text(s)
assemble(src, d / 'libc/syscall.dobj')
objects = [d / (n + '.dobj') for n in ('libc/crt0', 'libc/syscall', 'libc/gcc_startup',
           'dsh/dsh_var_pdp6', 'dsh/dsh_s6_pdp6_v20', 'libc/u', 'libc/text',
           'dsh/dsh_s6', 'dsh/dsh_env', 'dsh/dsh_heap', 'dsh/dsh_exec', 'dsh/dsh')]
objects += [q / (n + '.dobj') for n in ('dispatch', 'loader', 'interactive-dispatch')]
subprocess.run([str(pre / 'p10fold'), '-m', '2', '-P', str(q / 'resident.fold'),
                *map(str, objects)], check=True, stdout=subprocess.DEVNULL)
subprocess.run([sys.executable, str(pathlib.Path(__file__).with_name('daimos-dlink-strip-dsh-20261207-v76.py')),
                str(w), str(link)], check=True)
