#!/usr/bin/env python3
"""Compare native snapshot writer and admitted contiguous chunk walk."""
from pathlib import Path
import shutil,sys
src,dst=map(Path,sys.argv[1:3]);v=sys.argv[3]
assert v in ('put','walk','both','fixed')
shutil.copytree(src,dst,symlinks=True)
p=dst/'userland/dsh/dsh_pipe_worker_v155.h';s=p.read_text()
if v in ('put','both'):
    a=s.index('        int n,p=w->used;');b=s.index('        return 0;',a)
    s=s[:a]+'''        int n=w->left,p=w->used;
        if(!n) ++p;
        if(p>=w->limit) return -1;
        if(!n) {
                ++w->chunks;
                n=DSH_PIPE_CHUNK;
        }
        if(w->block && p<w->capacity) {
                w->block[p+n-(DSH_PIPE_CHUNK+1)]=(DSH_PIPE_CHUNK+1-n)*6;
                w->block[p]=value;
        }
        w->used=p+1;
        w->left=n-1;
'''+s[b:]
if v in ('walk','both'):
    s=s.replace('kword_t *src,*dst;','kword_t *src,*dst,*end;')
    old='''        dst=argv[2];
        for(i=2;i<argc;++i) {
                src=argv[i];
                n=(int)*src++/6;
                for(j=0;j<n;++j) *dst++=*src++;
        }''';assert s.count(old)==1
    s=s.replace(old,'''        /* All chunk extents have been admitted, so the second pass
         * needs no further argv pointer loads. Destination trails source. */
        end=src;
        dst=src=argv[2];
        while(src<end) {
                n=(int)*src++/6;
                while(n--) *dst++=*src++;
        }''').replace('int i,n,j;','int i,n;')
if v=='fixed':
    old='''        dst=argv[2];
        for(i=2;i<argc;++i) {
                src=argv[i];
                n=(int)*src++/6;
                for(j=0;j<n;++j) *dst++=*src++;
        }''';assert s.count(old)==1
    s=s.replace(old,'''        dst=src=argv[2];
        for(i=2;i<argc;++i) {
                n=i+1<argc?DSH_PIPE_CHUNK:(int)*src/6;
                ++src;
                while(n--) *dst++=*src++;
        }''').replace('int i,n,j;','int i,n;')
p.write_text(s)
