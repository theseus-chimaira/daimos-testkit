#!/usr/bin/env python3
"""Private V78: match a range of the original packed pattern, no copied mask."""
from pathlib import Path
import sys
src, out = map(Path, sys.argv[1:])
s = src.read_text()
old = '''static int dsh_wild_match(const struct dsh_s6 *value,
    const struct dsh_s6 *pattern, const struct dsh_mask *quote_mask);'''
assert s.count(old)==1
s=s.replace(old,'''static int dsh_wild_match(const struct dsh_s6 *value,
    const struct dsh_s6 *pattern, const struct dsh_mask *quote_mask,
    int first, int last);''')
a=s.index('static int\ndsh_wild_match(')
b=s.index('#define DSH_ARGV_LOCAL_WORDS',a)
s=s[:a]+'''/* Range offsets remain in the original pattern and quotation mask.
 * All lengths are bounded by DSH_S6_MAX_CHARS. */
static int
dsh_wild_match(const struct dsh_s6 *value, const struct dsh_s6 *pattern,
    const struct dsh_mask *quote_mask, int first, int last)
{
        int vi=0, pi=first, star=-1, retry=0;
        int pc;

        while (vi < (int)value->len) {
                if (pi < last) {
                        pc = dsh_s6_get(pattern, pi);
                        if (pc == '*' && !dsh_mask_test(quote_mask, pi)) {
                                star = pi++;
                                retry = vi;
                                continue;
                        }
                        if ((pc == '?' && !dsh_mask_test(quote_mask, pi)) ||
                            pc == dsh_s6_get(value, vi)) {
                                ++pi;
                                ++vi;
                                continue;
                        }
                }
                if (star < 0)
                        return 0;
                pi = star + 1;
                vi = ++retry;
        }
        while (pi < last && dsh_s6_get(pattern, pi) == '*' &&
            !dsh_mask_test(quote_mask, pi))
                ++pi;
        return pi == last;
}

'''+s[b:]
a=s.index('static int\ndsh_glob_walk(')
b=s.index('static int\ndsh_glob_argv(',a)
t=s[a:b]
t=t.replace('    unsigned int pos,','    int pos,').replace('        struct dsh_s6 component;\n','').replace('        struct dsh_mask component_mask;\n','').replace('        unsigned int bit;','        int first, i;')
t=t.replace('pos < pattern->len','pos < (int)pattern->len').replace('pos >= pattern->len','pos >= (int)pattern->len')
a1=t.index('        dsh_s6_clear(&component);'); b1=t.index('        if (prefix->len == 0U)',a1)
t=t[:a1]+'''        first=pos;
        wildcard=0;
        while (pos < (int)pattern->len) {
                int ch=dsh_s6_get(pattern,pos);
                if(ch=='/')break;
                if((ch=='*' || ch=='?') && !dsh_mask_test(quote_mask,pos))
                        wildcard=1;
                ++pos;
        }
        if (!wildcard) {
                if (dir.len && !(dir.len==1U && dsh_s6_get(&dir,0U)=='/') &&
                    dsh_s6_append(&dir,'/')!=0)
                        return -1;
                for (i=first;i<pos;++i)
                        if(dsh_s6_append(&dir,dsh_s6_get(pattern,i))!=0)
                                return -1;
                goto next_component;
        }

'''+t[b1:]
t=t.replace('''                dsh_s6_clear(&next);
                if (dsh_s6_append(&next, '.') != 0 ||
                    dsh_s6_pack(&next, record, U_PATH_WORDS) != 0)
                        return -1;''','''                record[0]=1U;
                record[1]=016UL<<30; /* counted SIXBIT dot */''')
t=t.replace('dsh_wild_match(&name, &component, &component_mask)','dsh_wild_match(&name, pattern, quote_mask, first, pos)')
# DIRREAD returns a bounded native name. Only its counted payload
# is consumed by dsh_s6_from_counted; avoid clearing the path buffer.
old='''                if (u_s6_from_dirent(record, U_PATH_WORDS, &ent) != 0 ||
                    dsh_s6_from_counted(&name, record) != 0)
                        continue;'''
assert t.count(old)==1
t=t.replace(old,'''                if (ent.name.chars > VFS_NAME_MAX_CHARS)
                        continue;
                record[0]=ent.name.chars;
                for (i=0;i<(int)VFS_NAME_WORDS;++i)
                        record[i+1]=ent.name.words[i];
                if (dsh_s6_from_counted(&name,record)!=0)
                        continue;''')
s=s[:a]+t+s[b:]
assert s.count('dsh_wild_match(&value,&pattern,&pattern_quote)')==1
s=s.replace('dsh_wild_match(&value,&pattern,&pattern_quote)','dsh_wild_match(&value,&pattern,&pattern_quote,0,(int)pattern.len)')
with out.open('x') as f:f.write(s)
