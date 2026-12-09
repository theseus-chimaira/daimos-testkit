#!/usr/bin/env python3
"""V239: compare fixed header admission and bounded word counts on V238-C."""
from pathlib import Path
import shutil, sys
src, dst = map(Path, sys.argv[1:3])
variant = sys.argv[3]
assert variant in ('header', 'count', 'chunks')
shutil.copytree(src, dst, symlinks=True)
d = dst / 'userland/dsh'
p = d / 'dsh_pipe_worker_v155.h'
s = p.read_text()
def replace(s, old, new):
    assert s.count(old) == 1, old
    return s.replace(old, new, 1)
s = replace(s, '''        p=block;end=block+words;
        if(dsh_pipe_get(&p,end,&v) || v!=DSH_PIPE_MAGIC ||
            dsh_pipe_get(&p,end,&v) || v>0777777UL) goto done;
        st->status=(unsigned int)v;
        if(dsh_pipe_get(&p,end,&v) || v>7U) goto done;
        dsh_pipe_mask=(unsigned int)v;
        if(dsh_pipe_get(&p,end,&v) || (v>DSH_S6_MAX_CHARS && v!=S6OPT_END_OFFSET)) goto done;
        dsh_opt_offset=(unsigned int)v;''', '''        end=block+words;
        /* The fixed four-word prefix is admitted before reading any field. */
        if(words<4U || block[0]!=DSH_PIPE_MAGIC || block[1]>0777777UL ||
            block[2]>7U || (block[3]>DSH_S6_MAX_CHARS &&
            block[3]!=S6OPT_END_OFFSET)) goto done;
        st->status=(unsigned int)block[1];
        dsh_pipe_mask=(unsigned int)block[2];
        dsh_opt_offset=(unsigned int)block[3];
        p=block+4U;''')
if variant == 'count':
    # All callers admit only nonnegative values in bounded ranges. Keep
    # the full native word comparison before narrowing to int.
    s = replace(s, '''dsh_pipe_get(const kword_t **p,const kword_t *end,kword_t *value)
{
        if(*p>=end) return -1;
        *value=*(*p)++;
        return 0;
}''', '''dsh_pipe_count_v239(const kword_t **p,const kword_t *end,
    unsigned int limit)
{
        kword_t value;
        if(*p>=end) return -1;
        value=*(*p)++;
        if(value>limit) return -1;
        return (int)value;
}''')
    s = replace(s, '        kword_t v;\n        unsigned int words,i,cmdc;', '        int v;\n        unsigned int words,i,cmdc;')
    s = replace(s, 'dsh_pipe_get(&p,end,&v) || v>DSH_MAX_ARGS', '(v=dsh_pipe_count_v239(&p,end,DSH_MAX_ARGS))<0')
    s = replace(s, 'if(dsh_pipe_get(&p,end,&v)) goto done;', 'if((v=dsh_pipe_count_v239(&p,end,2U))<0) goto done;')
    s = replace(s, 'if(++i>DSH_MAX_VARS || v>2U ||', 'if(++i>DSH_MAX_VARS ||')
    s = replace(s, '''dsh_pipe_get(&p,end,&v) ||
            v>DSH_MAX_ARGS''', '''(v=dsh_pipe_count_v239(&p,end,DSH_MAX_ARGS))<0''')
    s = replace(s, 'dsh_pipe_get(&p,end,&v) || v!=(kword_t)(end-p)', '(v=dsh_pipe_count_v239(&p,end,PF62_MAX_WORDS))<0 || v!=end-p')
    q = d / 'dsh_pipe_functions_v140.h'
    t = q.read_text()
    t = replace(t, '        kword_t n;', '        int n;')
    t = replace(t, '''dsh_pipe_get(p,end,&n) || !n ||
                    n>(kword_t)(end-*p)''', '''(n=dsh_pipe_count_v239(p,end,PF62_MAX_WORDS))<=0 ||
                    n>end-*p''')
    q.write_text(t)
if variant == 'chunks':
    s = replace(s, '''                if(!v || v>6U*DSH_PIPE_CHUNK ||
                    (i+1<argc && v!=6U*DSH_PIPE_CHUNK)) return 0;
                n=(int)v/6;
                if(n*6!=(int)v) return 0;''', '''                if(i+1<argc) {
                        if(v!=6U*DSH_PIPE_CHUNK) return 0;
                        n=DSH_PIPE_CHUNK;
                } else {
                        if(!v || v>6U*DSH_PIPE_CHUNK) return 0;
                        n=(int)v/6;
                        if(n*6!=(int)v) return 0;
                }''')
    s = replace(s, '''                n=(int)*src++/6;
                for(j=0;j<n;++j) *dst++=*src++;''', '''                n=i+1<argc ? DSH_PIPE_CHUNK : (int)*src/6;
                ++src;
                for(j=0;j<n;++j) *dst++=*src++;''')
p.write_text(s)
