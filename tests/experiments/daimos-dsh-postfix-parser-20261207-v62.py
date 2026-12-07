#!/usr/bin/env python3
"""Specialize the V57 grammar for direct postfix output.
Early reservations keep the original node-limit diagnostic ordering.
No AST conversion, temporary node array, or output relocation.
"""
from pathlib import Path
import sys
src,out=map(Path,sys.argv[1:])
s=src.read_text().replace('#include "daimos-dsh-ir-parser-20261207-v57.h"',
    '#include "daimos-dsh-postfix-20261207-v62.h"')
s=s.replace('unsigned int capacity, words, arg_used;', 'unsigned int capacity, words, arg_used, pending;')
a=s.index('/* Reserve exactly one header');b=s.index('static int\ndsh_expect_word(',a)
s=s[:a]+'''/* Reserve a header without writing it until its subtree is complete. */
static int
pf_reserve(struct dsh_parser *p)
{
        if (p->used>=p->max_nodes || p->words+p->pending>=p->capacity)
                return dsh_mark_error(p,DSH_E_OVERFLOW,DSH_PE_NONE);
        ++p->used;
        ++p->pending;
        return DSH_OK;
}

/* Span/count fields are filled only once, when the subtree closes. */
static void
pf_finish(struct dsh_parser *p, unsigned int start, unsigned int count,
    kword_t h,unsigned int *out)
{
        *out=p->words;
        p->body[p->words++]=h|
            ((kword_t)(p->words-start+1U)<<5U)|
            ((kword_t)count<<15U);
        --p->pending;
}

static int
dsh_link_node(struct dsh_parser *p,int type,unsigned int left,
    unsigned int right,unsigned int *out)
{
        kword_t h=p->body[left];
        unsigned int start=left+1U-PF62_SPAN(h);
        unsigned int count=1U+PF62_COUNT(h);
        int rc=pf_reserve(p);
        if(rc!=DSH_OK)return rc;
        if(right!=DSH_NONE)count+=PF62_COUNT(p->body[right]);
        pf_finish(p,start,count,(kword_t)type,out);
        return DSH_OK;
}

'''+s[b:]
# Avoid an unsequenced read/increment in the final store.
s=s.replace('p->body[p->words++]=h|','p->body[p->words]=h|').replace('        --p->pending;','        ++p->words;\n        --p->pending;',1)
s=s.replace('p->capacity - p->words','p->capacity - p->words - p->pending')
s=s.replace('*header += 040UL','*header += 1UL<<20U')
a=s.index('static int\ndsh_parse_simple(');b=s.index('static int\ndsh_parse_if(',a)
t=s[a:b].replace('unsigned int node;','unsigned int start=p->words;').replace('kword_t *n;','kword_t h=DSH_N_SIMPLE, *n=&h;')
t=t.replace('dsh_alloc_node(p, DSH_N_SIMPLE, &node)','pf_reserve(p)').replace('        n = &p->body[node];\n','')
t=t.replace('IR57_ARGC','PF62_ARGC').replace('IR57_FLAGS','PF62_FLAGS')
t=t.replace('<< 10U','<< 25U').replace('(a << DSH_SUBST_SHIFT)','(a << 4U)').replace('*n += 040UL','*n += 1UL<<20U')
t=t.replace('*out = node;','pf_finish(p,start,1U,h,out);')
s=s[:a]+t+s[b:]
a=s.index('static int\ndsh_parse_if(');b=s.index('static int\ndsh_parse_for(',a)
t=s[a:b].replace('unsigned int node;','unsigned int start=p->words, count;')
t=t.replace('dsh_alloc_node(p, DSH_N_IF, &node)','pf_reserve(p)')
x=t.index('        ir57_link(p, node, 5U, cond);')
t=t[:x]+'''        count=1U+PF62_COUNT(p->body[cond])+PF62_COUNT(p->body[then_part]);
        if(else_part!=DSH_NONE)count+=PF62_COUNT(p->body[else_part]);
        pf_finish(p,start,count,(kword_t)DSH_N_IF|
            ((kword_t)(else_part!=DSH_NONE)<<25U),out);
        return DSH_OK;
}

'''
s=s[:a]+t+s[b:]
for typ,following in [('FOR','loop'),('DEF','case')]:
 a=s.index('static int\ndsh_parse_'+typ.lower()+'(');b=s.index('static int\ndsh_parse_'+following+'(',a)
 t=s[a:b].replace('unsigned int node;','unsigned int start=p->words;\n        kword_t h=DSH_N_'+typ+';')
 t=t.replace('kword_t *n;', 'kword_t *n=&h;').replace('        n = &p->body[node];\n','')
 t=t.replace('dsh_alloc_node(p, DSH_N_'+typ+', &node)','pf_reserve(p)').replace('&p->body[node]','&h')
 t=t.replace('IR57_ARGC','PF62_ARGC').replace('        ir57_link(p, node, 10U, body);\n        *out = node;','        pf_finish(p,start,1U+PF62_COUNT(p->body[body]),h,out);')
 s=s[:a]+t+s[b:]
a=s.index('static int\ndsh_parse_case(');b=s.index('static int\ndsh_parse_group(',a)
s=s[:a]+'''/* Parse an arm at the same reservation point as V54. Its successor
 * is emitted before closing the current arm. The global 16-node
 * budget bounds this recursion, including malformed input. */
static int
pf_arm(struct dsh_parser *p,unsigned int *out)
{
        unsigned int start=p->words,body,next,count;
        kword_t h=DSH_N_CASE_ARM;
        int rc;
        if(!dsh_accept_word(p,DSH_K_WHEN))
                return dsh_mark_error(p,DSH_E_SYNTAX,DSH_PE_WORD);
        rc=pf_reserve(p);
        if(rc!=DSH_OK)return rc;
        while(p->pos<p->ntokens && dsh_record_kw(p->tokens[p->pos])!=DSH_K_DO) {
                if(DSH_RECORD_TYPE(p->tokens[p->pos])!=DSH_T_WORD ||
                    PF62_ARGC(h)>=DSH_PARSE_MAX_WORDS)
                        return dsh_mark_error(p,DSH_E_SYNTAX,DSH_PE_WORD);
                if(dsh_take_arg(p,&h)!=DSH_OK)return DSH_E_OVERFLOW;
        }
        if(!PF62_ARGC(h))
                return dsh_mark_error(p,DSH_E_SYNTAX,DSH_PE_WORD);
        rc=dsh_expect_word(p,DSH_K_DO);
        if(rc!=DSH_OK)return rc;
        rc=dsh_parse_list(p,DSH_STOP_WHEN|DSH_STOP_ESAC,&body);
        if(rc!=DSH_OK)return rc;
        count=1U+PF62_COUNT(p->body[body]);
        if(p->pos<p->ntokens && dsh_record_kw(p->tokens[p->pos])!=DSH_K_ESAC) {
                rc=pf_arm(p,&next);
                if(rc!=DSH_OK)return rc;
                count+=PF62_COUNT(p->body[next]);
                h|=1UL<<25U;
        }
        pf_finish(p,start,count,h,out);
        return DSH_OK;
}

static int
dsh_parse_case(struct dsh_parser *p,unsigned int *out)
{
        unsigned int start=p->words,arm;
        kword_t h=DSH_N_CASE;
        int rc;
        ++p->pos;
        if(p->pos>=p->ntokens || DSH_RECORD_TYPE(p->tokens[p->pos])!=DSH_T_WORD)
                return dsh_mark_error(p,DSH_E_SYNTAX,DSH_PE_WORD);
        rc=pf_reserve(p);
        if(rc!=DSH_OK)return rc;
        if(dsh_take_arg(p,&h)!=DSH_OK)return DSH_E_OVERFLOW;
        rc=dsh_expect_word(p,DSH_K_IN);
        if(rc!=DSH_OK)return rc;
        if(p->pos>=p->ntokens || dsh_record_kw(p->tokens[p->pos])==DSH_K_ESAC)
                return dsh_mark_error(p,DSH_E_SYNTAX,DSH_PE_WORD);
        rc=pf_arm(p,&arm);
        if(rc!=DSH_OK)return rc;
        rc=dsh_expect_word(p,DSH_K_ESAC);
        if(rc!=DSH_OK)return rc;
        pf_finish(p,start,1U+PF62_COUNT(p->body[arm]),h,out);
        return DSH_OK;
}

'''+s[b:]
s=s.replace('IR57_TYPE(p->body[result]) != DSH_N_LIST ||\n                            IR57_CHILD(p->body, result, 20U) != current',
    'PF62_TYPE(p->body[result]) != DSH_N_LIST ||\n                            result-1U != current')
s=s.replace('ir57_parse(', 'pf62_parse(').replace('IR57_MAX_WORDS','PF62_MAX_WORDS')
s=s.replace('p.words = 1U;', 'p.words = p.pending = 0U;').replace('        body[0] = 0;\n','')
s=s.replace('''        if (ntokens == 0U)
                rc = dsh_alloc_node(&p, DSH_N_EMPTY, root);
        else''','''        if (ntokens == 0U) {
                rc=pf_reserve(&p);
                if(rc==DSH_OK)pf_finish(&p,0U,1U,DSH_N_EMPTY,root);
        } else''')
s=s.replace('        body[0] = p.words;\n','')
s=s.replace('ir57_record','pf_record')
assert 'ir57_' not in s and 'IR57_' not in s and 'dsh_alloc_node' not in s
with out.open('x') as f:f.write(s)
