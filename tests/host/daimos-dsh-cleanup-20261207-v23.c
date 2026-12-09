/* Exercise production alias expansion and numbered job slots, with
 * allocation accounting and explicit failure injection. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "dsh_exec.c"

static unsigned int live, allocated, fail_alloc;

kword_t *dsh_heap_alloc(unsigned int words)
{
        kword_t *p;
        if (fail_alloc)
                return 0;
        p = malloc((words + 1U) * sizeof(*p));
        if (p == 0)
                return 0;
        *p = words;
        ++allocated;
        live += words;
        return p + 1;
}
void dsh_heap_free(kword_t *p)
{
        if (p != 0) {
                live -= p[-1];
                free(p - 1);
        }
}

static int make_s6(struct dsh_s6 *s, const char *text)
{
        dsh_s6_clear(s);
        while (*text)
                if (dsh_s6_append(s, *text++) != 0)
                        return -1;
        return 0;
}

static struct dsh_state state;

/* Test actual shared publication/rollback code, with fake syscalls. */
static unsigned int term_calls, wait_calls, expected_group, expected_waits;
static unsigned int cont_calls, expected_cont_group;
static unsigned int tty_test, tty_step, fail_cont;
static const unsigned int tty_ops[] = {
        SYS_PROCCTL_TTY_SETMODE, SYS_PROCCTL_TTY_SETFG,
        SYS_PROCCTL_EVENT_PGRP, SYS_PROCCTL_TTY_SETFG,
        SYS_PROCCTL_TTY_SETMODE
};
static unsigned int fd_calls, fail_fd_call, close_calls;
static int streams[2], saved[2];
static char message[128];
static unsigned int message_len;
int dsys_procctl(unsigned int op, unsigned int arg)
{
        if (tty_test) {
                unsigned int args[] = { SYS_TTY_MODE_COOKED, expected_cont_group,
                    SYS_EVENT_ARG(expected_cont_group, SYS_EVENT_CONT),
                    state.shell_pgrp, SYS_TTY_MODE_RAW };
                if (tty_step >= sizeof(tty_ops)/sizeof(tty_ops[0]) ||
                    op != tty_ops[tty_step] || arg != args[tty_step])
                        abort();
                ++tty_step;
                if (op == SYS_PROCCTL_EVENT_PGRP && fail_cont)
                        return -1;
                return 0;
        }
        if (op == SYS_PROCCTL_EVENT_PGRP && expected_cont_group &&
            arg == SYS_EVENT_ARG(expected_cont_group, SYS_EVENT_CONT)) {
                ++cont_calls;
                return 0;
        }
        if(op!=SYS_PROCCTL_EVENT_PGRP || arg!=SYS_EVENT_ARG(expected_group,SYS_EVENT_TERM)) abort();
        ++term_calls; return 0;
}
int dsys_wait(unsigned int select,kword_t *status,unsigned int flags)
{
        if (tty_test) {
                if (select != (SYS_WAIT_PGRP_FLAG | expected_cont_group) ||
                    flags != SYS_WAIT_NOHANG)
                        abort();
                return 0;
        }
        if(select!=(SYS_WAIT_PGRP_FLAG|expected_group) || flags || wait_calls>=expected_waits) abort();
        ++wait_calls; *status=SYS_WAIT_STATUS(SYS_WAIT_EXITED,0U); return (int)(expected_group+wait_calls-1U);
}
int u_putc(int fd,int ch)
{
        (void)fd;
        if(message_len+1U>=sizeof(message)) abort();
        message[message_len++]=(char)ch; message[message_len]=0; return 0;
}
int u_puts(int fd,const char *s)
{ while(*s) u_putc(fd,*s++); return 0; }
int u_crlf(int fd) { return u_putc(fd,'\n'); }
int u_put_uint(int fd,kword_t n) { if(n>9U) abort(); return u_putc(fd,'0'+(int)n); }
int dsys_dup(int fd)
{
        if(fd<0 || fd>1) abort();
        if(++fd_calls==fail_fd_call) return -1;
        saved[fd]=streams[fd]; return fd+3;
}
int dsys_dup2(int fd,int out)
{
        if(out<0 || out>1) abort();
        if(fd==out) return out;
        if(++fd_calls==fail_fd_call) return -1;
        streams[out]=(fd==3 || fd==4)?saved[fd-3]:fd;
        return out;
}
int dsys_close(int fd)
{ if(fd!=3 && fd!=4) abort(); ++close_calls; return 0; }

int main(void)
{
        struct dsh_s6 label;
        unsigned int i;
        int a,b;

        make_s6(&label,"GROUP");
        for(i=0U;i<DSH_MAX_JOBS;++i) {
                message_len=0;
                if(dsh_publish_background(&state,10U+i,10U+i,1U,&label) ||
                    state.jobs[i]->pgrp!=10U+i || message[0]!='%' || message[1]!=(char)('1'+i) ||
                    term_calls || wait_calls) return 1;
        }
        expected_group=20U; expected_waits=3U; message_len=0;
        if(dsh_publish_background(&state,20U,22U,3U,&label)!=DSH_ERROR ||
            term_calls!=1U || wait_calls!=3U || strcmp(message,"DSH: JOB TABLE FULL\n")) return 2;
        for(i=0U;i<DSH_MAX_JOBS;++i) dsh_job_release(&state,i);
        fail_alloc=1U; expected_group=30U; expected_waits=1U; wait_calls=0U;
        if(dsh_publish_background(&state,30U,30U,1U,&label)!=DSH_ERROR ||
            term_calls!=2U || wait_calls!=1U || live) return 3;
        for(i=0U;i<=4U;++i) {
                streams[0]=0; streams[1]=1; fd_calls=close_calls=0; fail_fd_call=i;
                if(i==0U) {
                        if(dsh_builtin_fds(7,8,&a,&b) || streams[0]!=7 || streams[1]!=8) return 4;
                        dsh_builtin_fds_restore(a,b);
                        if(close_calls!=2U) return 5;
                } else if(dsh_builtin_fds(7,8,&a,&b)!=-1 || a!=-1 || b!=-1 || close_calls!=i/2U) return 6;
                if(streams[0]!=0 || streams[1]!=1) return 7;
        }
        puts("DSH group publication and fd rollback: PASS");
        /* Reuse slot 1 after slot 2 was published: recency is not slot
         * number. Default BG must select the newest stopped group, then
         * the older stopped group while the first is running. */
        fail_alloc = 0;
        if (dsh_job_store(&state,40U,40U,1U,0U,DSH_JOB_STOPPED,
            DSH_JOB_TTY_NONE,&label) != 0 ||
            dsh_job_store(&state,41U,41U,1U,0U,DSH_JOB_STOPPED,
            DSH_JOB_TTY_NONE,&label) != 1) return 8;
        dsh_job_release(&state,0U);
        if (dsh_job_store(&state,42U,42U,1U,0U,DSH_JOB_STOPPED,
            DSH_JOB_TTY_NONE,&label) != 0) return 9;
        expected_cont_group = 42U;
        if (dsh_builtin_bg(&state,1U,0) || cont_calls != 1U ||
            dsh_job_state(state.jobs[0]) != DSH_JOB_RUNNING ||
            dsh_job_state(state.jobs[1]) != DSH_JOB_STOPPED) return 10;
        expected_cont_group = 41U;
        if (dsh_builtin_bg(&state,1U,0) || cont_calls != 2U ||
            dsh_job_state(state.jobs[1]) != DSH_JOB_RUNNING ||
            dsh_builtin_bg(&state,1U,0) != 1 || cont_calls != 2U) return 11;
        dsh_job_release(&state,0U);
        dsh_job_release(&state,1U);
        if (live) return 12;
        puts("DSH default BG recency and stable slots: PASS");
        /* Explicit group/slot and default selection share eligibility,
         * without changing malformed references or numeric parsing. */
        {
                struct dsh_s6 args[2];
                unsigned int value = 012345U;
                if (dsh_job_store(&state,40U,40U,1U,0U,DSH_JOB_RUNNING,
                    DSH_JOB_TTY_NONE,&label) != 0 ||
                    dsh_job_store(&state,41U,41U,1U,0U,DSH_JOB_STOPPED,
                    DSH_JOB_TTY_NONE,&label) != 1 ||
                    dsh_job_store(&state,42U,42U,0U,7U,DSH_JOB_DONE,
                    DSH_JOB_TTY_NONE,&label) != 2) return 13;
                if (dsh_job_find(&state,1U,0,0,0) != 1 ||
                    dsh_job_find(&state,1U,0,0,1) != 2 ||
                    dsh_job_find(&state,1U,0,1,1) != 1) return 14;
                make_s6(&args[1],"%1");
                if (dsh_job_find(&state,2U,args,0,0) != 0 ||
                    dsh_job_find(&state,2U,args,1,0) != -1) return 15;
                make_s6(&args[1],"41");
                if (dsh_job_find(&state,2U,args,1,0) != 1) return 16;
                make_s6(&args[1],"%3");
                if (dsh_job_find(&state,2U,args,0,0) != -1 ||
                    dsh_job_find(&state,2U,args,0,1) != 2) return 17;
                make_s6(&args[1],"%");
                if (dsh_job_find(&state,2U,args,0,0) != -2 ||
                    dsh_parse_uint(&args[1],1U,&value) != -1 ||
                    value != 012345U) return 18;
                make_s6(&args[1],"%5");
                if (dsh_job_find(&state,2U,args,0,0) != -2) return 19;
                make_s6(&args[1],"040");
                if (dsh_job_find(&state,2U,args,0,0) != 0) return 20;
                make_s6(&args[1],"327679");
                if (dsh_parse_uint(&args[1],0U,&value) || value != 327679U)
                        return 21;
                make_s6(&args[1],"327680");
                if (dsh_parse_uint(&args[1],0U,&value) != -1 ||
                    value != 327679U) return 22;
                /* Refused CONT must restore ownership AND raw mode. */
                state.interactive=state.tty_attached=1U;
                state.shell_pgrp=9U;
                expected_cont_group=41U;
                tty_test=fail_cont=1U;
                if (dsh_wait_job_slot(&state,1U,1) != 1 ||
                    tty_step != 5U || dsh_job_state(state.jobs[1]) !=
                    DSH_JOB_STOPPED) return 23;
                tty_test=0U;
                for (i=0U;i<3U;++i) dsh_job_release(&state,i);
                if (live) return 24;
        }
        /* 8 stages need 15 nodes. The bounded AST cannot contain nine
         * valid stages; check the collector's limit and output guard. */
        {
                struct dsh_node nodes[17];
                unsigned int stages[DSH_PIPE_MAX_STAGES+1U], count;
                for (i=0U;i<17U;++i) {
                        dsh_node_clear(&nodes[i],i%2U ? DSH_N_PIPE : DSH_N_SIMPLE);
                }
                /* left-deep tree: 0 ! 2, then ! 4, ... */
                for (i=1U;i<=15U;i+=2U) {
                        nodes[i].child[DSH_CHILD_LEFT]=i==1U ? 0U : i-2U;
                        nodes[i].child[DSH_CHILD_RIGHT]=i+1U;
                }
                stages[DSH_PIPE_MAX_STAGES]=012345U;
                count=0U;
                if (dsh_pipeline_collect(nodes,13U,stages,&count) ||
                    count!=8U) return 25;
                for(i=0U;i<count;++i) if(stages[i]!=2U*i) return 26;
                count=0U;
                if (!dsh_pipeline_collect(nodes,15U,stages,&count) ||
                    count!=8U || stages[DSH_PIPE_MAX_STAGES]!=012345U)
                        return 27;
        }
        puts("DSH selection, refused CONT TTY restore, pipeline bound: PASS");
        return 0;
}
