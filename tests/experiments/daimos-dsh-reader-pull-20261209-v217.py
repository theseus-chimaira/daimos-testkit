#!/usr/bin/env python3
"""Private V214 reader-driven pull experiment, derived from V216-B."""
from pathlib import Path
import subprocess
import sys

repo, root = map(Path, sys.argv[1:])
subprocess.run([sys.executable, str(Path(__file__).with_name(
    'daimos-dsh-pull-parser-20261209-v216b.py')), str(repo), str(root)],
    check=True)
d=root/'userland/dsh'
p=d/'dsh.h'
s=p.read_text().replace('        unsigned int raw_words;\n','').replace(
    '#define DSH_SCRIPT_INIT { 0, 0U, 0U, 0U, 0U }',
    '#define DSH_SCRIPT_INIT { 0, 0U, 0U, 0U }')
i=s.index('int dsh_script_feed(')
s=s[:i]+'''/* Private reader state. Mode 0 stdin/file, 1 tty, 2 single line. */
struct dsh_pull_v217 {
        struct dsh_state *st;
        struct dsh_script *script;
        struct u_text_reader *reader;
        const struct dsh_line *line;
        int mode,read_rc;
};
int dsh_pull_line_v217(struct dsh_pull_v217 *);
int dsh_script_pull_v217(struct dsh_state *,struct dsh_script *,
    const struct dsh_line *,struct u_text_reader *,int,int *,int *);

#endif
'''
p.write_text(s)

p=d/'dsh_postfix_parse_v197.c'
s=p.read_text().replace('#include "dsh_lex.h"','#include "dsh_lex.h"\n#include "dsh_heap.h"')
s=s.replace('        const kword_t *source,*end;','        struct dsh_pull_v217 *input;')
# All body references are offsets except a transient gap destination.
# Reserve exact logical size; grow in place or copy only live output.
i=s.index('/* Reserve a header')
s=s[:i]+'''static int
pf_room_v217(struct dsh_parser *p,int n)
{
        int need=p->words+p->pending+n,i;
        kword_t *body;
        if(need<=p->capacity) return 1;
        if(need>PF62_MAX_WORDS) return 0;
        if(!dsh_heap_grow(p->body,need)) {
                body=dsh_heap_alloc(need);
                if(!body) return 0;
                for(i=0;i<p->words;++i) body[i]=p->body[i];
                dsh_heap_free(p->body);
                p->body=body;
                p->input->script->tokens=body;
        }
        p->capacity=need;
        return 1;
}

'''+s[i:]
s=s.replace('p->words+p->pending>=p->capacity','!pf_room_v217(p,1)').replace(
    'if(n>p->capacity-p->words-p->pending) return 0;',
    'if(!pf_room_v217(p,n)) return 0;')
a=s.index('/* Input lines were admitted')
b=s.index('static int\ndsh_accept_word',a)
s=s[:a]+'''/* Each physical line has already passed lexical admission.
 * At line end request continuation only under the old depth rule.
 * No raw line survives the next read. */
static void
pf_next(struct dsh_parser *p)
{
        int n=dsh_lex_next_v216(p->input->line,&p->pos,p->cursor);
        if(n>0) return;
        if(!n && p->input->mode!=2 && p->input->script->depth) {
                n=dsh_pull_line_v217(p->input);
                if(n>0) {
                        p->pos=0;
                        p->cursor[0]=(kword_t)DSH_T_SEMI<<DSH_RECORD_TYPE_SHIFT;
                        return;
                }
        }
        p->remaining=0;
        p->error=n;
}

'''+s[b:]
# A redirection path must be copied before fetching the next token.
# V216-B does so; no pointer into the movable body survives pf_next.
a=s.index('int\ndsh_parse_pull_v216(')
s=s[:a]+'''int
dsh_parse_reader_v217(struct dsh_pull_v217 *input,unsigned int max_nodes,
    unsigned int *root,unsigned int *used)
{
        struct dsh_parser p;
        int rc;
        p.input=input;
        p.pos=0;
        p.error=0;
        p.remaining=1;
        p.body=input->script->tokens;
        p.capacity=p.words=p.pending=0;
        p.max_nodes=max_nodes;
        p.used=p.arg_used=0;
        pf_next(&p);
        rc=dsh_parse_list(&p,0U,root);
        if(p.error) return p.error;
        if(rc) return rc;
        if(p.remaining) return DSH_E_SYNTAX;
        *used=p.used;
        return DSH_OK;
}
'''
p.write_text(s)
p=d/'dsh_postfix_v197.h';s=p.read_text()
a=s.index('int dsh_parse_pull_v216(');b=s.index(';',a)+1
s=s[:a]+'''int dsh_parse_reader_v217(struct dsh_pull_v217 *,unsigned int,
    unsigned int *,unsigned int *);'''+s[b:]
p.write_text(s)

p=d/'dsh_exec.c';s=p.read_text().replace('#include "dsh_heap.h"','#include "dsh_heap.h"\n#include "dsh_interactive.h"')
a=s.index('/* Private minimal pull parser:');b=s.index('#include "dsh_pipe_worker_v155.h"',a)
t=s[a:b]
i=t.index('static int\ndsh_save_line_v216(')
t=t[:i].replace('script->depth=script->raw_words=0','script->depth=0')
t=t.replace('Multiline commands keep raw counted lines and replay lexing.',
    'Continuation consumes each admitted line before reading the next.')

# Preserve line admission (including lexical error before execution)
# but no complete input arena and no extra line copy.
s=s[:a]+t+'''int
dsh_pull_line_v217(struct dsh_pull_v217 *in)
{
        unsigned int old;
        int rc;
        do {
                if(in->mode==1) dsh_put_prompt(in->st,1);
                rc=in->mode==1?dsh_getline_tty(in->st):
                    dsh_read_line(in->reader);
                if(rc) {
                        in->read_rc=rc;
                        return DSH_E_SYNTAX;
                }
                in->line=&dsh_input_line;
                old=in->script->ntokens;
                rc=dsh_line_scan_v216(in->script,in->line,1);
                if(rc) {in->mode=2;return rc;}
        } while(old==in->script->ntokens);
        return 1;
}

int
dsh_script_pull_v217(struct dsh_state *st,struct dsh_script *script,
    const struct dsh_line *line,struct u_text_reader *reader,int mode,
    int *status,int *read_rc)
{
        struct dsh_pull_v217 in;
        struct dsh_script *saved;
        kword_t *body;
        unsigned int base=dsh_nodes_active,root,used;
        int rc;
        *status=mode==2?0:(int)st->status;
        *read_rc=0;
        script->ntokens=script->depth=script->words=0;
        rc=dsh_line_scan_v216(script,line,mode!=2);
        if(rc || !script->ntokens) return rc;
        in.st=st;in.script=script;in.line=line;in.reader=reader;
        in.mode=mode;in.read_rc=0;
        if(base>=DSH_PARSE_MAX_NODES) rc=DSH_E_OVERFLOW;
        else rc=dsh_parse_reader_v217(&in,DSH_PARSE_MAX_NODES-base,&root,&used);
        /* Parser errors before the old admission boundary must drain
         * remaining admitted lines; lexical/read failures stop there.
         * Do not dispatch any partly admitted input. */
        while(rc && !in.read_rc && in.mode!=2 && script->depth) {
                int n=dsh_pull_line_v217(&in);
                if(n<0) break;
        }
        *read_rc=in.read_rc;
        if(rc) {
                dsh_script_init(script);
                return rc;
        }
        body=script->tokens;
        script->tokens=0;
        script->ntokens=script->depth=script->words=0;
        dsh_nodes_active=base+used;
        saved=dsh_script_workspace;
        dsh_script_workspace=script;
        *status=dsh_exec_node(st,body+root);
        dsh_script_workspace=saved;
        dsh_nodes_active=base;
        dsh_script_init(script);
        script->tokens=body;
        return DSH_OK;
}

int
dsh_execute_line(struct dsh_state *st,const struct dsh_line *line,
    struct dsh_script *script)
{
        int rc,status,read_rc;
        dsh_script_init(script);
        rc=dsh_script_pull_v217(st,script,line,0,2,&status,&read_rc);
        dsh_script_init(script);
        if(!rc) return status;
        (void)u_puts(2,"DSH: SYNTAX");
        (void)u_crlf(2);
        return DSH_ERROR;
}

'''+s[b:]
a=s.index('static int\ndsh_execute_file_with_script(')
b=s.index('static int\ndsh_execute_file_outer(',a)
t=s[a:b].replace('        unsigned int need_more;','        int read_rc;')
i=t.index('                need_more = 0U;');j=t.index('                st->status',i)
t=t[:i]+'''                rc=dsh_script_pull_v217(st,script,&dsh_input_line,
                    &reader,0,&status,&read_rc);
                if(rc) {
                        rc=read_rc && read_rc!=U_TEXT_EOF ?
                            (dsh_trap_collect()?DSH_ERROR:1):DSH_ERROR;
                        break;
                }
'''+t[j:]
i=t.index('        if (rc == 0 && !st->exit_requested)')
j=t.index('        dsh_script_init(script);',i)
t=t[:i]+'''        if(!rc && !st->exit_requested) rc=status;
'''+t[j:]
s=s[:a]+t+s[b:];p.write_text(s)

p=d/'dsh.c';s=p.read_text()
a=s.index('static int\ndsh_run_loop(');b=s.index('\nint\nmain(',a)
s=s[:a]+'''static int
dsh_run_loop(struct dsh_state *st,int interactive,struct dsh_script *script)
{
        int rc,status,read_rc;
        dsh_script_init(script);
        while(!st->exit_requested) {
                (void)dsh_trap_poll(st);
                if(st->exit_requested) break;
                if(interactive) dsh_put_prompt(st,0);
                rc=interactive?dsh_getline_tty(st):dsh_read_line(0);
                read_rc=rc;
                if(!rc) {
                        rc=dsh_script_pull_v217(st,script,&dsh_input_line,
                            0,interactive,&status,&read_rc);
                        if(!rc) {st->status=status;continue;}
                        if(!read_rc) {
                                (void)u_puts(2,"DSH: SYNTAX");
                                (void)u_crlf(2);
                                st->status=DSH_ERROR;
                                dsh_script_init(script);
                                continue;
                        }
                        st->status=DSH_ERROR;
                }
                if(read_rc<0) {
                        if(!dsh_trap_collect()) break;
                        st->status=DSH_ERROR;
                        dsh_script_init(script);
                        if(interactive) (void)u_crlf(1);
                        (void)dsh_trap_poll(st);
                } else {
                        st->status=1U;
                        dsh_script_init(script);
                }
        }
        dsh_script_init(script);
        return st->exit_requested?(int)st->exit_status:(int)st->status;
}
'''+s[b:];p.write_text(s)
