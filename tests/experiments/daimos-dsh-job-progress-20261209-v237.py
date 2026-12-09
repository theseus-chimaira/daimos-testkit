#!/usr/bin/env python3
"""Compare shared fresh/resumed job completion on the frozen V235 tree."""
from pathlib import Path
import shutil
import sys
src,dst=map(Path,sys.argv[1:3])
variant=sys.argv[3]
assert variant in ('common','finish')
shutil.copytree(src,dst,symlinks=True)
p=dst/'userland/dsh/dsh_exec.c'
s=p.read_text()
a=s.index('static int\ndsh_wait_fresh_v210(')
b=s.index('/* Resolve an explicit slot',a)
fresh=s[a:b]
i=s.index('static int\ndsh_wait_job_slot(')
j=s.index('static int\ndsh_builtin_wait(',i)
resume=s[i:j]
if variant=='common':
    helper='''/* A negative slot owns unpublished progress, not a table entry.
 * Existing slots retain their original poll/resume admission. */
static int
dsh_wait_progress_v237(struct dsh_state *st,struct dsh_job_progress *j,
    unsigned int selector,int exact_mode,int slot,int foreground,
    const struct dsh_s6 *label)
{
        unsigned int full=dsh_job_status(j),mode;
        int rc;
        do {
                rc=dsh_wait_events_v210(j,selector,0U,exact_mode,&full);
                if(slot>=0) {
                        if(rc==DSH_WAIT_INTERRUPTED)
                                dsh_job_set_state(j,DSH_JOB_RUNNING);
                        if(rc==1 || rc==DSH_WAIT_INTERRUPTED)
                                dsh_job_set_tty(j,DSH_JOB_TTY_NONE);
                        if(foreground && st->tty_attached) {
                                mode=dsh_tty_mode();
                                if(mode!=DSH_JOB_TTY_NONE &&
                                    (rc==DSH_WAIT_INTERRUPTED ||
                                    dsh_job_state(j)==DSH_JOB_STOPPED))
                                        dsh_job_set_tty(j,mode);
                                dsh_tty_take(st);
                        }
                        if(rc!=DSH_WAIT_INTERRUPTED &&
                            (dsh_job_state(j)!=DSH_JOB_STOPPED ||
                            (rc?rc:(int)full)!=1))
                                dsh_job_release(st,(unsigned int)slot);
                        break;
                }
                if(rc!=1 && rc!=DSH_WAIT_INTERRUPTED) break;
                mode=DSH_JOB_TTY_NONE;
                if((st->tty_attached && (st->interactive || exact_mode)) ||
                    (exact_mode && rc==DSH_WAIT_INTERRUPTED && st->interactive))
                        mode=dsh_tty_mode();
                dsh_job_set_state(j,rc==1?DSH_JOB_STOPPED:DSH_JOB_RUNNING);
                dsh_job_set_tty(j,mode);
                if(dsh_job_store(st,j,label)>=0) break;
                if(rc==1) {rc=DSH_ERROR;break;}
        } while(1);
        if(slot<0 && st->interactive) dsh_tty_take(st);
        if(rc==DSH_WAIT_INTERRUPTED) return DSH_ERROR;
        return rc?rc:(int)full;
}

'''
    fresh=fresh[:fresh.index('        unsigned int selector')]+'''        j.pgrp=pgrp;
        j.last_pid=last_pid;
        j.remaining=count;
        j.meta=0;
        return dsh_wait_progress_v237(st,&j,
            pgrp|(exact?0U:SYS_WAIT_PGRP_FLAG),
            exact?(dsh_pipeline_worker_active?1:2):0,-1,0,label);
}

'''
    resume=resume.replace('        unsigned int full_status;\n','')
    resume=resume[:resume.index('        full_status=')]+'''        return dsh_wait_progress_v237(st,&job->progress,
            (dsh_pipeline_worker_active?0U:SYS_WAIT_PGRP_FLAG) |
            job->progress.pgrp,0,(int)slot,foreground,0);
}

'''
else:
    # Narrow alternative: share STOP/interrupt TTY metadata update
    # without imposing another general-purpose wait dispatcher.
    helper='''/* Publish only resumable progress; callers retain TTY sampling
 * and table ownership at the original lifecycle boundary. */
static void
dsh_wait_pause_v237(struct dsh_job_progress *j,int rc,unsigned int mode)
{
        dsh_job_set_state(j,rc==1?DSH_JOB_STOPPED:DSH_JOB_RUNNING);
        dsh_job_set_tty(j,mode);
}

'''
    fresh=fresh.replace('''                dsh_job_set_state(&j,rc==1?DSH_JOB_STOPPED:DSH_JOB_RUNNING);
                dsh_job_set_tty(&j,mode);''','''                dsh_wait_pause_v237(&j,rc,mode);''')
    resume=resume.replace('''        if(rc==DSH_WAIT_INTERRUPTED)
                dsh_job_set_state(&job->progress,DSH_JOB_RUNNING);
        if(rc==1 || rc==DSH_WAIT_INTERRUPTED)
                dsh_job_set_tty(&job->progress,DSH_JOB_TTY_NONE);''','''        if(rc==1 || rc==DSH_WAIT_INTERRUPTED)
                dsh_wait_pause_v237(&job->progress,rc,DSH_JOB_TTY_NONE);''')
s=s[:i]+resume+s[j:]
s=s[:a]+helper+fresh+s[b:]
p.write_text(s)
