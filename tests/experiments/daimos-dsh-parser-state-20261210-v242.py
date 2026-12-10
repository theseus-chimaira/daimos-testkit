#!/usr/bin/env python3
"""Consolidate pull-parser cursor state without changing the grammar."""
from pathlib import Path
import shutil, sys, re
src, dst = map(Path, sys.argv[1:3])
variant = sys.argv[3]
assert variant in ('dead', 'status', 'all')
shutil.copytree(src, dst, symlinks=True)
p = dst / 'userland/dsh/dsh_postfix_parse_v197.c'
s = p.read_text()
s = s.replace('        unsigned int arg_used;\n', '')
s = re.sub(r'^\s*\+\+p->arg_used;\n', '\n', s, flags=re.M)
s = s.replace('p.used=p.arg_used=0;', 'p.used=0;')
if variant in ('status', 'all'):
    s = s.replace('        int error;\n        unsigned int remaining;', '''        /* Positive: live lookahead; zero: EOF; negative: reader/lexer error. */
        int status;''')
    s = s.replace('        p->remaining=0;\n        p->error=n;', '        p->status=n;')
    s = re.sub(r'p->remaining\s*!=\s*0U', 'p->status>0', s)
    s = re.sub(r'p->remaining\s*==\s*0U', 'p->status<=0', s)
    s = s.replace('!p->remaining', 'p->status<=0').replace('p->remaining ?', 'p->status>0 ?')
    s = s.replace('p.bad_depth=p.error=0;', 'p.bad_depth=0;').replace('p.remaining=1;', 'p.status=1;')
    s = s.replace('if(!p.remaining) {*used=0;return p.error;}', 'if(p.status<=0) {*used=0;return p.status;}')
    s = s.replace('if(!rc && p.remaining)', 'if(!rc && p.status>0)').replace('while(p.remaining)', 'while(p.status>0)').replace('if(p.error) return p.error;', 'if(p.status<0) return p.status;')
    assert 'p->remaining' not in s and 'p.remaining' not in s and 'p.error' not in s
if variant == 'all':
    s = s.replace('unsigned int pos,line_started;', 'unsigned int pos;')
    s = s.replace('                n=dsh_lex_next_v216(', '''                /* A successful token always advances the line cursor. */
                separator=!p->pos && script->ntokens!=0U;
                n=dsh_lex_next_v216(''')
    s = s.replace('p->pos=p->line_started=0;', 'p->pos=0;')
    s = s.replace('        separator=!p->line_started && script->ntokens!=0U;\n', '').replace('        p->line_started=1;\n', '').replace('p.pos=p.line_started=0;', 'p.pos=0;')
    assert 'line_started' not in s
p.write_text(s)
