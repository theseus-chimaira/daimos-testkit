/* Exercise the exact V156 helper, including mixed cancel outcomes. */
#include <assert.h>
#include <stdio.h>
typedef unsigned long kword_t;
#define DSH_ERROR 2
#define SYS_PROCCTL_SCOPE_CANCEL 056U
#define SYS_SCOPE_CANCEL_BUSY (-2)
#define SYS_WAIT_EXITED 1U
#define SYS_WAIT_STOPPED 2U
#define SYS_WAIT_CONTINUED 3U
#define SYS_WAIT_STATUS_KIND(s) ((unsigned int)((s)>>18U))
#define SYS_WAIT_STATUS_VALUE(s) ((unsigned int)((s)&0777777UL))
static unsigned int waits,events,caught,scenario,sleeps;
static int dsys_procctl(unsigned int op,unsigned int arg)
{
        assert(op==SYS_PROCCTL_SCOPE_CANCEL);
        ++events;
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
static int dsys_sleep(unsigned int ticks) {assert(ticks==1U);++sleeps;return 0;}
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
                assert(pid==(scenario==4U?(n==0U?11U:7U):(n==0U?7U:11U)));
                if((scenario==2U && n==0U) || (scenario==4U && pid==7U)) return -1;
        }
        *status=((kword_t)SYS_WAIT_EXITED<<18U)|(pid==7U?5U:9U);
        return (int)pid;
}
#include "inner-wait-v156.h"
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
        puts("V156 exact scoped PID cleanup: 8/8 PASS");return 0;
}
