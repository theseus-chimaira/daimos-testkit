#!/usr/bin/env python3
"""Use the existing fixed job storage directly; no parallel pointer array.

A zero process group marks an unpublished/free slot. Only successful
positive-pid launches reach publication; preserve DONE until consumed.
"""
from pathlib import Path
import shutil
import sys
src,dst=map(Path,sys.argv[1:3])
shutil.copytree(src,dst,symlinks=True)
d=dst/'userland/dsh'
p=d/'dsh.h'
s=p.read_text()
s=s.replace('        struct dsh_job *jobs[DSH_MAX_JOBS];\n','')
s=s.replace('struct dsh_job job_storage_v220[DSH_MAX_JOBS];',
    'struct dsh_job jobs[DSH_MAX_JOBS]; /* zero pgrp: free */')
p.write_text(s)
p=d/'dsh_init.c'
s=p.read_text().replace('st->jobs[i] = 0;','st->jobs[i].progress.pgrp = 0U;')
p.write_text(s)
p=d/'dsh_exec.c'
s=p.read_text()
s=s.replace('st->jobs[slot]=0;','st->jobs[slot].progress.pgrp=0U;')
s=s.replace('!st->jobs[0] || !st->jobs[1]','!st->jobs[0].progress.pgrp || !st->jobs[1].progress.pgrp')
s=s.replace('if(!st->jobs[i])','if(!st->jobs[i].progress.pgrp)')
s=s.replace('job=&st->job_storage_v220[i];','job=&st->jobs[i];')
s=s.replace('        st->jobs[i]=job;\n','')
s=s.replace('struct dsh_job *job = st->jobs[i];','struct dsh_job *job = &st->jobs[i];')
s=s.replace('struct dsh_job *job=st->jobs[slot];','struct dsh_job *job=&st->jobs[slot];')
s=s.replace('job = st->jobs[slot];','job = &st->jobs[slot];')
a=s.index('static void\ndsh_job_release(')
b=s.index('static int\ndsh_pipeline_collect(',a)
t=s[a:b].replace('if(job &&','if(job->progress.pgrp &&').replace('if (!job ||','if (!job->progress.pgrp ||').replace('if (job == 0)','if (!job->progress.pgrp)').replace('if (!st->jobs[i])','if (!st->jobs[i].progress.pgrp)').replace('st->jobs[i]->','st->jobs[i].').replace('if (st->jobs[i])','if (st->jobs[i].progress.pgrp)')
s=s[:a]+t+s[b:]
# Refuse impossible publication with zero group rather than make it
# silently invisible; all real launch sites already own a positive pid.
s=s.replace('        for(i=0;i<2U;++i)\n                if(!st->jobs[i].progress.pgrp)', '        if(!progress->pgrp) return -1;\n        for(i=0;i<2U;++i)\n                if(!st->jobs[i].progress.pgrp)')
p.write_text(s)
