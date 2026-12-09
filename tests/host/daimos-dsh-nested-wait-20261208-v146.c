/* Exercise the exact inner-pipeline wait helper with controlled reports. */
#include <assert.h>
#include <stdio.h>
typedef unsigned long kword_t;
#define DSH_ERROR 2
#define SYS_PROCCTL_EVENT_PID 6U
#define SYS_EVENT_TERM 1U
#define SYS_EVENT_ARG(p,e) ((((e)&07U)<<8U)|((p)&0377U))
#define SYS_WAIT_EXITED 1U
#define SYS_WAIT_STOPPED 2U
#define SYS_WAIT_CONTINUED 3U
#define SYS_WAIT_STATUS_KIND(s) ((unsigned int)((s)>>18U))
#define SYS_WAIT_STATUS_VALUE(s) ((unsigned int)((s)&0777777UL))
static unsigned int waits,events,caught,scenario;
static int dsys_procctl(unsigned int op,unsigned int arg)
{
        assert(op==SYS_PROCCTL_EVENT_PID);
        assert(arg==SYS_EVENT_ARG(events==0?7U:11U,SYS_EVENT_TERM));
        ++events;
        return 0;
}
static int dsh_trap_collect(void) { unsigned int c=caught;caught=0;return (int)c; }
static int dsys_wait(unsigned int pid,kword_t *status,unsigned int flags)
{
        unsigned int n=waits++;
        assert(flags==0U);
        if(scenario==1U) {
                assert(pid==(n<4U?7U:11U));
                if(n==0U) {*status=(kword_t)SYS_WAIT_STOPPED<<18U;return (int)pid;}
                if(n==1U) {*status=(kword_t)SYS_WAIT_CONTINUED<<18U;return (int)pid;}
                if(n==2U) {caught=1;return -1;}
        } else {
                assert(pid==(n==0U?7U:11U));
                if(scenario==2U && n==0U) return -1;
        }
        *status=((kword_t)SYS_WAIT_EXITED<<18U)|(pid==7U?5U:9U);
        return (int)pid;
}
#include "inner-wait-v146.h"
int main(void)
{
        int pids[2]={7,11};
        assert(dsh_wait_inner_pipeline(pids,0,1)==0 && !waits && !events);
        assert(dsh_wait_inner_pipeline(pids,2,0)==9 && waits==2 && !events);
        waits=0;scenario=1;
        assert(dsh_wait_inner_pipeline(pids,2,1)==9 && waits==5 && events==2);
        waits=events=0;scenario=2;
        assert(dsh_wait_inner_pipeline(pids,2,0)==DSH_ERROR && waits==2 && !events);
        puts("V146 direct PID wait/cancel: 4 cases PASS");
        return 0;
}
