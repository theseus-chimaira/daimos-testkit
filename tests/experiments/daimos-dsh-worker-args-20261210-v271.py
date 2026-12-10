#!/usr/bin/env python3
"""Remove unused private call arguments in the existing minimal profile."""
from pathlib import Path
import shutil,sys
src,dst=map(Path,sys.argv[1:3]);v=sys.argv[3]
assert v in ('snapshot','launch','both')
shutil.copytree(src,dst,symlinks=True)
d=dst/'userland/dsh';p=d/'dsh_exec.c';q=d/'dsh_pipe_worker_v155.h';s=p.read_text();t=q.read_text()
if v in ('snapshot','both'):
    old='''static int dsh_pipe_snapshot(struct dsh_pipe_writer *,struct dsh_state *,
    unsigned int,kword_t **,unsigned int,const kword_t *,unsigned int);''';assert s.count(old)==1
    s=s.replace(old,'''#if DSH_MINIMAL_PROFILE
static int dsh_pipe_snapshot_v271(struct dsh_pipe_writer *,struct dsh_state *,
    unsigned int,kword_t **,unsigned int);
#define dsh_pipe_snapshot(w,st,argc,argv,sections,body,words) \\
        dsh_pipe_snapshot_v271(w,st,argc,argv,sections)
#else
'''+old+'\n#endif')
    old='''static int
dsh_pipe_snapshot(struct dsh_pipe_writer *w,struct dsh_state *st,
    unsigned int argc,kword_t **argv,unsigned int sections,
    const kword_t *body,unsigned int body_words)''';assert t.count(old)==1
    t=t.replace(old,'''#if DSH_MINIMAL_PROFILE
static int
dsh_pipe_snapshot_v271(struct dsh_pipe_writer *w,struct dsh_state *st,
    unsigned int argc,kword_t **argv,unsigned int sections)
#else
'''+old+'\n#endif')
    t=t.replace('        (void)body; (void)body_words;\n        if (!argc) return -1;','        if (!argc) return -1;',1)
    t=t.replace('if(argc>DSH_MAX_ARGS || (!argc && (!body || !body_words)) ||','if(argc>DSH_MAX_ARGS ||\n#if !DSH_MINIMAL_PROFILE\n            (!argc && (!body || !body_words)) ||\n#endif')
if v in ('launch','both'):
    a=s.index('static int dsh_launch_pipeline_worker(');b=s.index(';',a)+1;old=s[a:b];s=s[:a]+'''#if DSH_MINIMAL_PROFILE
static int dsh_launch_pipeline_worker_v271(struct dsh_state *,unsigned int,
    kword_t **,unsigned int,unsigned int,int *,int);
#define dsh_launch_pipeline_worker(st,argc,argv,mode,pgrp,pid,builtin,body,words) \\
        dsh_launch_pipeline_worker_v271(st,argc,argv,mode,pgrp,pid,builtin)
#else
'''+old+'\n#endif'+s[b:]
    old='''static int
dsh_launch_pipeline_worker(struct dsh_state *st,unsigned int argc,
    kword_t **argv,unsigned int mode,unsigned int pgrp,int *pidp,int builtin,
    const kword_t *body,unsigned int body_words)''';assert t.count(old)==1
    t=t.replace(old,'''#if DSH_MINIMAL_PROFILE
static int
dsh_launch_pipeline_worker_v271(struct dsh_state *st,unsigned int argc,
    kword_t **argv,unsigned int mode,unsigned int pgrp,int *pidp,int builtin)
#else
'''+old+'\n#endif')
    t=t.replace('        (void)body; (void)body_words;\n        return dsh_launch_request_v228', '#if !DSH_MINIMAL_PROFILE\n        (void)body; (void)body_words;\n#endif\n        return dsh_launch_request_v228')
p.write_text(s);q.write_text(t)
