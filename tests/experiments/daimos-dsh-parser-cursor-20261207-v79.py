#!/usr/bin/env python3
"""Private V79: count remaining tokens; bound internal parser extents.

Every pf_next call already requires a present token. Preserve the full
unsigned public token count and recover the same diagnostic position.
Capacity <= PF62_MAX_WORDS (528), nodes <= 16, and pending headers and
emitted words always fit capacity. A record occupies at most 16 words.
The signed extent comparisons therefore have the same ordering.
"""
from pathlib import Path
import re
import sys
src, out = map(Path, sys.argv[1:])
s=src.read_text()
s=s.replace('unsigned int pos;', 'unsigned int remaining;')
s=s.replace('p->diag->token = p->pos;', 'p->diag->token = p->ntokens - p->remaining;')
s=s.replace('++p->pos;', '--p->remaining;')
s=s.replace('p.pos = 0;', 'p.remaining = ntokens;')
s=s.replace('p.pos != ntokens','p.remaining != 0U')
s=re.sub(r'p->pos\s*>=\s*p->ntokens','p->remaining == 0U',s)
s=re.sub(r'p->pos\s*<\s*p->ntokens','p->remaining != 0U',s)
assert 'p->pos' not in s and 'p.pos' not in s
s=s.replace('unsigned int capacity, words, arg_used, pending;',
            'int capacity, words, pending;\n        unsigned int arg_used;')
s=s.replace('unsigned int max_nodes;','int max_nodes;')
s=s.replace('unsigned int used;', 'int used;')
s=s.replace('unsigned int n = dsh_record_words(record);','int n = (int)dsh_record_words(record);')
s=s.replace('                        unsigned int words;','                        int words;')
with out.open('x') as f:f.write(s)
