#!/usr/bin/env python3
"""Compare identity, embedded job occupancy and startup exit paths."""
from pathlib import Path
import shutil,sys
src,dst=map(Path,sys.argv[1:3]); v=sys.argv[3]
assert v in ('identity','jobs','finish','all','selected')
shutil.copytree(src,dst,symlinks=True)
d=dst/'userland/dsh'
if v in ('identity','all','selected'):
    p=d/'dsh.h';s=p.read_text();old='        const struct dsh_s6 *arg0;\n';assert s.count(old)==1;p.write_text(s.replace(old,''))
    p=d/'dsh_init.c';s=p.read_text();old='        st->arg0 = &st->identity;\n';assert s.count(old)==1;p.write_text(s.replace(old,''))
    p=d/'dsh_pipe_worker_v155.h';s=p.read_text();old='        st->arg0=&st->identity;\n';assert s.count(old)==1;p.write_text(s.replace(old,''))
    p=d/'dsh_env.c';s=p.read_text();old='''                                if (st->arg0 != 0 &&
                                    dsh_s6_append_s6(out, st->arg0) != 0)''';assert s.count(old)==1;p.write_text(s.replace(old,'''                                if (dsh_s6_append_s6(out, &st->identity) != 0)'''))
if v in ('jobs','all'):
    p=d/'dsh.h';s=p.read_text();old='        struct dsh_job *jobs[DSH_MAX_JOBS];\n';assert s.count(old)==1;p.write_text(s.replace(old,''))
    p=d/'dsh_exec.c';s=p.read_text()
    # The owned fixed slot remains occupied after the last child exits;
    # only explicit release clears pgrp. Published PIDs are positive.
    s=s.replace('st->jobs[slot]=0;','st->job_storage_v220[slot].progress.pgrp=0U;')
    s=s.replace('!st->jobs[0] || !st->jobs[1]','!st->job_storage_v220[0].progress.pgrp || !st->job_storage_v220[1].progress.pgrp')
    s=s.replace('!st->jobs[i]','!st->job_storage_v220[i].progress.pgrp')
    s=s.replace('        st->jobs[i]=job;\n','')
    s=s.replace('struct dsh_job *job = st->jobs[i];','struct dsh_job *job = &st->job_storage_v220[i];')
    s=s.replace('if (!job || (explicit_slot','if (!job->progress.pgrp || (explicit_slot')
    s=s.replace('struct dsh_job *job=st->jobs[slot];','struct dsh_job *job=&st->job_storage_v220[slot];')
    s=s.replace('if(job && dsh_job_state','if(job->progress.pgrp && dsh_job_state')
    s=s.replace('st->jobs[i]->','st->job_storage_v220[i].')
    s=s.replace('job = st->jobs[slot];','job = &st->job_storage_v220[slot];')
    s=s.replace('if (job == 0)','if (!job->progress.pgrp)')
    s=s.replace('if(st->jobs[i])','if(st->job_storage_v220[i].progress.pgrp)')
    s=s.replace('st->jobs[slot]->','st->job_storage_v220[slot].')
    assert 'st->jobs' not in s
    p.write_text(s)
if v in ('finish','all','selected'):
    p=d/'dsh.c';s=p.read_text();old='''                rc=dsh_ir_worker_v62(&dsh_main_state);
                return dsh_trap_finish(&dsh_main_state,rc);''';assert s.count(old)==1;s=s.replace(old,'''                rc=dsh_ir_worker_v62(&dsh_main_state);
                goto finish;''')
    old='''                rc = dsh_execute_file(&dsh_main_state, &plan.path);
                return dsh_trap_finish(&dsh_main_state, rc);''';assert s.count(old)==1;s=s.replace(old,'''                rc = dsh_execute_file(&dsh_main_state, &plan.path);
                goto finish;''')
    old='''        return rc;
}''';assert s.endswith(old+'\n');s=s[:-len(old+'\n')]+'''        return rc;
finish:
        return dsh_trap_finish(&dsh_main_state,rc);
}
''';p.write_text(s)
