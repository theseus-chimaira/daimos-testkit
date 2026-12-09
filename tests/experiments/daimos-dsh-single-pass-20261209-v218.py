#!/usr/bin/env python3
"""Private V217-B single-pass admission and pull experiment."""
from pathlib import Path
import subprocess
import sys
repo,root=map(Path,sys.argv[1:])
subprocess.run([sys.executable,str(Path(__file__).with_name(
    'daimos-dsh-reader-pull-20261209-v217b.py')),str(repo),str(root)],
    check=True)
d=root/'userland/dsh'
p=d/'dsh_postfix_parse_v197.c'
s=p.read_text()
s=s.replace('        unsigned int pos;','''        unsigned int pos,line_started;
        kword_t saved_header;
        int bad_depth;''',1)
a=s.index('/* Each physical line has already passed lexical admission.')
b=s.index('static int\ndsh_accept_word',a)
s=s[:a]+'''/* Admit each token exactly once, including skipped tokens on a
 * rejected input unit. A saved header supplies the synthetic line
 * separator without copying a second lookahead record. */
static void
pf_next(struct dsh_parser *p)
{
        struct dsh_script *script=p->input->script;
        int n;
        unsigned int separator,kw;
        if(p->saved_header) {
                p->cursor[0]=p->saved_header;
                p->saved_header=0;
                return;
        }
        for(;;) {
                n=dsh_lex_next_v216(p->input->line,&p->pos,p->cursor);
                if(n>0) break;
                if(n<0) goto end;
                if(p->bad_depth) {n=DSH_E_SYNTAX;goto end;}
                if(p->input->mode==2 || !script->depth) goto end;
                n=dsh_pull_line_v217(p->input);
                if(n<0) goto end;
                p->pos=p->line_started=0;
        }
        separator=!p->line_started && script->ntokens!=0U;
        script->ntokens+=1U+separator;
        if(script->ntokens>DSH_SCRIPT_MAX_TOKENS) {
                n=DSH_E_OVERFLOW;
                goto end;
        }
        script->words+=(unsigned int)n+separator;
        p->line_started=1;
        if(p->input->mode!=2) {
                kw=dsh_record_kw(p->cursor);
                if(kw>=DSH_K_IF && kw<=DSH_K_BEGIN) ++script->depth;
                else if(kw>=DSH_K_FI && kw<=DSH_K_END) {
                        if(!script->depth) p->bad_depth=1;
                        else --script->depth;
                }
        }
        if(separator) {
                p->saved_header=p->cursor[0];
                p->cursor[0]=(kword_t)DSH_T_SEMI<<DSH_RECORD_TYPE_SHIFT;
        }
        return;
end:
        p->remaining=0;
        p->error=n;
}

'''+s[b:]
s=s.replace('        p.pos=0;\n        p.error=0;','''        p.pos=p.line_started=0;
        p.saved_header=0;
        p.bad_depth=p.error=0;''',1)
s=s.replace('''        pf_next(&p);
        rc=dsh_parse_list(&p,0U,root);
        if(p.error) return p.error;
        if(rc) return rc;
        if(p.remaining) return DSH_E_SYNTAX;''','''        pf_next(&p);
        if(!p.remaining) {*used=0;return p.error;}
        rc=dsh_parse_list(&p,0U,root);
        if(!rc && p.remaining) rc=DSH_E_SYNTAX;
        /* Never execute before the entire old input unit is admitted.
         * Even on early grammar/resource failure, drain through its
         * remaining lexical records and continuation lines. */
        while(p.remaining) pf_next(&p);
        if(p.error) return p.error;
        if(rc) return rc;''',1)
p.write_text(s)
p=d/'dsh_exec.c';s=p.read_text()
a=s.index('static int\ndsh_line_scan_v216(')
b=s.index('int\ndsh_script_pull_v217(',a)
s=s[:a]+'''/* Reader only. Lexical admission now belongs to the lookahead. */
int
dsh_pull_line_v217(struct dsh_pull_v217 *in)
{
        int rc;
        if(in->mode==1) dsh_put_prompt(in->st,1);
        rc=in->mode==1?dsh_getline_tty(in->st):dsh_read_line(in->reader);
        if(rc) {
                in->read_rc=rc;
                return DSH_E_SYNTAX;
        }
        in->line=&dsh_input_line;
        return 1;
}

'''+s[b:]
s=s.replace('''        rc=dsh_line_scan_v216(script,line,mode!=2);
        if(rc || !script->ntokens) return rc;
''','')
a=s.index('        if(base>=DSH_PARSE_MAX_NODES) rc=DSH_E_OVERFLOW;')
b=s.index('        *read_rc=in.read_rc;',a)
s=s[:a]+'''        rc=dsh_parse_reader_v217(&in,base>=DSH_PARSE_MAX_NODES?
            0U:DSH_PARSE_MAX_NODES-base,&root,&used);
'''+s[b:]
s=s.replace('''        body=script->tokens;
        script->tokens=0;''','''        if(!used) return DSH_OK;
        body=script->tokens;
        script->tokens=0;''',1)
p.write_text(s)
