#!/usr/bin/env python3
"""Private V224 minimal worker launch consolidation; unchanged wire."""
from pathlib import Path
import shutil
import sys
src,dst=map(Path,sys.argv[1:3])
shutil.copytree(src,dst,symlinks=True)
d=dst/'userland/dsh'
p=d/'dsh_exec.c'
s=p.read_text()
a=s.index('static int\ndsh_build_run(')
s=s[:a]+'''static int dsh_build_worker_v228(kword_t *,unsigned int,
    struct dsh_state *,unsigned int,kword_t **,unsigned int,
    unsigned int,unsigned int,unsigned int);

'''+s[a:]
a=s.index('static int\ndsh_build_run(')
b=s.index('/* Namespace presence',a)
t=s[a:b].replace('dsh_build_run(','dsh_build_request_v228(',1)
t=t.replace('unsigned int pgrp_mode, unsigned int pgrp)','unsigned int pgrp_mode, unsigned int pgrp,unsigned int sections)',1)
t=t.replace('        used = pgrp_mode','        if(!path) return dsh_build_worker_v228(block,limit,st,argc,counted,\n            fdmask,pgrp_mode,pgrp,sections);\n        used = pgrp_mode',1)
t+='''/* Existing normal packet interface (also used by differential tests). */
#define dsh_build_run(b,l,s,p,a,v,i,o,f,m,g) \\
        dsh_build_request_v228(b,l,s,p,a,v,i,o,f,m,g,0U)

'''
s=s[:a]+t+s[b:]
a=s.index('static int\ndsh_launch_path(')
b=s.index('static int\ndsh_make_path(',a)
t=s[a:b].replace('dsh_launch_path(','dsh_launch_request_v228(',1)
t=t.replace('int *pidp)','int *pidp,unsigned int sections)',1)
t=t.replace('dsh_build_run(','dsh_build_request_v228(').replace('fdmask, pgrp_mode, pgrp)','fdmask, pgrp_mode, pgrp,sections)')
t=t.replace('                if (dsh_path_exists(path))','                if (!path) return DSH_ERROR;\n                if (dsh_path_exists(path))',1)
t+='''#define dsh_launch_path(s,p,a,v,i,o,m,g,r) \\
        dsh_launch_request_v228(s,p,a,v,i,o,m,g,r,0U)

'''
s=s[:a]+t+s[b:]
p.write_text(s)
p=d/'dsh_pipe_worker_v155.h'
s=p.read_text()
a=s.index('static int\ndsh_launch_pipeline_worker(')
b=s.index('static int\ndsh_pipe_get(',a)
s=s[:a]+'''/* Count/emit worker packet. The shared launch path owns allocation,
 * synchronous RUN, PID publication and release. Keep the original
 * 189-word snapshot bound even if fewer than three FD maps exist. */
static int
dsh_build_worker_v228(kword_t *block,unsigned int limit,
    struct dsh_state *st,unsigned int argc,kword_t **argv,
    unsigned int fdmask,unsigned int mode,unsigned int pgrp,
    unsigned int sections)
{
        static const kword_t prefix[]={020UL,0176371636445UL,0551745704543UL,
                0174463500000UL,3UL,0446350000000UL,5UL,0156021242000UL};
        struct dsh_pipe_writer w;
        unsigned int i;
        w.block=block;
        w.used=SYS_RUN_V2_FIXED_WORDS+sizeof(prefix)/sizeof(prefix[0]);
        w.limit=DSH_RUN_WORDS-3U;
        w.capacity=(int)limit;
        w.chunks=w.left=0;
        if(dsh_pipe_snapshot(&w,st,argc,argv,sections,0,0U) ||
            w.chunks+2>(int)SYS_RUN_ARG_MAX) return -1;
        if(w.used<=(int)limit)
                for(i=0U;i<sizeof(prefix)/sizeof(prefix[0]);++i)
                        block[SYS_RUN_V2_FIXED_WORDS+i]=prefix[i];
        return dsh_run_finish_v202(block,limit,(unsigned int)w.used,
            (unsigned int)w.chunks+2U,0U,0,1,fdmask,mode,pgrp);
}

static int
dsh_launch_pipeline_worker(struct dsh_state *st,unsigned int argc,
    kword_t **argv,unsigned int mode,unsigned int pgrp,int *pidp,int builtin,
    const kword_t *body,unsigned int body_words)
{
        /* Minimal profile does not launch a subtree by -P140. */
        (void)body; (void)body_words;
        return dsh_launch_request_v228(st,0,argc,argv,0,1,mode,pgrp,pidp,
            dsh_snapshot_sections_v195(builtin));
}

'''+s[b:]
p.write_text(s)
