#!/usr/bin/env python3
"""Share snapshot argument and packed payload record emission."""
from pathlib import Path
import shutil,sys
src,dst=map(Path,sys.argv[1:3]); v=sys.argv[3]
assert v in ('vector','payload','both')
shutil.copytree(src,dst,symlinks=True)
p=dst/'userland/dsh/dsh_pipe_worker_v155.h';s=p.read_text()
if v in ('vector','both'):
    a=s.index('/* Variant-specific functions')
    s=s[:a]+'''/* Both positional and command vectors use plain counted records. */
static int
dsh_pipe_emit_vector_v249(struct dsh_pipe_writer *w,kword_t **v,
    unsigned int n)
{
        while(n--) if(dsh_pipe_record(w,*v++)) return -1;
        return 0;
}

'''+s[a:]
    old='''        for(i=0U;i<positions;++i) {
                if(dsh_pipe_record(w,st->counted_args[i])) return -1;
        }'''
    assert s.count(old)==1;s=s.replace(old,'''        if(dsh_pipe_emit_vector_v249(w,st->counted_args,positions)) return -1;''')
    old='''        for(i=0U;i<argc;++i) if(dsh_pipe_record(w,argv[i])) return -1;
        return 0;'''
    assert s.count(old)==1;s=s.replace(old,'''        return dsh_pipe_emit_vector_v249(w,argv,argc);''')
if v in ('payload','both'):
    a=s.index('/* Variant-specific functions')
    s=s[:a]+'''/* Emit a length and its canonical payload without a temporary record. */
static int
dsh_pipe_emit_payload_v249(struct dsh_pipe_writer *w,const kword_t *p,
    unsigned int len)
{
        if(dsh_pipe_put(w,len)) return -1;
        return dsh_pipe_words(w,p,(unsigned int)(((int)len+5)/6));
}

'''+s[a:]
    old='''                    dsh_pipe_put(w,nl) || dsh_pipe_words(w,p,nw) ||
                    dsh_pipe_put(w,vl) ||
                    dsh_pipe_words(w,p+nw,(unsigned int)(((int)vl+5)/6)))'''
    assert s.count(old)==1;s=s.replace(old,'''                    dsh_pipe_emit_payload_v249(w,p,nl) ||
                    dsh_pipe_emit_payload_v249(w,p+nw,vl))''')
p.write_text(s)
