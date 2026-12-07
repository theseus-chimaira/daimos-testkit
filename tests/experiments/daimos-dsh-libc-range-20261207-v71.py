#!/usr/bin/env python3
"""Use native raw SIXBIT range primitives in the V70 C executor."""
from pathlib import Path
import sys
src,out=map(Path,sys.argv[1:])
s=src.read_text()
a=s.index('static int\ndsh_copy_range(')
b=s.index('/* SET, EXPORT, ALIAS',a)
s=s[:a]+'''/* All range callers supply indices into a validated fixed string.
 * Keep the old fixed-buffer zero padding and error behavior. */
static int
dsh_copy_range(struct dsh_s6 *dst, const struct dsh_s6 *src,
    unsigned int first, unsigned int last)
{
        unsigned int end;
        dsh_s6_clear(dst);
        if(first>=last)
                return 0;
        if(first>=src->len)
                return -1;
        end=last<=src->len?last:src->len;
        dst->len=end-first;
        u_s6_slice(dst->words,src->words,first,dst->len);
        return end==last?0:-1;
}

static int
dsh_find_equal(const struct dsh_s6 *s)
{
        return u_s6_find(s->words,s->len,0U,'='-040);
}

'''+s[b:]
a=s.index('        start = 0U;',s.index('static int\ndsh_launch_path_search('))
b=s.index('        return DSH_NOT_FOUND;',a)
s=s[:a]+'''        start=0U;
        do {
                rc=u_s6_find(pval->words,pval->len,start,':'-040);
                i=rc<0?pval->len:(unsigned int)rc;
                if(dsh_make_path(&path,pval,start,i,name)!=0)
                        return DSH_ERROR;
                rc=dsh_launch_path(st,&path,argc,argv,infd,outfd,
                    pgrp_mode,pgrp,pidp);
                if(rc!=DSH_NOT_FOUND)
                        return rc;
                start=i+1U;
        } while(start<=pval->len);
'''+s[b:]
with out.open('x') as f:f.write(s)
