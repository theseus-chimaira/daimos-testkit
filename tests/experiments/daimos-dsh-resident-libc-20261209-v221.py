#!/usr/bin/env python3
"""Private V220 follow-up: remove absent history paths and simplify
bounded packed text sink arithmetic, without changing public IO."""
from pathlib import Path
import subprocess
import sys
repo,root=map(Path,sys.argv[1:])
subprocess.run([sys.executable,str(Path(__file__).with_name(
    'daimos-dsh-compact-profile-20261209-v220.py')),str(repo),str(root)],
    check=True)
d=root/'userland/dsh'
p=d/'dsh_heap.c';s=p.read_text()
a=s.index('        /* Never ask the kernel');b=s.index('        if (dsys_brk(at + need)',a)
s=s[:a]+s[b:]
s=s.replace('static kword_t *\ndsh_heap_get(unsigned int words, int optional)',
    'kword_t *\ndsh_heap_alloc(unsigned int words)',1)
a=s.index('kword_t *\ndsh_heap_alloc(unsigned int words)',s.index('        block->words = need;\n        return'))
b=s.index('/* Grow a live allocation',a)
s=s[:a]+s[b:]
a=s.index('                if (!reclaimed && extra');b=s.index('                if (dsys_brk(at + extra)',a)
s=s[:a]+s[b:]
s=s.replace('        int reclaimed = 0;\n','').replace('retry:\n','')
p.write_text(s)
p=d/'dsh_interactive.c';s=p.read_text()
a=s.index('/* Invoked by the mandatory heap path');b=s.index('#if DSH_ENABLE_HISTORY\nstatic void\ndsh_history_remember',a)
s=s[:a]+s[b:];p.write_text(s)
# Use previously qualified native shared output leaves, not a new
# DSH-specific implementation. u_putc remains the common sink.
p=root/'userland/Makefile';s=p.read_text()
needle='DSH_S_SRCS += dsh/dsh_s6_pdp6_v20.s'
assert needle in s
s=s.replace(needle,'DSH_S_SRCS += libc/puts-v1.s libc/put-uint-v1.s libc/put-octal-v1.s libc/uint-s6-v1.s\n'+needle,1)
needle='$(USERLAND_BUILD)/dsh/libc/u.dobj $(USERLAND_BUILD)/dsh/libc/text.dobj: DSH_LIBC_FLAGS = -DU_LIBC_PACKED_ONLY'
assert needle in s
s=s.replace(needle,needle+'\n$(USERLAND_BUILD)/dsh/libc/u.dobj: DSH_NATIVE_FLAGS = -DU_LIBC_NATIVE_OUTPUT',1)
p.write_text(s)
