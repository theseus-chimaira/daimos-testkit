#!/usr/bin/env python3
"""Size-only single-job alternative, without programmable traps.
Not a production port: full-table STOP ownership needs review.
"""
from pathlib import Path
import subprocess
import sys
repo,root=map(Path,sys.argv[1:])
subprocess.run([sys.executable,str(Path(__file__).with_name(
    'daimos-dsh-trap-profile-20261209-v219.py')),str(repo),str(root)],
    check=True)
d=root/'userland/dsh'
p=d/'dsh.h'
s=p.read_text().replace('#define DSH_MAX_JOBS            4U',
    '#define DSH_MAX_JOBS            1U').replace('        unsigned int job_serial;\n','')
p.write_text(s)
p=d/'dsh_init.c'
p.write_text(p.read_text().replace('        st->job_serial = 0U;\n',''))
p=d/'dsh_exec.c'
s=p.read_text()
a=s.index('static unsigned int\ndsh_job_serial(')
b=s.index('static void\ndsh_job_set_state(',a)
s=s[:a]+s[b:]
a=s.index('        unsigned int i;\n        unsigned int serial;',s.index('static int\ndsh_job_store('))
b=s.index('        if (command != 0)',a)
s=s[:a]+'''        unsigned int i=0;
        int was_used=st->jobs[0]!=0;
        if(was_used) {
                if(st->jobs[0]->progress.pgrp!=progress->pgrp) return -1;
        } else {
                st->jobs[0]=(struct dsh_job *)dsh_heap_alloc(
                    sizeof(struct dsh_job)/sizeof(kword_t));
                if(!st->jobs[0]) return -1;
        }
        st->jobs[0]->progress=*progress;
'''+s[b:]
a=s.index('        unsigned int number, serial, best_serial, state;',s.index('static int\ndsh_job_find('))
b=s.index('\n}',a)
s=s[:a]+'''        unsigned int number,state;
        struct dsh_job *job=st->jobs[0];
        if(argc>2U) return -2;
        if(argc==2U) {
                if(dsh_record_get(argv[1],0U)=='%') {
                        if(dsh_parse_uint(argv[1],1U,&number) || number!=1U)
                                return -2;
                } else {
                        if(dsh_parse_uint(argv[1],0U,&number)) return -2;
                        if(!job || job->progress.pgrp!=number) return -1;
                }
        }
        if(!job) return -1;
        state=dsh_job_state(&job->progress);
        if((!include_done && state==DSH_JOB_DONE) ||
            (stopped_only && state!=DSH_JOB_STOPPED)) return -1;
        return 0;'''+s[b:]
p.write_text(s)
