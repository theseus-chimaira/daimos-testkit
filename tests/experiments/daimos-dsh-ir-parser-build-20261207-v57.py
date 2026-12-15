#!/usr/bin/env python3
"""Specialize the frozen grammar's output operations, not its decisions.
The generated parser is private experimental source, never installed.
"""
from pathlib import Path
import sys

repo, out = map(Path, sys.argv[1:])
s = (Path(__file__).resolve().parent / '../fixtures/retired-daimos/userland/dsh/dsh_parse.c').read_text()
s = s.replace('#include "dsh_parse.h"', '#include "daimos-dsh-ir-parser-20261207-v57.h"')
s = s.replace('struct dsh_node *nodes;', 'kword_t *body;\n        unsigned int capacity, words, arg_used;')
s = s.replace('        dsh_record *args;\n','')
a = s.index('void\ndsh_parse_diag_clear(')
b = s.index('static int\ndsh_mark_error(', a)
s = s[:a] + s[b:]
a = s.index('void\ndsh_node_clear(')
b = s.index('static unsigned int\ndsh_expect_id_kw(', a)
s = s[:a] + s[b:]
a = s.index('static int\ndsh_alloc_node(')
b = s.index('static int\ndsh_expect_word(', a)
s = s[:a] + '''/* Reserve exactly one header at the original node allocation point. */
static int
dsh_alloc_node(struct dsh_parser *p, int type, unsigned int *out)
{
        if (p->used >= p->max_nodes || p->words >= p->capacity)
                return dsh_mark_error(p, DSH_E_OVERFLOW, DSH_PE_NONE);
        *out = p->words++;
        p->body[*out] = (kword_t)type;
        ++p->used;
        return DSH_OK;
}

/* Child links are written once. Zero is absent, never a self link. */
static void
ir57_link(struct dsh_parser *p, unsigned int node, unsigned int shift,
    unsigned int child)
{
        if (child == DSH_NONE)
                return;
        p->body[node] |= (kword_t)((child - node) & 01777U) << shift;
}

static int
dsh_link_node(struct dsh_parser *p, int type, unsigned int left,
    unsigned int right, unsigned int *out)
{
        int rc = dsh_alloc_node(p, type, out);
        if (rc == DSH_OK) {
                ir57_link(p, *out, 10U, left);
                ir57_link(p, *out, 20U, right);
        }
        return rc;
}

''' + s[b:]
a = s.index('/* Consume exactly one token.')
b = s.index('static int\ndsh_parse_simple(', a)
s = s[:a] + '''/* The input token arena stays immutable. No temporary AST or argv
 * index is allocated. The caller provides the bounded output extent. */
static int
ir57_record(struct dsh_parser *p, const kword_t *record)
{
        unsigned int n = dsh_record_words(record);
        if (n > p->capacity - p->words)
                return DSH_E_OVERFLOW;
        (void)dsh_record_copy(record, p->body + p->words);
        p->words += n;
        return DSH_OK;
}

static int
dsh_take_arg(struct dsh_parser *p, kword_t *header)
{
        int rc = ir57_record(p, p->tokens[p->pos++]);
        if (rc == DSH_OK) {
                *header += 040UL;
                ++p->arg_used;
        }
        return rc;
}

''' + s[b:]
s = s.replace('struct dsh_node *n;', 'kword_t *n;').replace('struct dsh_node *a;', 'kword_t *a;')
s = s.replace('&p->nodes[node]', '&p->body[node]').replace('&p->nodes[arm]', '&p->body[arm]')
s = s.replace('n->argc', 'IR57_ARGC(*n)').replace('a->argc','IR57_ARGC(*a)')
s = s.replace('n->child[DSH_NODE_FLAGS] & DSH_SUBST_ARG', 'IR57_FLAGS(*n) & DSH_SUBST_ARG')
s = s.replace('n->child[DSH_NODE_FLAGS] |= DSH_SUBST_ARG |\n                            (a << DSH_SUBST_SHIFT);',
              '*n |= (kword_t)(DSH_SUBST_ARG |\n                            (a << DSH_SUBST_SHIFT)) << 10U;')
s = s.replace('        unsigned int node;\n        kword_t *n;\n        int rc;', '        unsigned int node;\n        kword_t *n;\n        const kword_t *redir[2] = { 0, 0 };\n        int rc;',1)
s = s.replace('dsh_take_redir(p, n, path);\n                        n->child[DSH_NODE_FLAGS] |= path == DSH_PATH_IN ?\n                            DSH_REDIR_IN : DSH_REDIR_OUT;\n                        if (rtype == DSH_T_APPEND)\n                                n->child[DSH_NODE_FLAGS] |= DSH_REDIR_APPEND;',
'''redir[path] = p->tokens[p->pos++];
                        *n |= (kword_t)(path == DSH_PATH_IN ?
                            DSH_REDIR_IN : DSH_REDIR_OUT) << 10U;
                        if (rtype == DSH_T_APPEND)
                                *n |= (kword_t)DSH_REDIR_APPEND << 10U;''')
s = s.replace('                        dsh_record dest;','                        unsigned int words;')
s = s.replace('                        dest = p->tokens[p->pos];\n','')
a = s.index('                        /* The consumed operator/words/')
b = s.index('                        continue;', a)
s = s[:a] + '''                        /* The joined substitution has no mask lanes.
                         * Reserve its exact extent before direct packing. */
                        words = 1U + (command.text.len + 5U) / 6U;
                        if (words > p->capacity - p->words)
                                return DSH_E_OVERFLOW;
                        p->words += dsh_record_pack(&command,
                            p->body + p->words);
                        *n += 040UL;
                        ++p->arg_used;
''' + s[b:]
for expr in ('n','a','&p->body[node]'):
    s = s.replace('dsh_take_arg(p, '+expr+');', 'if (dsh_take_arg(p, '+expr+') != DSH_OK)\n                        return DSH_E_OVERFLOW;')
needle = '        *out = node;\n        return DSH_OK;'
s = s.replace(needle, '''        if ((redir[0] && ir57_record(p, redir[0]) != DSH_OK) ||
            (redir[1] && ir57_record(p, redir[1]) != DSH_OK))
                return DSH_E_OVERFLOW;
''' + needle, 1)
import re
s = re.sub(r'p->nodes\[(\w+)\]\.child\[DSH_CHILD_(LEFT|RIGHT|EXTRA)\] = (\w+);',
    lambda m: 'ir57_link(p, %s, %sU, %s);' % (m[1], (5 if m[3] in ('cond','then_part','else_part') else 10) + 10*{'LEFT':0,'RIGHT':1,'EXTRA':2}[m[2]],m[3]), s)
s = s.replace('n->child[DSH_CHILD_LEFT] = body;', 'ir57_link(p, node, 10U, body);')
s = s.replace('a->child[DSH_CHILD_LEFT] = body;', 'ir57_link(p, arm, 10U, body);')
s = s.replace('p->nodes[result].type != DSH_N_LIST', 'IR57_TYPE(p->body[result]) != DSH_N_LIST')
s = s.replace('p->nodes[result].child[DSH_CHILD_RIGHT] != current', 'IR57_CHILD(p->body, result, 20U) != current')
a = s.index('int\ndsh_parse_tokens_diag(')
s = s[:a] + '''int
ir57_parse(const dsh_record *tokens, unsigned int ntokens,
    kword_t *body, unsigned int capacity, unsigned int max_nodes,
    unsigned int *root, unsigned int *used, unsigned int *arg_used,
    unsigned int *words, struct dsh_parse_diag *diag)
{
        struct dsh_parser p;
        int rc;
        if (!tokens || !body || !root || capacity < 1U ||
            capacity > IR57_MAX_WORDS || max_nodes > DSH_PARSE_MAX_NODES)
                return DSH_E_ARG;
        dsh_parse_diag_clear(diag);
        p.tokens = tokens;
        p.ntokens = ntokens;
        p.pos = 0;
        p.body = body;
        p.capacity = capacity;
        p.words = 1U;
        p.max_nodes = max_nodes;
        p.used = p.arg_used = 0U;
        p.diag = diag;
        body[0] = 0;
        if (ntokens == 0U)
                rc = dsh_alloc_node(&p, DSH_N_EMPTY, root);
        else
                rc = dsh_parse_list(&p, 0U, root);
        if (rc != DSH_OK)
                return rc;
        if (p.pos != ntokens)
                return dsh_mark_error(&p, DSH_E_SYNTAX, DSH_PE_NONE);
        body[0] = p.words;
        if (used)
                *used = p.used;
        if (arg_used)
                *arg_used = p.arg_used;
        if (words)
                *words = p.words;
        return DSH_OK;
}
'''
assert 'p->nodes' not in s and 'n->' not in s and 'a->' not in s
with out.open('x') as f:
    f.write(s)
