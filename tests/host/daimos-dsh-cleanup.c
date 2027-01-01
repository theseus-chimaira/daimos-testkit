/* Exercise production alias expansion and numbered job slots, with
 * allocation accounting and explicit failure injection. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "dsh_exec.c"

static unsigned int live, allocated, fail_alloc, attempts;
union dsh_transient dsh_transient;

kword_t *dsh_heap_alloc(unsigned int words)
{
        kword_t *p;
        ++attempts;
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
static unsigned int cancel_calls, wait_calls, expected_group, expected_waits;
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
        if(op!=SYS_PROCCTL_SCOPE_CANCEL || cancel_calls>=expected_waits ||
            arg!=expected_group+cancel_calls) abort();
        ++cancel_calls; return 0;
}
int dsys_wait(unsigned int select,kword_t *status,unsigned int flags)
{
        if (tty_test) {
                if (select != (SYS_WAIT_PGRP_FLAG | expected_cont_group) ||
                    flags != SYS_WAIT_NOHANG)
                        abort();
                return 0;
        }
        if(select!=expected_group+wait_calls || flags || wait_calls>=expected_waits) abort();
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

int dsys_sleep(unsigned int ticks) { (void)ticks; abort(); }
int u_text_sink_attach(int fd) { (void)fd; abort(); }
int u_text_sink_detach(void) { abort(); }
int u_text_sink_flush(void) { return 0; }
int dsys_open(kword_t *p,unsigned int f) { (void)p; (void)f; abort(); }
kword_t dsys_pipe(void) { abort(); }
int u_write_words_all(int fd,const kword_t *p,unsigned int n)
{ (void)fd; (void)p; (void)n; abort(); }

static int store_job(unsigned int pid,unsigned int state_value,
    const kword_t *label)
{
        struct dsh_job_progress progress;
        progress.pgrp=progress.last_pid=pid;
        progress.remaining=state_value==DSH_JOB_DONE?0U:1U;
        progress.meta=0;
        dsh_job_set_state(&progress,state_value);
        dsh_job_set_tty(&progress,DSH_JOB_TTY_NONE);
        return dsh_job_store(&state,&progress,label);
}

static void counted(kword_t *record,const char *str)
{
        struct dsh_s6 text;
        if(make_s6(&text,str) || dsh_s6_pack(&text,record,DSH_REC_WORDS)) abort();
}

int main(void)
{
        kword_t label[DSH_REC_WORDS],arg[DSH_REC_WORDS];
        kword_t *args[2]={0,arg};
        unsigned int i,value=012345U;
        int pids[3],restore[3];

        counted(label,"GROUP");
        for(i=0U;i<DSH_MAX_JOBS;++i) {
                pids[0]=(int)(10U+i);
                message_len=0;
                if(!dsh_job_admit(&state) ||
                    dsh_publish_background(&state,10U+i,pids,1U,label) ||
                    state.jobs[i]->progress.pgrp!=10U+i || message[0]!='%' ||
                    message[1]!=(char)('1'+i) || cancel_calls || wait_calls) return 1;
        }
        message_len=0;
        if(dsh_job_admit(&state) || strcmp(message,"DSH: JOB TABLE FULL\n")) return 2;
        expected_group=20U;expected_waits=3U;message_len=0;
        for(i=0U;i<3U;++i) pids[i]=(int)(20U+i);
        if(dsh_publish_background(&state,20U,pids,3U,label)!=DSH_ERROR ||
            cancel_calls!=3U || wait_calls!=3U ||
            strcmp(message,"DSH: JOB TABLE FULL\n")) return 2;
        for(i=0U;i<DSH_MAX_JOBS;++i) dsh_job_release(&state,i);
        /* Resident publication cannot fail due to heap refusal. */
        fail_alloc=1U;pids[0]=30;message_len=0;
        if(dsh_publish_background(&state,30U,pids,1U,label) ||
            state.jobs[0]->progress.pgrp!=30U || attempts || live ||
            cancel_calls!=3U || wait_calls!=3U) return 3;
        dsh_job_release(&state,0U);
        for(i=0U;i<=4U;++i) {
                streams[0]=0;streams[1]=1;fd_calls=close_calls=0;fail_fd_call=i;
                dsh_pipe_mask=4U;
                if(i==0U) {
                        if(dsh_open_node_fds(0U,0,7,8,restore)!=4 ||
                            streams[0]!=7 || streams[1]!=8 || dsh_pipe_mask!=7U) return 4;
                        dsh_redirect_restore(restore);
                        dsh_pipe_mask=4U;
                        if(close_calls!=2U) return 5;
                } else if(dsh_open_node_fds(0U,0,7,8,restore)!=-1 ||
                    close_calls!=i/2U) return 6;
                if(streams[0]!=0 || streams[1]!=1 || dsh_owned_fds ||
                    dsh_pipe_mask!=4U) return 7;
        }
        dsh_pipe_mask=0;
        puts("DSH group publication, exact rollback and FD rollback: PASS");
        fail_alloc=0;
        if(store_job(40U,DSH_JOB_STOPPED,label)!=0 ||
            store_job(41U,DSH_JOB_STOPPED,label)!=1) return 8;
        dsh_job_release(&state,0U);
        if(store_job(42U,DSH_JOB_STOPPED,label)!=0) return 9;
        expected_cont_group=42U;
        if(dsh_builtin_job_control(&state,1U,0,DSH_BI_BG) || cont_calls!=1U ||
            dsh_job_state(&state.jobs[0]->progress)!=DSH_JOB_RUNNING ||
            dsh_job_state(&state.jobs[1]->progress)!=DSH_JOB_STOPPED) return 10;
        expected_cont_group=41U;
        if(dsh_builtin_job_control(&state,1U,0,DSH_BI_BG) || cont_calls!=2U ||
            dsh_job_state(&state.jobs[1]->progress)!=DSH_JOB_RUNNING ||
            dsh_builtin_job_control(&state,1U,0,DSH_BI_BG)!=1 || cont_calls!=2U) return 11;
        dsh_job_release(&state,0U);dsh_job_release(&state,1U);
        if(live) return 12;
        puts("DSH default BG recency and stable slots: PASS");
        /* Two resident slots; exercise DONE separately, not by exceeding
         * the current two-job admission bound. */
        if(store_job(40U,DSH_JOB_RUNNING,label)!=0 ||
            store_job(41U,DSH_JOB_STOPPED,label)!=1) return 13;
        if(dsh_job_find(&state,1U,0,0,0)!=1 ||
            dsh_job_find(&state,1U,0,1,1)!=1) return 14;
        counted(arg,"%1");
        if(dsh_job_find(&state,2U,args,0,0)!=0 ||
            dsh_job_find(&state,2U,args,1,0)!=-1) return 15;
        counted(arg,"41");
        if(dsh_job_find(&state,2U,args,1,0)!=1) return 16;
        dsh_job_release(&state,0U);
        if(store_job(42U,DSH_JOB_DONE,label)!=0 ||
            dsh_job_find(&state,1U,0,0,0)!=1 ||
            dsh_job_find(&state,1U,0,0,1)!=0 ||
            dsh_job_find(&state,1U,0,1,1)!=1) return 17;
        counted(arg,"%1");
        if(dsh_job_find(&state,2U,args,0,0)!=-1 ||
            dsh_job_find(&state,2U,args,0,1)!=0) return 17;
        counted(arg,"%");
        if(dsh_job_find(&state,2U,args,0,0)!=-2 ||
            dsh_parse_uint(arg,1U,&value)!=-1 || value!=012345U) return 18;
        counted(arg,"%3");
        if(dsh_job_find(&state,2U,args,0,0)!=-2) return 19;
        counted(arg,"%5");
        if(dsh_job_find(&state,2U,args,0,0)!=-2) return 19;
        dsh_job_release(&state,0U);
        if(store_job(40U,DSH_JOB_RUNNING,label)!=0) return 20;
        counted(arg,"040");
        if(dsh_job_find(&state,2U,args,0,0)!=0) return 20;
        counted(arg,"327679");
        if(dsh_parse_uint(arg,0U,&value) || value!=327679U) return 21;
        counted(arg,"327680");
        if(dsh_parse_uint(arg,0U,&value)!=-1 || value!=327679U) return 22;
        state.interactive=state.tty_attached=1U;
        state.shell_pgrp=9U;expected_cont_group=41U;tty_test=fail_cont=1U;
        if(dsh_wait_job_slot(&state,1U,1)!=1 || tty_step!=5U ||
            dsh_job_state(&state.jobs[1]->progress)!=DSH_JOB_STOPPED) return 23;
        tty_test=0;
        for(i=0U;i<DSH_MAX_JOBS;++i) dsh_job_release(&state,i);
        if(live) return 24;
        /* Eight stages fit the postfix node budget; the ninth must not
         * overwrite the guarded output slot, even on direct collection. */
        {
                kword_t nodes[4U*(DSH_PIPE_MAX_STAGES+1U)];
                kword_t *roots[DSH_PIPE_MAX_STAGES+1U];
                const kword_t *stages[DSH_PIPE_MAX_STAGES+1U];
                unsigned int count,n=0;
                for(i=0U;i<=DSH_PIPE_MAX_STAGES;++i) {
                        nodes[n++]=1UL|((kword_t)DSH_T_WORD<<DSH_RECORD_TYPE_SHIFT);
                        nodes[n++]=041UL<<30U;
                        roots[i]=nodes+n;
                        nodes[n++]=DSH_N_SIMPLE|(3UL<<5U)|(1UL<<15U)|(1UL<<20U);
                        if(i) {
                                nodes[n]=DSH_N_PIPE|((kword_t)(n+1U)<<5U)|
                                    ((kword_t)(2U*i+1U)<<15U);
                                ++n;
                        }
                        if(i+1U==DSH_PIPE_MAX_STAGES) {
                                count=0;stages[DSH_PIPE_MAX_STAGES]=0;
                                if(dsh_pipeline_collect(nodes+n-1U,stages,&count) ||
                                    count!=DSH_PIPE_MAX_STAGES) return 25;
                                for(unsigned int j=0;j<count;++j)
                                        if(stages[j]!=roots[j]) return 26;
                        }
                }
                count=0;
                if(!dsh_pipeline_collect(nodes+n-1U,stages,&count) ||
                    count!=DSH_PIPE_MAX_STAGES || stages[DSH_PIPE_MAX_STAGES]) return 27;
        }
        puts("DSH selection, refused CONT TTY restore, pipeline bound: PASS");
        return 0;
}
