/* Current exact scoped cleanup and WAIT event engine.
 * The inherited fixture injects trap interruption even when the
 * configured production trap collector is a constant zero. */
#include <assert.h>
#include <stdio.h>
#include "dsh.h"
#undef dsh_trap_collect
static unsigned int waits,events,caught,scenario,sleeps;
static unsigned int wide_count,wide_refused,wide_expect[8];
static int wide_pids[8]={21,24,27,30,33,36,39,42};
int dsys_procctl(unsigned int op,unsigned int arg)
{
        assert(op==SYS_PROCCTL_SCOPE_CANCEL);
        ++events;
        if(scenario==15U) {
                assert(events<=wide_count && arg==(unsigned int)wide_pids[events-1U]);
                return (wide_refused&(1U<<(events-1U))) ? -1 : 0;
        }
        if(scenario==3U) {
                assert(arg==(events<=3U?7U:11U));
                return events<=2U?SYS_SCOPE_CANCEL_BUSY:0;
        }
        assert(arg==(events==1U?7U:11U));
        if(scenario==4U && arg==7U) return -1;
        if(scenario==5U && arg==11U) return -1;
        if(scenario==6U) return -1;
        return 0;
}
int dsys_sleep(unsigned int ticks) {assert(ticks==1U);++sleeps;return 0;}
static int dsh_trap_collect(void) { unsigned int c=caught;caught=0;return (int)c; }
int dsys_wait(unsigned int pid,kword_t *status,unsigned int flags)
{
        unsigned int n=waits++;
        if(scenario==15U) {
                assert(flags==0U && n<wide_count && pid==wide_expect[n]);
                *status=((kword_t)SYS_WAIT_EXITED<<18U)|pid;
                return (int)pid;
        }
        if(scenario>=7U) {
                unsigned int kind=SYS_WAIT_EXITED,value=0;
                int child=7;
                if(scenario==7U) {
                        /* Last pipeline stage exits first with a full
                         * native event status, then another child. */
                        assert(pid==(0400U|7U) && flags==0U && n<2U);
                        child=n?7:11;
                        value=n?5U:0400007U;
                } else if(scenario==8U) {
                        assert(pid==7U && flags==0U && n<3U);
                        kind=n==0U?SYS_WAIT_STOPPED:n==1U?SYS_WAIT_CONTINUED:SYS_WAIT_EXITED;
                        value=9U;
                } else if(scenario==9U) {
                        assert(pid==(0400U|7U) && flags==SYS_WAIT_NOHANG && n<4U);
                        if(n==3U) return 0;
                        kind=n==0U?SYS_WAIT_STOPPED:n==1U?SYS_WAIT_CONTINUED:SYS_WAIT_EXITED;
                        child=n==2U?11:7;
                        value=3U;
                } else if(scenario==10U) {
                        assert(pid==(0400U|7U) && flags==0U && n<2U);
                        if(n==1U) {caught=1;return -1;}
                        child=11;value=0400007U;
                } else if(scenario==11U) {
                        assert(pid==(0400U|7U) && flags==0U && n==0U);
                        kind=SYS_WAIT_STOPPED;
                } else if(scenario==12U) {
                        assert(pid==7U && flags==0U && n==0U);
                        kind=SYS_WAIT_CONTINUED;
                } else if(scenario==13U) {
                        assert(pid==7U && flags==0U && n==0U);
                        child=11;
                } else if(scenario==14U) {
                        assert(pid==7U && flags==0U && n==0U);
                        return -1;
                } else assert(0);
                *status=((kword_t)kind<<18U)|value;
                return child;
        }
        assert(flags==0U);
        if(scenario==1U) {
                assert(pid==(n<4U?7U:11U));
                if(n==0U) {*status=(kword_t)SYS_WAIT_STOPPED<<18U;return (int)pid;}
                if(n==1U) {*status=(kword_t)SYS_WAIT_CONTINUED<<18U;return (int)pid;}
                if(n==2U) {caught=1;return -1;}
        } else {
                assert(pid==(scenario==4U?(n==0U?11U:7U):(n==0U?7U:11U)));
                if((scenario==2U && n==0U) || (scenario==4U && pid==7U)) return -1;
        }
        *status=((kword_t)SYS_WAIT_EXITED<<18U)|(pid==7U?5U:9U);
        return (int)pid;
}
#include "wait-helpers.h"
static void reset(unsigned int s) {waits=events=caught=sleeps=0;scenario=s;}
int main(void)
{
        int pids[2]={7,11};
        assert(dsh_wait_inner_pipeline(pids,0,1)==0 && !waits && !events);
        assert(dsh_wait_inner_pipeline(pids,2,0)==9 && waits==2 && !events);
        reset(1);assert(dsh_wait_inner_pipeline(pids,2,1)==9 && waits==5 && events==2);
        reset(2);assert(dsh_wait_inner_pipeline(pids,2,0)==DSH_ERROR && waits==2 && !events);
        reset(3);assert(dsh_wait_inner_pipeline(pids,2,1)==9 && waits==2 && events==4 && sleeps==2);
        reset(4);assert(dsh_wait_inner_pipeline(pids,2,1)==DSH_ERROR && waits==2 && events==2);
        reset(5);assert(dsh_wait_inner_pipeline(pids,2,1)==DSH_ERROR && waits==2 && events==2);
        reset(6);assert(dsh_wait_inner_pipeline(pids,2,1)==DSH_ERROR && waits==2 && events==2);
        puts("DSH exact scoped PID cleanup: 8/8 PASS");
        {
                unsigned int i,pass,n,cases=0;
                /* Exhaust every cancellation outcome up to the eight-stage
                 * limit. Accepted children must be reaped before refused
                 * ones, in original stage order within each partition. */
                for(wide_count=0;wide_count<=8U;++wide_count)
                        for(wide_refused=0;wide_refused<(1U<<wide_count);++wide_refused) {
                                n=0;
                                for(pass=0;pass<2U;++pass)
                                        for(i=0;i<wide_count;++i)
                                                if(((wide_refused>>i)&1U)==pass)
                                                        wide_expect[n++]=(unsigned int)wide_pids[i];
                                reset(15U);
                                assert(dsh_wait_inner_pipeline(wide_pids,wide_count,1)==
                                    (wide_refused ? DSH_ERROR :
                                     wide_count ? wide_pids[wide_count-1U] : 0));
                                assert(waits==wide_count && events==wide_count);
                                ++cases;
                        }
                assert(cases==511U);
                puts("DSH scoped cancellation masks: 511/511 PASS");
        }
        {
                struct dsh_job_progress j;
                unsigned int full;
#define START(s,n) reset(s);j.pgrp=7U;j.last_pid=(n)==1U?7U:11U;j.remaining=(n);j.meta=0;full=0
                START(7U,2U);
                assert(!dsh_wait_events(&j,0400U|7U,0,0,&full));
                assert(!j.remaining && dsh_job_state(&j)==DSH_JOB_DONE &&
                    dsh_job_status(&j)==7U && full==0400007U && waits==2);
                START(8U,1U);
                assert(!dsh_wait_events(&j,7U,0,1,&full));
                assert(!j.remaining && full==9U && waits==3);
                START(9U,2U);
                assert(!dsh_wait_events(&j,0400U|7U,1,0,0));
                assert(j.remaining==1U && dsh_job_state(&j)==DSH_JOB_RUNNING &&
                    dsh_job_status(&j)==3U && waits==4);
                START(10U,2U);
                assert(dsh_wait_events(&j,0400U|7U,0,0,&full)==DSH_WAIT_INTERRUPTED);
                assert(j.remaining==1U && full==0400007U && waits==2);
                START(11U,2U);
                assert(dsh_wait_events(&j,0400U|7U,0,0,&full)==1 &&
                    j.remaining==2U && dsh_job_state(&j)==DSH_JOB_STOPPED);
                START(12U,1U);
                assert(dsh_wait_events(&j,7U,0,2,&full)==DSH_ERROR && j.remaining==1U);
                START(13U,1U);
                assert(dsh_wait_events(&j,7U,0,2,&full)==DSH_ERROR && j.remaining==1U);
                START(14U,1U);
                assert(dsh_wait_events(&j,7U,0,2,&full)==DSH_ERROR && j.remaining==1U);
#undef START
        }
        puts("DSH common WAIT events: 8/8 PASS");return 0;
}
