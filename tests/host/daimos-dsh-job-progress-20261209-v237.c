/* V210 WAIT fixture extended to compare the actual lifecycle callers.
 * Each run emits the syscall trace and normalized published progress. */
#include <stdio.h>
#include <string.h>
#include <assert.h>
#include "dsh.h"
#undef dsh_trap_collect
#define DSH_WAIT_INTERRUPTED (-3)

static unsigned int dsh_pipeline_worker_active;
static unsigned int scenario,step,poll_steps,interrupted,refuse_cont;
static int dsh_trap_collect(void)
{
        int rc=(int)interrupted;
        interrupted=0;
        return rc;
}
int dsys_procctl(unsigned int op,unsigned int arg)
{
        printf("P:%u:%u ",op,arg);
        if(op==SYS_PROCCTL_EVENT_PGRP && refuse_cont) return -1;
        if(op==SYS_PROCCTL_TTY_GETMODE) return scenario==6U?-1:(int)SYS_TTY_MODE_COOKED;
        return 0;
}
int dsys_wait(unsigned int select,kword_t *status,unsigned int flags)
{
        unsigned int n=step++,kind=SYS_WAIT_EXITED,v=0400007U;
        int pid=7;
        printf("W:%u:%u ",select,flags);
        if(flags) {
                ++poll_steps;
                if(scenario!=5U || poll_steps!=1U) return 0;
        } else if(scenario==1U && n==poll_steps)
                kind=SYS_WAIT_STOPPED;
        else if(scenario==2U && n==poll_steps)
                kind=SYS_WAIT_CONTINUED;
        else if(scenario==3U && n==poll_steps) {
                interrupted=1;
                return -1;
        } else if(scenario==4U) return -1;
        else if(scenario==7U) pid=11;
        *status=SYS_WAIT_STATUS(kind,v);
        return pid;
}
#include "job-progress-v237.inc"

static struct dsh_state st;
static struct dsh_s6 label;
static void reset(void)
{
        memset(&st,0,sizeof(st));
        st.shell_pgrp=3U;
        step=poll_steps=interrupted=refuse_cont=0;
}
static void seed(unsigned int pgrp,unsigned int state)
{
        struct dsh_job_progress p;
        p.pgrp=pgrp;p.last_pid=pgrp;p.remaining=1U;
        p.meta=0;
        dsh_job_set_state(&p,state);
        dsh_job_set_tty(&p,DSH_JOB_TTY_NONE);
        assert(dsh_job_store(&st,&p,&label)>=0);
}
static void result(int rc)
{
        unsigned int i;
        printf("R:%d:%u ",rc,st.job_recent_v219);
        for(i=0;i<DSH_MAX_JOBS;++i) {
#ifdef DSH_DIRECT_SLOTS_V237
                struct dsh_job *p=&st.jobs[i];
                if(!p->progress.pgrp) p=0;
#else
                struct dsh_job *p=st.jobs[i];
#endif
                if(p) printf("J:%u:%u:%u:%lu:%lu:%lu ",p->progress.pgrp,
                    p->progress.last_pid,p->progress.remaining,
                    (unsigned long)p->progress.meta,
                    (unsigned long)p->label[0],(unsigned long)p->label[1]);
                else printf("FREE ");
        }
        puts("");
}
int main(void)
{
        unsigned int tty,interactive,worker,exact,occupancy,state,fg,refuse;
        unsigned int cases=0;
        label.len=1;label.words[0]=050UL<<30U;
        for(tty=0;tty<2;++tty)
            for(interactive=0;interactive<2;++interactive)
                for(worker=0;worker<2;++worker)
                    for(exact=0;exact<2;++exact)
                        for(occupancy=0;occupancy<=2;++occupancy)
                            for(scenario=0;scenario<8;++scenario) {
                                reset();
                                st.tty_attached=tty;st.interactive=interactive;
                                dsh_pipeline_worker_active=worker;
                                if(occupancy) seed(13,DSH_JOB_RUNNING);
                                if(occupancy==2) seed(14,DSH_JOB_STOPPED);
                                result(dsh_wait_fresh_v210(&st,7U,7U,1U,&label,exact));
                                ++cases;
                            }
        for(tty=0;tty<2;++tty)
            for(interactive=0;interactive<2;++interactive)
                for(worker=0;worker<2;++worker)
                    for(state=0;state<3;++state)
                        for(fg=0;fg<2;++fg)
                            for(refuse=0;refuse<2;++refuse)
                                for(scenario=0;scenario<8;++scenario) {
                                    reset();
                                    st.tty_attached=tty;st.interactive=interactive;
                                    dsh_pipeline_worker_active=worker;
                                    seed(7,state);
                                    refuse_cont=refuse;
                                    result(dsh_wait_job_slot(&st,0,fg));
                                    ++cases;
                                }
        /* Empty slots must not issue WAIT, even after release/reuse. */
        reset();scenario=0;seed(7,DSH_JOB_RUNNING);
        dsh_job_release(&st,0);
        dsh_job_poll_one(&st,0);
        assert(step==0);
        result(dsh_wait_job_slot(&st,0,1));
        assert(step==0);
        printf("V237 %u lifecycle cases\n",cases+1);
        return 0;
}
