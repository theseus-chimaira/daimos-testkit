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
static unsigned int fd_calls, fail_fd_call, close_calls;
static int streams[2], saved[2];
static char message[128];
static unsigned int message_len;
int dsys_procctl(unsigned int op, unsigned int arg)
{
        if(op!=SYS_PROCCTL_EVENT_PGRP || arg!=SYS_EVENT_ARG(expected_group,SYS_EVENT_TERM)) abort();
        ++term_calls; return 0;
}
int dsys_wait(unsigned int select,kword_t *status,unsigned int flags)
{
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
        return 0;
}
