#!/usr/bin/env python3
"""Compare borrowed WHENCE operands and packed glob literals."""
from pathlib import Path
import shutil,sys
src,dst=map(Path,sys.argv[1:3]);v=sys.argv[3]
assert v in ('whence','glob','both')
shutil.copytree(src,dst,symlinks=True)
p=dst/'userland/dsh/dsh_exec.c';s=p.read_text()
if v in ('whence','both'):
    a=s.index('static int\ndsh_whence(');b=s.index('\n}',a)+2;t=s[a:b]
    t=t.replace('struct dsh_s6 name;', 'const struct dsh_s6 *name;')
    old='''        if (argc != 2U || dsh_s6_from_counted(&name, argv[1]) != 0 ||
            name.len == 0U)
                return DSH_ERROR;''';assert t.count(old)==1
    t=t.replace(old,'''        if (argc != 2U || !argv[1] || !argv[1][0] ||
            argv[1][0]>DSH_S6_MAX_CHARS) return DSH_ERROR;
        name=(const struct dsh_s6 *)argv[1];''').replace('&name','name')
    s=s[:a]+t+s[b:]
if v in ('glob','both'):
    old='''                for(i=first;i<pos;++i)
                        if(dsh_s6_append(prefix,dsh_s6_get(pattern,i)))
                                return -1;''';assert s.count(old)==1
    s=s.replace(old,'''                if(dsh_copy_range_v200(&scratch->name,pattern->words,
                    (unsigned int)first,(unsigned int)pos) ||
                    dsh_s6_append_s6(prefix,&scratch->name)) return -1;''')
    s=s.replace('int first,i,ch,wildcard,fd,rc;','int first,ch,wildcard,fd,rc;')
p.write_text(s)
