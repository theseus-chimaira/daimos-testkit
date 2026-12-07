#!/usr/bin/env python3
"""Specialize the qualified V62 grammar for a flat trusted token stream.
Retain V62 wire format and grammar, no production changes.
"""
from pathlib import Path
import sys
repo,source,out=map(Path,sys.argv[1:])
s=(source/'parser-v62.c').read_text()
s=s.replace('#include "daimos-dsh-postfix-20261207-v62.h"',
    '#include "daimos-dsh-flat-arena-20261207-v63.h"')
s=s.replace('const dsh_record *tokens;', 'const kword_t *cursor;\n        kword_t *scratch;')
a=s.index('static int\ndsh_expect_word(')
s=s[:a]+'''/* Compute the next cursor before output can overwrite the record. */
static const kword_t *
pf_next(struct dsh_parser *p)
{
        const kword_t *r=p->cursor;
        p->cursor+=dsh_record_words(r);
        ++p->pos;
        return r;
}

'''+s[a:]
# Replace postincrement accesses first; remaining grammar uses only
# the current token or a one-token forward advance.
a=s.index('static int\ndsh_expect_word(')
t=s[a:].replace('p->tokens[p->pos++]','pf_next(p)').replace('p->tokens[p->pos]','p->cursor')
t=t.replace('p->pos++;','(void)pf_next(p);').replace('++p->pos;','(void)pf_next(p);')
t=t.replace('const kword_t *redir[2] = { 0, 0 };','kword_t *redir=p->scratch;')
t=t.replace('redir[path] = pf_next(p);','(void)dsh_record_copy(pf_next(p),redir+path*PF63_RECORD_WORDS);')
t=t.replace('''if ((redir[0] && pf_record(p, redir[0]) != DSH_OK) ||
            (redir[1] && pf_record(p, redir[1]) != DSH_OK))''','''if (((PF62_FLAGS(h)&DSH_REDIR_IN) && pf_record(p,redir)!=DSH_OK) ||
            ((PF62_FLAGS(h)&DSH_REDIR_OUT) &&
             pf_record(p,redir+PF63_RECORD_WORDS)!=DSH_OK))''')
t=t.replace('pf62_parse(const dsh_record *tokens','pf63_parse(const kword_t *tokens')
t=t.replace('unsigned int *words, struct dsh_parse_diag *diag)', 'unsigned int *words, struct dsh_parse_diag *diag,kword_t *scratch)')
t=t.replace('if (!tokens || !body || !root', 'if (!tokens || !body || !root || !scratch')
t=t.replace('p.tokens = tokens;', 'p.cursor = tokens;\n        p.scratch=scratch;')
s=s[:a]+t
s=s.replace('p->tokens[p->pos]','p->cursor')
s=s.replace('/* The input token arena stays immutable. No temporary AST or argv\n * index is allocated. The caller provides the bounded output extent. */',
    '/* Output may overwrite consumed input, never unread records. */')
assert 'p->tokens' not in s and 'p.tokens' not in s and 'redir[path]' not in s
(out/'parser-v63.c').write_text(s)
s=(repo/'userland/dsh/dsh_lex.c').read_text().replace('#include "dsh_lex.h"',
    '#include "dsh_lex.h"\n#include "daimos-dsh-flat-arena-20261207-v63.h"')
s=s.replace('dsh_record *tokens, ','')
s=s.replace('''        if (tokens != 0) {
                tokens[*ntokens] = payload + *words;
                payload[*words] = (kword_t)type << DSH_RECORD_TYPE_SHIFT;
        }''','''        if (payload)
                payload[*words]=(kword_t)type<<DSH_RECORD_TYPE_SHIFT;''')
s=s.replace('''        if (tokens != 0)
                tokens[*ntokens] = payload + *words;
        *words += dsh_record_pack(t, tokens != 0 ? payload + *words : 0);''','''        *words += dsh_record_pack(t,payload ? payload+*words : 0);''')
s=s.replace(' || (tokens != 0 && payload == 0)','')
s=s.replace('dsh_add_op(tokens, ','dsh_add_op(').replace('&pos, tokens, ','&pos, ')
s=s.replace('dsh_lex_s6_line(', 'pf63_lex(')
assert 'tokens[' not in s and 'tokens != 0' not in s
(out/'lexer-v63.c').write_text(s)
