#!/usr/bin/env python3
"""Compare a shared word scanner with direct counted alias lookup."""
from pathlib import Path
import shutil,sys
src,dst=map(Path,sys.argv[1:3]); v=sys.argv[3]
assert v in ('scan','borrow','both')
shutil.copytree(src,dst,symlinks=True)
p=dst/'userland/dsh/dsh_exec.c';s=p.read_text()
if v in ('scan','both'):
 a=s.index('static int\ndsh_alias_expand(')
 s=s[:a]+'''/* Return the next nonempty blank-separated range. Both passes use
 * the same bounds; no replacement is made before admission. */
static unsigned int
dsh_alias_next_v258(const kword_t *value,unsigned int pos,unsigned int *first)
{
        int next;
        unsigned int len=(unsigned int)value[0];
        while(pos<len && dsh_record_get(value,pos)==' ') ++pos;
        *first=pos;
        next=u_s6_find(value+1U,len,pos,0U);
        return next<0?len:(unsigned int)next;
}

'''+s[a:]
 a=s.index('static int\ndsh_alias_expand(');b=s.index('static int\ndsh_has_wild',a);t=s[a:b]
 t=t.replace('replc, rest, in_word','replc, rest')
 start=t.index('        replc = in_word = 0U;');end=t.index('        if (replc == 0U',start)
 t=t[:start]+'''        replc=p=0U;
        while(p<(unsigned int)value[0]) {
                p=dsh_alias_next_v258(value,p,&first);
                if(first==p) break;
                ++replc;
        }
'''+t[end:]
 start=t.index('                while (p < (unsigned int)value[0]');end=t.index('                if (first == p)',start)
 t=t[:start]+'''                p=dsh_alias_next_v258(value,p,&first);
'''+t[end:];s=s[:a]+t+s[b:]
if v in ('borrow','both'):
 a=s.index('static int\ndsh_alias_expand(');b=s.index('static int\ndsh_has_wild',a);t=s[a:b]
 old='''        (void)dsh_s6_from_counted(&word, v->index[0]);
        if (dsh_s6_equal_record(&word,dsh_const_v255_3))
                return 0;
        i = dsh_alias_find(st, &word);'''
 assert t.count(old)==1;t=t.replace(old,'''        /* Borrow only for lookup, before erase or arena growth. */
        if (dsh_s6_equal_record((const struct dsh_s6 *)v->index[0],dsh_const_v255_3))
                return 0;
        i = dsh_alias_find(st,(const struct dsh_s6 *)v->index[0]);''');s=s[:a]+t+s[b:]
p.write_text(s)
