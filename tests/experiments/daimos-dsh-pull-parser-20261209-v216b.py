#!/usr/bin/env python3
"""Private V214 minimal pull-parser prototype, retaining line admission."""
from pathlib import Path
import shutil
import sys
repo, root = map(Path, sys.argv[1:])
assert not root.exists()
root.mkdir()
(root/'system').symlink_to(repo/'system', target_is_directory=True)
u=root/'userland'
u.mkdir()
for p in (repo/'userland').iterdir():
    if p.name=='dsh':
        shutil.copytree(p,u/p.name)
    elif p.name=='Makefile':
        shutil.copy2(p,u/p.name)
    else:
        (u/p.name).symlink_to(p,target_is_directory=p.is_dir())
d=u/'dsh'
p=d/'dsh_lex.c'
s=p.read_text()
a=s.index('static int\ndsh_add_op(')
b=s.index('static int\ndsh_add_word(',a)
s=s[:a]+s[b:]
s=s.replace('unsigned int max_tokens, unsigned int *ntokens, kword_t *payload, unsigned int *words)','kword_t *payload)',1)
s=s.replace('        if (*ntokens >= max_tokens)\n                return DSH_E_OVERFLOW;\n','',1)
a=s.index('        *words += dsh_record_pack')
b=s.index('        return DSH_OK;',a)
s=s[:a]+'''        return (int)dsh_record_pack(t,payload);
'''+s[b+len('        return DSH_OK;\n'):]
a=s.index('int\ndsh_lex_flat_v198(')
b=s.index('                type = dsh_operator(ch);',a)
s=s[:a]+'''/* Return the exact record extent, zero at physical line end, or error.
 * Only one caller-owned packed token is live. */
int
dsh_lex_next_v216(const struct dsh_line *line,unsigned int *position,
    kword_t *payload)
{
        unsigned int pos=*position;
        int ch,type;
        while ((ch=dsh_line_get(line,pos))==' ') ++pos;
        if(!ch || ch=='#') return 0;
'''+s[b:]
a=s.index('                if (type != 0) {',s.index('dsh_lex_next_v216('))
s=s[:a]+'''        if(type) {
                payload[0]=(kword_t)type<<DSH_RECORD_TYPE_SHIFT;
                *position=pos+1U;
                return 1;
        }
        *position=pos;
        return dsh_add_word(line,position,payload);
}
'''
s=s.replace('                                rc = DSH_E_SYNTAX;\n                                goto bad;','                                return DSH_E_SYNTAX;')
p.write_text(s)
p=d/'dsh_lex.h';s=p.read_text();i=s.index('unsigned int dsh_record_kw')
s=s[:i]+'''int dsh_lex_next_v216(const struct dsh_line *,unsigned int *,kword_t *);
'''+s[i:];p.write_text(s)
p=d/'dsh_postfix_parse_v197.c';s=p.read_text().replace('        const kword_t *cursor;','''        kword_t cursor[PF63_RECORD_WORDS];
        const kword_t *source,*end;
        unsigned int pos;
        int error;''',1)
a=s.index('/* Compute the next cursor');b=s.index('static int\ndsh_accept_word',a)
s=s[:a]+'''/* Input lines were admitted before parsing. Fetch one lookahead
 * token; a synthetic separator appears between nonempty lines. */
static void
pf_pull_v216(struct dsh_parser *p)
{
        int n=dsh_lex_next_v216((const struct dsh_line *)p->source,
            &p->pos,p->cursor);
        if(n>0) return;
        if(!n) {
                p->source+=1U+(unsigned int)(((int)p->source[0]+5)/6);
                if(p->source<p->end) {
                        p->pos=0;
                        p->cursor[0]=(kword_t)DSH_T_SEMI<<DSH_RECORD_TYPE_SHIFT;
                        return;
                }
        }
        p->remaining=0;
        p->error=n?n:DSH_E_SYNTAX;
}

static void
pf_next(struct dsh_parser *p)
{
        if(--p->remaining) pf_pull_v216(p);
}

'''+s[b:]
s=s.replace('        int rc = pf_record(p, pf_next(p));','        int rc = pf_record(p,p->cursor);\n        pf_next(p);')
s=s.replace('const kword_t *record = pf_next(p);','const kword_t *record = p->cursor;')
s=s.replace('''                        if (!DSH_IS_DUP(rtype)) {
                                if (!p->remaining''','''                        if (!DSH_IS_DUP(rtype)) {
                                pf_next(p);
                                if (!p->remaining''')
s=s.replace('                                record = pf_next(p);','                                record = p->cursor;')
s=s.replace('                        (void)dsh_record_copy(record,dest);','                        (void)dsh_record_copy(record,dest);\n                        pf_next(p);',1)
s=s.replace('dsh_parse_postfix_v197(const kword_t *tokens, unsigned int ntokens,','dsh_parse_pull_v216(const kword_t *tokens,unsigned int raw_words,unsigned int ntokens,',1)
s=s.replace('        p.cursor = tokens;','''        p.source=tokens;
        p.end=tokens+raw_words;
        p.pos=0;
        p.error=0;''',1)
s=s.replace('        } else\n                rc = dsh_parse_list(&p, 0U, root);','''        } else {
                pf_pull_v216(&p);
                rc=dsh_parse_list(&p,0U,root);
        }
        if(p.error) return p.error;''',1)
# Emit redirects directly into the body tail. When an argument follows
# one, open a gap ahead of the tail; no separate redirect scratch.
s=s.replace('        kword_t *scratch;\n','',1).replace('        p.scratch=scratch;','        (void)scratch;',1)
a=s.index('static int\npf_record(')
b=s.index('static int\ndsh_take_arg(',a)
s=s[:a]+'''static kword_t *
pf_gap_v216b(struct dsh_parser *p,int n,int tail)
{
        kword_t *dst;
        int i;
        if(n>p->capacity-p->words-p->pending) return 0;
        dst=p->body+p->words-tail;
        for(i=tail;i>0;--i) dst[i-1+n]=dst[i-1];
        p->words+=n;
        return dst;
}

static int
pf_record_tail_v216b(struct dsh_parser *p,const kword_t *record,int tail)
{
        kword_t *dst=pf_gap_v216b(p,(int)dsh_record_words(record),tail);
        if(!dst) return DSH_E_OVERFLOW;
        (void)dsh_record_copy(record,dst);
        return DSH_OK;
}

#define pf_record(p,r) pf_record_tail_v216b(p,r,0)

'''+s[b:]
a=s.index('static int\ndsh_parse_simple(');b=s.index('static int\ndsh_parse_if(',a)
t=s[a:b].replace('        kword_t *redir=p->scratch;','        int tail=0;')
t=t.replace('                        dest = redir+count*PF63_RECORD_WORDS;','''                        int size=(int)dsh_record_words(record);
                        dest=pf_gap_v216b(p,size,0);
                        if(!dest) return DSH_E_OVERFLOW;
                        tail+=size;''')
t=t.replace('''                        if (words > p->capacity - p->words - p->pending)
                                return DSH_E_OVERFLOW;
                        (void)dsh_s6_pack(&command,p->body+p->words,words);
                        p->body[p->words] |= (kword_t)DSH_T_WORD<<DSH_RECORD_TYPE_SHIFT;
                        p->words += words;''','''                        {
                                kword_t *dest=pf_gap_v216b(p,words,tail);
                                if(!dest) return DSH_E_OVERFLOW;
                                (void)dsh_s6_pack(&command,dest,words);
                                dest[0] |= (kword_t)DSH_T_WORD<<DSH_RECORD_TYPE_SHIFT;
                        }''')
t=t.replace('''                if (dsh_take_arg(p, n) != DSH_OK)
                        return DSH_E_OVERFLOW;''','''                if(pf_record_tail_v216b(p,p->cursor,tail)) return DSH_E_OVERFLOW;
                pf_next(p);
                *n+=1UL<<20U;
                ++p->arg_used;''',1)
a2=t.index('        {\n                unsigned int i;\n                for (i=0U; i<(PF62_FLAGS(h)&DSH_REDIR_COUNT);')
b2=t.index('        pf_finish',a2)
t=t[:a2]+t[b2:]
s=s[:a]+t+s[b:]
p.write_text(s)
p=d/'dsh_postfix_v197.h';s=p.read_text().replace('int dsh_parse_postfix_v197(const kword_t *tokens, unsigned int ntokens,','int dsh_parse_pull_v216(const kword_t *tokens,unsigned int raw_words,unsigned int ntokens,');p.write_text(s)
p=d/'dsh.h';s=p.read_text().replace('        unsigned int ntokens;\n        unsigned int depth;','        unsigned int ntokens;\n        unsigned int depth;\n        unsigned int raw_words;',1).replace('#define DSH_SCRIPT_INIT { 0, 0U, 0U, 0U }','#define DSH_SCRIPT_INIT { 0, 0U, 0U, 0U, 0U }');p.write_text(s)
p=d/'dsh_exec.c';s=p.read_text()
a=s.index('static int\ndsh_script_depth(');b=s.index('#include "dsh_pipe_worker_v155.h"',a)
s=s[:a]+'''/* Private minimal pull parser: retain line admission and exact
 * token/node budgets. Single-line commands never stage source text.
 * Multiline commands keep raw counted lines and replay lexing. */
void
dsh_script_init(struct dsh_script *script)
{
        if(script) {
                dsh_heap_free(script->tokens);
                script->tokens=0;
                script->words=script->ntokens=script->depth=script->raw_words=0;
        }
}

static int
dsh_line_scan_v216(struct dsh_script *script,const struct dsh_line *line,
    int check_depth)
{
        kword_t token[PF63_RECORD_WORDS];
        unsigned int pos=0,nt=0,words=0,kw;
        int depth=(int)script->depth,n,bad=0;
        while((n=dsh_lex_next_v216(line,&pos,token))>0) {
                ++nt;
                if(nt+script->ntokens+(script->ntokens!=0U)>DSH_SCRIPT_MAX_TOKENS)
                        return DSH_E_OVERFLOW;
                words+=(unsigned int)n;
                if(check_depth) {
                        kw=dsh_record_kw(token);
                        if(kw>=DSH_K_IF && kw<=DSH_K_BEGIN) ++depth;
                        else if(kw>=DSH_K_FI && kw<=DSH_K_END && --depth<0)
                                bad=1;
                }
        }
        if(n<0) return n;
        if(bad) return DSH_E_SYNTAX;
        if(nt) {
                if(script->ntokens) {++script->ntokens;++script->words;}
                script->ntokens+=nt;
                script->words+=words;
                script->depth=(unsigned int)depth;
        }
        return DSH_OK;
}

static int
dsh_save_line_v216(struct dsh_script *script,const struct dsh_line *line)
{
        unsigned int n=1U+(unsigned int)(((int)line->len+5)/6);
        unsigned int total=script->raw_words+n,i;
        kword_t *p=script->tokens;
        if(!dsh_heap_grow(p,total)) {
                p=dsh_heap_alloc(total);
                if(!p) return DSH_E_OVERFLOW;
                for(i=0;i<script->raw_words;++i) p[i]=script->tokens[i];
                dsh_heap_free(script->tokens);
                script->tokens=p;
        }
        p+=script->raw_words;
        *p++=line->len;
        for(i=1;i<n;++i) *p++=line->words[i-1U];
        script->raw_words=total;
        return DSH_OK;
}

static int
dsh_script_execute_v216(struct dsh_state *st,struct dsh_script *script,
    const struct dsh_line *line,int *status)
{
        struct dsh_script *saved_workspace;
        kword_t *body;
        const kword_t *input;
        unsigned int base,capacity,reserve,root,used,words,raw;
        int rc;
        if(!script->ntokens) {
                dsh_script_init(script);
                *status=0;
                return DSH_OK;
        }
        base=dsh_nodes_active;
        if(base>=DSH_PARSE_MAX_NODES) return DSH_E_OVERFLOW;
        capacity=script->ntokens*2U;
        if(capacity>DSH_PARSE_MAX_NODES-base) capacity=DSH_PARSE_MAX_NODES-base;
        reserve=script->words+capacity;
        if(line) {
                input=(const kword_t *)line;
                raw=1U+(unsigned int)(((int)line->len+5)/6);
                body=script->tokens;
                if(!dsh_heap_grow(body,reserve)) {
                        body=dsh_heap_alloc(reserve);
                        if(!body) return DSH_E_OVERFLOW;
                        dsh_heap_free(script->tokens);
                }
                script->tokens=0;
        } else {
                input=script->tokens;
                raw=script->raw_words;
                body=dsh_heap_alloc(reserve);
                if(!body) return DSH_E_OVERFLOW;
        }
        rc=dsh_parse_pull_v216(input,raw,script->ntokens,body,reserve,
            capacity,&root,&used,0,&words,0,dsh_run_block);
        dsh_script_init(script);
        if(rc==DSH_OK) {
                dsh_nodes_active=base+used;
                saved_workspace=dsh_script_workspace;
                dsh_script_workspace=script;
                *status=dsh_exec_node(st,body+root);
                dsh_script_workspace=saved_workspace;
                dsh_nodes_active=base;
                dsh_script_init(script);
                script->tokens=body;
        } else dsh_heap_free(body);
        return rc;
}

int
dsh_script_feed(struct dsh_state *st,struct dsh_script *script,
    const struct dsh_line *line,int *status,unsigned int *need_more)
{
        unsigned int old;
        int rc;
        if(!st || !script || !line || !status || !need_more) return DSH_E_ARG;
        *need_more=0;
        *status=(int)st->status;
        old=script->ntokens;
        rc=dsh_line_scan_v216(script,line,1);
        if(rc) return rc;
        if(old==script->ntokens) {
                *need_more=script->depth!=0U;
                return DSH_OK;
        }
        if(!old && !script->depth)
                return dsh_script_execute_v216(st,script,line,status);
        rc=dsh_save_line_v216(script,line);
        if(rc) return rc;
        if(script->depth) {
                *need_more=1U;
                return DSH_OK;
        }
        return dsh_script_execute_v216(st,script,0,status);
}

int
dsh_script_finish(struct dsh_state *st,struct dsh_script *script,int *status)
{
        if(!st || !script || !status) return DSH_E_ARG;
        if(script->depth) return DSH_E_SYNTAX;
        return dsh_script_execute_v216(st,script,0,status);
}

int
dsh_execute_line(struct dsh_state *st,const struct dsh_line *line,
    struct dsh_script *script)
{
        int rc,status;
        dsh_script_init(script);
        rc=dsh_line_scan_v216(script,line,0);
        if(!rc) rc=dsh_script_execute_v216(st,script,line,&status);
        dsh_script_init(script);
        if(!rc) return status;
        (void)u_puts(2,"DSH: SYNTAX");
        (void)u_crlf(2);
        return DSH_ERROR;
}

'''+s[b:]
p.write_text(s)
