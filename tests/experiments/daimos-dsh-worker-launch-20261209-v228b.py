#!/usr/bin/env python3
"""V228: common packet builder and shared completion, without nested builder."""
from pathlib import Path
import subprocess
import sys
src,dst=map(Path,sys.argv[1:3])
subprocess.run([sys.executable,str(Path(__file__).with_name(
    'daimos-dsh-worker-launch-20261209-v228.py')),str(src),str(dst)],check=True)
d=dst/'userland/dsh'
p=d/'dsh_pipe_worker_v155.h'
s=p.read_text()
a=s.index('struct dsh_pipe_writer {')
b=s.index('\n};',a)+3
decl=s[a:b]
s=s[:a]+s[b:]
a=s.index('/* Count/emit worker packet.')
b=s.index('static int\ndsh_launch_pipeline_worker(',a)
s=s[:a]+s[b:]
p.write_text(s)
p=d/'dsh_exec.c'
s=p.read_text()
a=s.index('static int dsh_build_worker_v228(')
b=s.index('static int\ndsh_build_request_v228(',a)
s=s[:a]+decl+'''
static int dsh_pipe_snapshot(struct dsh_pipe_writer *,struct dsh_state *,
    unsigned int,kword_t **,unsigned int,const kword_t *,unsigned int);

'''+s[b:]
a=s.index('        if(!path) return dsh_build_worker_v228(')
b=s.index('        used = pgrp_mode',a)
s=s[:a]+'''        if(!path) {
                /* Snapshot packets share admission and completion but not
                 * the ordinary argv/environment record encoding. */
                static const kword_t prefix[]={020UL,0176371636445UL,
                    0551745704543UL,0174463500000UL,3UL,0446350000000UL,
                    5UL,0156021242000UL};
                struct dsh_pipe_writer w;
                w.block=block;
                w.used=SYS_RUN_V2_FIXED_WORDS+sizeof(prefix)/sizeof(prefix[0]);
                w.limit=DSH_RUN_WORDS-3U;
                w.capacity=(int)limit;
                w.chunks=w.left=0;
                if(dsh_pipe_snapshot(&w,st,argc,counted,sections,0,0U) ||
                    w.chunks+2>(int)SYS_RUN_ARG_MAX) return -1;
                if(w.used<=(int)limit)
                        for(i=0U;i<sizeof(prefix)/sizeof(prefix[0]);++i)
                                block[SYS_RUN_V2_FIXED_WORDS+i]=prefix[i];
                used=(unsigned int)w.used;
                argc=(unsigned int)w.chunks+2U;
                envc=0U;
                goto finish;
        }
'''+s[b:]
a=s.index('        return dsh_run_finish_v202(',s.index('static int\ndsh_build_request_v228('))
s=s[:a]+'finish:\n'+s[a:]
p.write_text(s)
