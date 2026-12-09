#!/usr/bin/env python3
"""Compare post-expansion wildcard tags without changing lexical records."""
from pathlib import Path
import shutil
import sys
src,dst=map(Path,sys.argv[1:3])
variant=sys.argv[3]
assert variant in ('packed','view')
shutil.copytree(src,dst,symlinks=True)
p=dst/'userland/dsh/dsh_exec.c'
s=p.read_text()
a=s.index('/* Match the deliberately small DSH wildcard language.')
b=s.index('#define DSH_ARGV_LOCAL_WORDS',a)
old=s[a:b]
common='''/* Tag only active wildcards. All literal SIXBIT characters remain
 * distinct, including quoted '*' and '?'. Lexer masks stay unchanged. */
#define DSH_STAR_V230 128
#define DSH_ANY_V230 129
static int
dsh_pattern_char_v230(const struct dsh_s6 *s,const struct dsh_mask *m,
    unsigned int pos)
{
        int ch=dsh_s6_get(s,pos);
        if((ch=='*' || ch=='?') && !dsh_mask_test(m,pos))
                return ch=='*'?DSH_STAR_V230:DSH_ANY_V230;
        return ch;
}

'''
match=old[old.index('static int'):].replace('dsh_wild_match(', 'dsh_wild_match_v230(',1)
match=match.replace('pc = dsh_s6_get(pattern, pi);','pc = dsh_pattern_char_v230(pattern, quote_mask, pi);')
match=match.replace("!dsh_mask_test(quote_mask, pi) &&\n                            pc == '*'","pc == DSH_STAR_V230")
match=match.replace("(!dsh_mask_test(quote_mask, pi) &&\n                            pc == '?')","pc == DSH_ANY_V230")
match=match.replace("dsh_s6_get(pattern, pi) == '*' &&\n            !dsh_mask_test(quote_mask, pi)","dsh_pattern_char_v230(pattern, quote_mask, pi) == DSH_STAR_V230")
if variant=='view':
    s=s[:a]+common+match+s[b:]
    s=s.replace('dsh_wild_match(', 'dsh_wild_match_v230(')
    a=s.index('static int\ndsh_has_wild(')
    b=s.index('static int\ndsh_path_join(',a)
    t=s[a:b].replace('ch = dsh_s6_get(s, i);','ch = dsh_pattern_char_v230(s, quote_mask, i);').replace("(ch == '*' || ch == '?') &&\n                    !dsh_mask_test(quote_mask, i)","ch >= DSH_STAR_V230")
    s=s[:a]+t+s[b:]
else:
    # Each cell holds literal SIXBIT or one of two active wildcard tags.
    # 5 cells/word, max 13 words, plus length. Build once per directory
    # component and CASE arm, not once per candidate directory entry.
    common+='''struct dsh_pattern_v230 {
        unsigned int len;
        kword_t words[13];
};
static void
dsh_pattern_pack_v230(struct dsh_pattern_v230 *out,
    const struct dsh_s6 *s,const struct dsh_mask *m)
{
        unsigned int i,j=0;
        kword_t w=0;
        int ch;
        for(i=0;i<s->len;++i) {
                ch=dsh_pattern_char_v230(s,m,i);
                w=(w<<7)|(kword_t)(ch>=DSH_STAR_V230?64+ch-DSH_STAR_V230:ch-32);
                if(i%5U==4U) {out->words[j++]=w;w=0;}
        }
        if(i%5U) out->words[j]=w<<((5U-i%5U)*7U);
        out->len=s->len;
}
static int
dsh_pattern_get_v230(const struct dsh_pattern_v230 *p,unsigned int i)
{
        int c=(int)((p->words[i/5U]>>((4U-i%5U)*7U))&127UL);
        return c>=64?DSH_STAR_V230+c-64:c+32;
}

'''
    match=match.replace('const struct dsh_s6 *pattern,\n    const struct dsh_mask *quote_mask','const struct dsh_pattern_v230 *pattern')
    match=match.replace('dsh_pattern_char_v230(pattern, quote_mask, pi)','dsh_pattern_get_v230(pattern, pi)')
    s=s[:a]+common+match+s[b:]
    # Keep legacy signature as a wrapper for other callers, including
    # the forward declaration. Glob uses the already packed pattern.
    a=s.index('#define DSH_ARGV_LOCAL_WORDS')
    s=s[:a]+'''static int
dsh_wild_match(const struct dsh_s6 *value,const struct dsh_s6 *pattern,
    const struct dsh_mask *quote_mask)
{
        struct dsh_pattern_v230 p;
        dsh_pattern_pack_v230(&p,pattern,quote_mask);
        return dsh_wild_match_v230(value,&p);
}

'''+s[a:]
    a=s.index('static int\ndsh_glob_walk(')
    b=s.index('static int\ndsh_glob_argv(',a)
    t=s[a:b].replace('        struct dsh_s6 component;','        union {\n                struct dsh_s6 text;\n                struct dsh_pattern_v230 tagged;\n        } component;\n        struct dsh_s6 scratch;')
    # The source component is short-lived; reuse union storage after
    # packing. Extra scratch is counted in the measured frame.
    t=t.replace('&component,','&scratch,').replace('&component)','&scratch)')
    t=t.replace('        if (prefix->len == 0U) {','        dsh_pattern_pack_v230(&component.tagged,&scratch,&component_mask);\n        if (prefix->len == 0U) {',1)
    t=t.replace('dsh_wild_match(&name, &scratch, &component_mask)','dsh_wild_match_v230(&name, &component.tagged)')
    s=s[:a]+t+s[b:]
p.write_text(s)
