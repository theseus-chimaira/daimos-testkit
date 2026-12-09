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
# The sink count is bounded by the existing 258-character capacity.
# Use signed native division and indices only for these bounded values.
# Preserve the general unsigned u_write_words_all contract.
p=root/'userland/libc/u.c';s=p.read_text()
s=s.replace('static unsigned int u_text_sink_chars;','static int u_text_sink_chars;',1)
s=s.replace('        unsigned int words;\n        int rc;', '        int words;\n        int rc;',1)
s=s.replace('words = 1U + (u_text_sink_chars + 5U) / 6U;',
    'words = 1 + (u_text_sink_chars + 5) / 6;',1)
s=s.replace('for (words = 1U; words <= U_TEXT_SINK_DATA_WORDS; ++words)',
    'for (words = 1; words <= (int)U_TEXT_SINK_DATA_WORDS; ++words)',1)
s=s.replace('        unsigned int i;\n\n        if (fd < 0 || u_text_sink_fd',
    '        int i;\n\n        if (fd < 0 || u_text_sink_fd',1)
s=s.replace('for (i = 0U; i <= U_TEXT_SINK_DATA_WORDS; ++i)',
    'for (i = 0; i <= (int)U_TEXT_SINK_DATA_WORDS; ++i)',1)
s=s.replace('        unsigned int slot;\n        unsigned int shift;',
    '        int slot, shift;',1)
s=s.replace('u_text_sink_chars >= U_TEXT_SINK_MAX_CHARS',
    'u_text_sink_chars >= (int)U_TEXT_SINK_MAX_CHARS',1)
s=s.replace('shift = 30U - (slot % 6U) * 6U;',
    'shift = 30 - (slot % 6) * 6;',1)
s=s.replace('u_text_sink_record[1U + slot / 6U]',
    'u_text_sink_record[1 + slot / 6]',1)
p.write_text(s)
