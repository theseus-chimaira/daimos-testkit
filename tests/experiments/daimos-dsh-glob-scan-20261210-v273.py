#!/usr/bin/env python3
"""Compare common wildcard range scan and prefix rewind clearing."""
from pathlib import Path
import shutil,sys
src,dst=map(Path,sys.argv[1:3]);v=sys.argv[3]
assert v in ('range','clear','separator','both')
shutil.copytree(src,dst,symlinks=True)
p=dst/'userland/dsh/dsh_exec.c';s=p.read_text()
if v in ('range','both'):
    s=s.replace('dsh_has_wild(const struct dsh_s6 *s, const struct dsh_mask *quote_mask)','dsh_has_wild_v273(const struct dsh_s6 *s, const struct dsh_mask *quote_mask,\n    unsigned int first,unsigned int last)')
    a=s.index('static int\ndsh_has_wild_v273(');b=s.index('\n}',a)+2;t=s[a:b].replace('i = 0U; i < s->len','i = first; i < last');s=s[:a]+t+s[b:]
    old='''        wildcard=0;
        while(pos<(int)pattern->len) {
                ch=dsh_s6_get(pattern,pos);
                if(ch=='/') break;
                if((ch=='*' || ch=='?') && !dsh_mask_test(quote_mask,pos))
                        wildcard=1;
                ++pos;
        }''';assert s.count(old)==1
    s=s.replace(old,'''        i=u_s6_find(pattern->words,pattern->len,(unsigned int)pos,'/'-040);
        pos=i<0?(int)pattern->len:i;
        wildcard=dsh_has_wild_v273(pattern,quote_mask,(unsigned int)first,(unsigned int)pos);''').replace('int first,i,ch,wildcard,fd,rc;', 'int first,i,wildcard,fd,rc;')
    import re
    s,n=re.subn(r'dsh_has_wild\(&pattern,\s*([^\n;]+?)\)',r'dsh_has_wild_v273(&pattern,\1,0U,pattern.len)',s);assert n==1
if v in ('clear','both'):
    old='while(i<DSH_S6_MAX_WORDS) s->words[i++]=0;';assert s.count(old)==1;s=s.replace(old,'__builtin_memset(s->words+i,0,(DSH_S6_MAX_WORDS-i)*sizeof(kword_t));')
if v=='separator':
    old="if(s->len && !(s->len==1U && dsh_s6_get(s,0U)=='/'))";assert s.count(old)==1;s=s.replace(old,"if(s->len && !(s->len==1U && (s->words[0]>>30U)==017U))")
p.write_text(s)
