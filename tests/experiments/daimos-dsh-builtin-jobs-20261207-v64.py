#!/usr/bin/env python3
"""Share job-control entry checks after removing duplicate argv decode."""
from pathlib import Path
import sys,shlex,subprocess,struct
repo,src,out=map(Path,sys.argv[1:])
s=(out/'combined-v64.c').read_text()
a=s.index('static int dsh_builtin_wait(');b=s.index(';',s.index('static int dsh_builtin_bg(',a))+1
s=s[:a]+'''static int dsh_builtin_job_control(struct dsh_state *st,
    unsigned int argc,struct dsh_s6 *argv,int builtin);
'''+s[b:]
a=s.index('        case DSH_BI_WAIT:');b=s.index('        case DSH_BI_ALIAS:',a)
s=s[:a]+'''        case DSH_BI_WAIT:
        case DSH_BI_FG:
        case DSH_BI_BG:
                return dsh_builtin_job_control(st,argc,argv,builtin);
'''+s[b:]
a=s.index('static int\ndsh_builtin_wait(');b=s.index('static int\ndsh_pipeline_collect(',a)
s=s[:a]+'''static int
dsh_builtin_job_control(struct dsh_state *st,unsigned int argc,
    struct dsh_s6 *argv,int builtin)
{
        struct dsh_job *job;
        unsigned int i;
        int slot,status;
        if(argc>2U)
                return 2;
        if(builtin==DSH_BI_WAIT && argc==1U) {
                status=0;
                for(i=0U;i<DSH_MAX_JOBS;++i)
                        if(st->jobs[i])
                                status=dsh_wait_job_slot(st,i,0);
                return status;
        }
        slot=dsh_job_find(st,argc,argv,builtin==DSH_BI_BG,
            builtin==DSH_BI_WAIT);
        if(slot==-2)
                return 2;
        if(slot<0)
                return 1;
        if(builtin!=DSH_BI_BG)
                return dsh_wait_job_slot(st,(unsigned int)slot,builtin==DSH_BI_FG);
        job=st->jobs[slot];
        if(dsys_procctl(SYS_PROCCTL_EVENT_PGRP,
            SYS_EVENT_ARG(job->pgrp,SYS_EVENT_CONT))<0)
                return 1;
        dsh_job_set_state(job,DSH_JOB_RUNNING);
        return 0;
}

'''+s[b:]
# Also measure combining the two builtin stack frames. The original
# caller already validates the command name; decode operands only.
a=s.index('static int\ndsh_builtin(');b=s.index('static int\ndsh_execute_file_with_script(',a)
t=s[a:b]
t=t.replace('dsh_builtin(struct dsh_state *st, unsigned int argc, struct dsh_s6 *argv,','dsh_builtin_counted(struct dsh_state *st, unsigned int argc, kword_t **records,')
t=t.replace('        struct dsh_s6 name;', '        struct dsh_s6 argv[2];\n        struct dsh_s6 name;',1)
t=t.replace('        switch (builtin) {','''        for(i=1U;i<argc && i<3U;++i)
                if(dsh_s6_from_counted(&argv[i-1U],records[i])!=0)
                        return DSH_ERROR;
        switch (builtin) {''',1)
merged=s[:a]+t+s[b:]
a=merged.index('static int\ndsh_builtin_counted(',merged.index('static int\ndsh_exec_assignment('))
b=merged.index('static int\ndsh_exec_simple_expanded(',a)
merged=merged[:a]+merged[b:]
line=next(l for l in (src/'control.log').read_text().splitlines() if ' -S dsh/dsh_exec.c ' in l)
for name,source in [('jobs',s),('jobs-merged',merged)]:
    p=out/(name+'-v64.c');p.write_text(source)
    asm=p.with_suffix('.s')
    args=shlex.split(line)
    args[args.index('-S')+1]=str(p)
    args[args.index('-o')+1]=str(asm)
    args[1:1]=['-I'+str(repo/'userland/dsh'),'-I'+str(Path(__file__).resolve().parent)]
    subprocess.run(args,cwd=repo/'userland',check=True)
    obj=asm.with_suffix('.dobj')
    subprocess.run(['das','-F','-C','-O',str(obj),str(asm)],check=True)
    h=struct.unpack('<5Q',obj.read_bytes()[:40])
    print(name,'TEXT',h[1]>>18,'DATA',h[1]&0o777777,'BSS',h[2]>>18,flush=True)
