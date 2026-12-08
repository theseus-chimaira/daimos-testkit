/* Native external STOP/CONT while a canonical DCS read owns a saved
 * executive continuation. Only public RUN/PROCINFO/WAIT/PROCCTL and
 * actual terminal input are used. Parent and child share foreground pgrp. */
#include "dsys.h"
#include "proc.h"
#include "../test_sixbit.h"

static void line(const char *s)
{
        while (*s) (void)dsys_writechar(1, *s++);
        (void)dsys_writechar(1, '\r');
        (void)dsys_writechar(1, '\n');
}

static const kword_t path[] = {
        18UL, TEST_SIX6('/', 'S', 'Y', 'S', 'T', 'E'),
        TEST_SIX6('M', '/', 'E', 'X', 'E', 'C'),
        TEST_SIX6('/', 'S', 'T', 'O', 'P', '9')
};

/* /SYSTEM/EXEC/STOP9 is exactly 18 characters. */
static int spawn(void)
{
        kword_t block[SYS_RUN_V2_FIXED_WORDS + 4U + 4U + 2U + 3U];
        struct sys_run_v2 *r = (struct sys_run_v2 *)block;
        unsigned int i, n = SYS_RUN_V2_FIXED_WORDS;
        r->flags = SYS_RUN_PGRP_INHERIT;
        r->pgrp = 0;
        r->argc = 2;
        r->envc = 0;
        r->fdmap_count = 3;
        for (i=0;i<4U;++i) block[n++]=path[i];
        for (i=0;i<4U;++i) block[n++]=path[i];
        block[n++]=1;
        block[n++]=TEST_SIX6('C',' ',' ',' ',' ',' ');
        for (i=0;i<3U;++i) block[n++]=SYS_RUN_FD_MAP(i,i);
        r->version_words=SYS_RUN_HEADER(SYS_RUN_VERSION_2,n);
        return dsys_run(r);
}

static int state(int pid)
{
        struct sys_procinfo p;
        unsigned int i;
        for(i=1;i<SYS_PROC_SLOTS;++i)
                if(dsys_procinfo(i,&p)==0 && p.pid==(kword_t)pid)
                        return (int)p.state;
        return -1;
}

static int await_state(int pid,int want)
{
        unsigned int i;
        for(i=0;i<120U;++i) {
                if(state(pid)==want) return 0;
                if(dsys_sleep(1U)!=0) return -1;
        }
        return -1;
}

static int event(int pid,unsigned int code,unsigned int kind)
{
        kword_t status=0;
        if(dsys_procctl(SYS_PROCCTL_EVENT_PID,
            SYS_EVENT_ARG((unsigned int)pid,code))!=0) return -1;
        if(dsys_wait((unsigned int)pid,&status,0U)!=pid) return -1;
        return SYS_WAIT_STATUS_KIND(status)==kind ? 0 : -1;
}

int main(int argc,kword_t **argv)
{
        kword_t record[3],status;
        int pid,rc=0;
        (void)argv;
        if(argc==2) {
                line("CHILD-READ");
                if(dsys_read_words(0,record,3U)!=2 ||
                    record[0]!=((1UL<<30U)|6UL) ||
                    record[1]!=TEST_SIX6('R','E','A','D','O','K')) return 9;
                line("CHILD-OK");
                return 27;
        }
        pid=spawn();
        if(pid<=0) return 1;
        if(await_state(pid,PROC_SLEEP)!=0) { rc=2; goto fail; }
        if(event(pid,SYS_EVENT_TSTP,SYS_WAIT_STOPPED)!=0 ||
            state(pid)!=PROC_STOP) { rc=3; goto fail; }
        line("STOPPED-READ");
        /* Retire the existing canonical extent while the child is stopped. */
        if(dsys_procctl(SYS_PROCCTL_TTY_SETMODE,SYS_TTY_MODE_RAW)!=
            (int)SYS_TTY_MODE_RAW ||
            dsys_procctl(SYS_PROCCTL_TTY_SETMODE,SYS_TTY_MODE_COOKED)!=
            (int)SYS_TTY_MODE_COOKED) { rc=4; goto fail; }
        if(event(pid,SYS_EVENT_CONT,SYS_WAIT_CONTINUED)!=0 ||
            await_state(pid,PROC_SLEEP)!=0) { rc=5; goto fail; }
        line("CONTINUED-SLEEP");
        /* Host sends READOK only after observing this exact marker. */
        if(dsys_wait((unsigned int)pid,&status,0U)!=pid ||
            SYS_WAIT_STATUS_KIND(status)!=SYS_WAIT_EXITED ||
            SYS_WAIT_STATUS_VALUE(status)!=27U) { rc=6; goto fail; }
        line("STOP-READ-PASS");
        return 0;
fail:
        (void)dsys_procctl(SYS_PROCCTL_EVENT_PID,
            SYS_EVENT_ARG((unsigned int)pid,SYS_EVENT_CONT));
        (void)dsys_procctl(SYS_PROCCTL_EVENT_PID,
            SYS_EVENT_ARG((unsigned int)pid,SYS_EVENT_TERM));
        (void)dsys_wait((unsigned int)pid,&status,0U);
        line("STOP-READ-FAIL");
        return rc;
}
