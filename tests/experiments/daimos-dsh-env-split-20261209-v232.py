#!/usr/bin/env python3
"""Share raw SIXBIT split helpers without changing variable ownership."""
from pathlib import Path
import shutil
import sys
src,dst=map(Path,sys.argv[1:3])
variant=sys.argv[3]
assert variant in ('shared','native-find')
shutil.copytree(src,dst,symlinks=True)
d=dst/'userland/dsh'
p=d/'dsh_exec.c'
s=p.read_text()
a=s.index('/* Both fixed strings and packed alias records')
b=s.index('/* All shell assignments',a)
t=s[a:b].replace('static int\ndsh_copy_range_v200','int\ndsh_copy_range_v200',1)
t=t.replace('first>last || last>DSH_S6_MAX_CHARS','first>last || last-first>DSH_S6_MAX_CHARS',1)
# The raw range is explicitly bounded by its caller. The widened
# end position admits environment values beyond character 64.
i=t.index('static int\ndsh_find_equal')
t=t[:i]+'''int
dsh_find_equal_v232(const kword_t *words,unsigned int len)
{
'''+('''        return u_s6_find(words,len,0U,'='-040);
''' if variant=='native-find' else '''        unsigned int i;
        for(i=0U;i<len;++i)
                if(((words[i/6U]>>(30U-6U*(i%6U)))&077UL)==('='-040))
                        return (int)i;
        return -1;
''')+'''}

'''
s=s[:a]+s[b:]
a=s.index('/* EXPORT, ALIAS and bare assignments use the same split.')
b=s.index('/* Numeric builtins',a)
t+= '''/* Both sides are bounded independently; callers bound the raw
 * source and select the first equals sign before calling. */
int
dsh_split_assignment_v232(const kword_t *words,unsigned int len,
    unsigned int eq,struct dsh_s6 *name,struct dsh_s6 *value)
{
        if(eq>=len || eq>DSH_S6_MAX_CHARS ||
            len-eq-1U>DSH_S6_MAX_CHARS) return -1;
        if(dsh_copy_range_v200(name,words,0U,eq) ||
            dsh_copy_range_v200(value,words,eq+1U,len)) return -1;
        return 0;
}

'''
s=s[:a]+s[b:]
s=s.replace('dsh_find_equal(&word)','dsh_find_equal_v232(word.words,word.len)').replace('dsh_find_equal(&name)','dsh_find_equal_v232(name.words,name.len)')
s=s.replace('dsh_split_assignment(&word, (unsigned int)eq,','dsh_split_assignment_v232(word.words,word.len,(unsigned int)eq,')
s=s.replace('dsh_split_assignment(word, eq,','dsh_split_assignment_v232(word->words,word->len,eq,')
assert 'dsh_split_assignment(' not in s and 'dsh_find_equal(' not in s
p.write_text(s)
p=d/'dsh_s6.c'
p.write_text(p.read_text()+'\n'+t)
p=d/'dsh.h'
s=p.read_text()
i=s.index('int dsh_var_set_counted_v213')
s=s[:i]+'''/* Raw SIXBIT ranges are borrowed only during these calls. */
int dsh_copy_range_v200(struct dsh_s6 *,const kword_t *,unsigned int,unsigned int);
int dsh_find_equal_v232(const kword_t *,unsigned int);
int dsh_split_assignment_v232(const kword_t *,unsigned int,unsigned int,
    struct dsh_s6 *,struct dsh_s6 *);
'''+s[i:]
p.write_text(s)
p=d/'dsh_init.c'
s=p.read_text()
a=s.index('static int\ndsh_split_env(')
b=s.index('void\ndsh_state_init(',a)
s=s[:a]+'''static int
dsh_split_env(const kword_t *record,struct dsh_s6 *name,
    struct dsh_s6 *value)
{
        unsigned int len=(unsigned int)(record[0]&0777777UL);
        int eq;
        if(len>SYS_RUN_ARG_MAX_CHARS) return -1;
        eq=dsh_find_equal_v232(record+1U,len);
        if(eq<0) return -1;
        return dsh_split_assignment_v232(record+1U,len,(unsigned int)eq,
            name,value);
}

'''+s[b:]
p.write_text(s)
if variant=='native-find':
    p=dst/'userland/Makefile'
    s=p.read_text().replace('libc/s6_slice-v1.s libc/put-s6-v1.s','libc/s6_slice-v1.s libc/s6_find-v1.s libc/put-s6-v1.s')
    p.write_text(s)
