#!/usr/bin/env python3
"""Specialize the private V62 shell for flat lexer payload ownership.

The script.tokens field is an opaque allocation-owner pointer in this
experiment; no index entries are stored or dereferenced. Its public
structure layout is unchanged. Production integration should rename
and retype that member in the shared header and recompile its users.
"""
from pathlib import Path
import sys
source,out=map(Path,sys.argv[1:])
s=(source/'executor-pointer-v62.c').read_text()
s=s.replace('#include "daimos-dsh-postfix-20261207-v62.h"',
    '#include "daimos-dsh-flat-arena-20261207-v63.h"')
a=s.index('static int\ndsh_script_depth(')
b=s.index('void\ndsh_script_init(',a)
t=s[a:b].replace('const dsh_record *tokens','const kword_t *tokens')
t=t.replace('dsh_record_kw(tokens[i])','dsh_record_kw(tokens)')
t=t.replace('                if (kw >= DSH_K_IF','                tokens+=dsh_record_words(tokens);\n                if (kw >= DSH_K_IF')
s=s[:a]+t+s[b:]
a=s.index('/* Count with the same lexer used to fill the arena.')
b=s.index('static int\ndsh_script_execute(',a)
s=s[:a]+'''/* Flat lexer records need no per-token pointer table. Appending a
 * line does not move earlier payload on a successful in-place grow.
 * A failed fill leaves the original prefix intact. */
static int
dsh_script_append(struct dsh_script *script,const struct dsh_line *line)
{
        kword_t *payload,*old;
        unsigned int base,count,actual,i,words,actual_words,total,at;
        int rc;

        base=script->ntokens;
        if(base) {
                if(base>=DSH_SCRIPT_MAX_TOKENS)
                        return DSH_E_OVERFLOW;
                ++base;
        }
        rc=pf63_lex(line,DSH_SCRIPT_MAX_TOKENS-base,&count,0,0,&words);
        if(rc!=DSH_OK || !count)
                return rc;
        at=script->words;
        total=at+words+(base!=0U);
        old=(kword_t *)script->tokens;
        payload=old;
        if(!dsh_heap_grow(payload,total)) {
                payload=dsh_heap_alloc(total);
                if(!payload)
                        return DSH_E_OVERFLOW;
                for(i=0U;i<at;++i)
                        payload[i]=old[i];
        }
        if(base)
                payload[at++]=(kword_t)DSH_T_SEMI<<DSH_RECORD_TYPE_SHIFT;
        rc=pf63_lex(line,count,&actual,0,payload+at,&actual_words);
        if(rc!=DSH_OK || actual!=count || actual_words!=words) {
                if(payload!=old)
                        dsh_heap_free(payload);
                else
                        dsh_heap_trim(payload,script->words);
                return rc!=DSH_OK?rc:DSH_E_ARG;
        }
        if(payload!=old)
                dsh_heap_free(old);
        script->tokens=(dsh_record *)payload;
        script->ntokens=base+count;
        script->words=total;
        return DSH_OK;
}

/* Once a complete source record is collected, its raw line is dead.
 * Reuse the 48-word input/RUN union for the two delayed redirects.
 * Grow the token allocation by the maximum new header count and
 * shift the input right. Output consumes the prefix in source order.
 * If fragmentation prevents growth, allocate a separate output
 * extent; both paths use exactly the same flat parser. */
typedef char pf63_scratch_fits[
    DSH_RUN_LOCAL_WORDS>=PF63_SCRATCH_WORDS ? 1 : -1];

'''+s[b:]
a=s.index('static int\ndsh_script_execute(')
b=s.index('int\ndsh_script_feed(',a)
t=s[a:b].replace('kword_t *body;', 'kword_t *body,*input;')
t=t.replace('unsigned int base, root, used, capacity, words, reserve;', 'unsigned int base,root,used,capacity,words,reserve,i;')
x=t.index('        body = dsh_heap_alloc(reserve);')
y=t.index('        if (rc == DSH_OK)',x)
t=t[:x]+'''        input=(kword_t *)script->tokens;
        body=input;
        if(dsh_heap_grow(body,reserve)) {
                i=script->words;
                while(i) {
                        --i;
                        body[i+capacity]=body[i];
                }
                input=body+capacity;
                script->tokens=0; /* Transfer allocation ownership. */
        } else {
                body=dsh_heap_alloc(reserve);
                if(!body)
                        return DSH_E_OVERFLOW;
        }
        rc=pf63_parse(input,script->ntokens,body,reserve,
            capacity,&root,&used,0,&words,0,dsh_run_block);
        dsh_script_init(script);
'''+t[y:]
s=s[:a]+t+s[b:]
a=s.index('int\ndsh_script_feed(');b=s.index('int\ndsh_script_finish(',a)
t=s[a:b].replace('unsigned int old, base;', 'unsigned int old,base,old_words;')
t=t.replace('        old = script->ntokens;', '        old = script->ntokens;\n        old_words=script->words;')
t=t.replace('dsh_script_depth(script, &script->tokens[base],', 'dsh_script_depth(script,(kword_t *)script->tokens+old_words+(old!=0U),')
s=s[:a]+t+s[b:]
assert 'pf62_parse(' not in s and 'dsh_lex_s6_line(' not in s
(out/'executor-v63.c').write_text(s)
# Change only the private request shape and entry points. Keep the
# already-tested V62 worker framing and validator unchanged.
s=(source/'dsh_overlay_v8.h').read_text().replace('daimos-dsh-postfix-20261207-v62.h','daimos-dsh-flat-arena-20261207-v63.h')
s=s.replace('                        dsh_record *tokens;\n','')
s=s.replace('const dsh_record *tokens;', 'const kword_t *tokens;\n                        kword_t *scratch;')
(out/'dsh_overlay_v8.h').write_text(s)
s=(source/'dsh_overlay_stage-v58.c').read_text()
s=s.replace('dsh_lex_s6_line','pf63_lex').replace('dsh_ovl_lex_s6_line_v8','dsh_ovl_lex_v63')
s=s.replace('pf62_parse','pf63_parse').replace('dsh_ovl_pf63_parse_v58','dsh_ovl_parse_v63')
s=s.replace('#include "dsh_lex.c"','#include "lexer-v63.c"').replace('#include "parser-v62.c"','#include "parser-v63.c"')
s=s.replace('r->request.lex.tokens, r->request.lex.capacity,','r->request.lex.capacity,')
s=s.replace('r->request.parse.arg_used,r->request.parse.size,0);','r->request.parse.arg_used,r->request.parse.size,0,\n                    r->request.parse.scratch);')
(out/'dsh_overlay_stage-v63.c').write_text(s)
s=(source/'dsh_overlay-v58.c').read_text()
s=s.replace('dsh_lex_s6_line(const struct dsh_line *line, dsh_record *tokens,','pf63_lex(const struct dsh_line *line,')
s=s.replace('        r.request.lex.tokens = tokens;\n','')
s=s.replace('pf62_parse(const dsh_record *tokens','pf63_parse(const kword_t *tokens')
s=s.replace('unsigned int *size, struct dsh_parse_diag *diag)', 'unsigned int *size, struct dsh_parse_diag *diag,kword_t *scratch)')
s=s.replace('        r.request.parse.tokens = tokens;', '        r.request.parse.tokens = tokens;\n        r.request.parse.scratch=scratch;')
(out/'dsh_overlay-v63.c').write_text(s)
