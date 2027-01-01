/* Exercise the actual executor FD helpers. The model implements the native
 * FILE lowest-free allocation and DUP2's fail-closed replacement contract. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "dsh_exec.c"
int u_text_sink_flush(void) { return 0; }
union dsh_transient dsh_transient;
int u_puts(int fd,const char *s) { (void)fd;(void)s;return 0; }
int u_crlf(int fd) { (void)fd;return 0; }
/* These inherited cases do not install a here-document. */
int u_write_words_all(int fd,const kword_t *p,unsigned int n)
{ (void)fd;(void)p;(void)n;abort(); }

static int files[16], close_refuse=-1, replace_refuse=-1;
static struct dsh_state state;
static int alloc(int identity)
{
        int i;
        for (i=0;i<16;++i) if (!files[i]) { files[i]=identity; return i; }
        return -1;
}
int dsys_open(kword_t *p,unsigned int f) { (void)p;(void)f;return alloc(90); }
int dsys_dup(int fd) { return files[fd] ? alloc(files[fd]) : -1; }
int dsys_close(int fd)
{
        if (fd==close_refuse || !files[fd]) return -1;
        files[fd]=0;return 0;
}
int dsys_dup2(int fd,int target)
{
        if (!files[fd]) return -1;
        if (fd==target) return target;
        if (target==replace_refuse || (files[target] && dsys_close(target))) return -1;
        files[target]=files[fd];return target;
}
kword_t dsys_pipe(void)
{
        int r=alloc(91),w;
        if(r<0)return (kword_t)-1;
        w=alloc(92);
        if(w<0){files[r]=0;return (kword_t)-1;}
        return ((kword_t)r<<18U)|(kword_t)w;
}
static void reset(unsigned int mask)
{
        int i;
        memset(&state,0,sizeof(state));memset(files,0,sizeof(files));
        dsh_owned_fds=0;close_refuse=replace_refuse=-1;
        for(i=0;i<3;++i)if(mask&(1U<<i))files[i]=i+1;
        files[7]=77; /* inherited nonstandard FD */
}
static int same_standard(unsigned int mask)
{
        int i;
        for(i=0;i<3;++i)if(files[i]!=((mask&(1U<<i))?i+1:0))return 0;
        return files[7]==77;
}
static int dsh_builtin_fds(int in,int out,int *a,int *b)
{
        int saved[3],rc=dsh_open_node_fds(0U,0,in,out,saved);
        *a=rc<0?-1:saved[0];
        *b=rc<0?-1:saved[1];
        return rc<0?-1:0;
}
static void dsh_builtin_fds_restore(int a,int b)
{
        int saved[3]={a,b,-1};
        dsh_redirect_restore(saved);
}
/* Reuse the V229 worker launch/refusal model at the actual capture
 * and background-group boundaries. Pipe I/O and WAIT are synchronous
 * host fixtures; the guest scheduler and blocking EOF are not modeled. */
static int worker_run_result,worker_fail,worker_mode;
static int worker_r,worker_w,worker_runs,worker_reads,worker_writes;
static int worker_waits,worker_cancels;
static unsigned int worker_mask;
static kword_t group_body[4]={
        4U | ((kword_t)DSH_T_WORD<<DSH_RECORD_TYPE_SHIFT),
        0454346570000UL,
        DSH_N_SIMPLE | (3UL<<5U) | (1UL<<15U) | (1UL<<20U),
        DSH_N_GROUP | (4UL<<5U) | (2UL<<15U)
};

int dsys_run(struct sys_run *req)
{
        kword_t *p=(kword_t *)req;
        unsigned int i,fd,seen=0U,n=(unsigned int)(p[0]&0777777UL);
        unsigned int maps=(unsigned int)p[3];
        if(p!=dsh_run_block || n>DSH_RUN_LOCAL_WORDS || maps>3U)
                abort();
        if(p[1]!=(SYS_RUN_PGRP_NEW | (worker_mode?0U:SYS_RUN_SCOPED)))
                abort();
        for(i=n-maps;i<n;++i) {
                unsigned int got=0U;
                for(fd=0;fd<3U;++fd) {
                        unsigned int src=fd;
                        if(!worker_mode && fd==0U)src=(unsigned int)worker_r;
                        if(worker_mode && fd==1U)src=(unsigned int)worker_w;
                        if(p[i]==SYS_RUN_FD_MAP(fd,src)) {
                                if(seen&(1U<<fd))abort();
                                seen|=1U<<fd;
                                got=1U;
                        }
                }
                if(!got)abort();
        }
        if(seen!=(worker_mask|(worker_mode?2U:1U)))abort();
        if(!same_standard(worker_mask) || files[worker_r]!=91 ||
            files[worker_w]!=92)abort();
        ++worker_runs;
        /* Inject refusal only after RUN, not while relocating a
         * low-numbered private descriptor. */
        if(worker_fail==2)close_refuse=worker_mode?worker_w:worker_r;
        if(worker_fail==3)close_refuse=worker_mode?worker_r:worker_w;
        return worker_run_result;
}
int dsys_exec(struct sys_exec_args *req) { (void)req;abort(); }
int dsys_stat(kword_t *path,struct vfs_stat *st)
{ (void)path;(void)st;return -1; }
kword_t *dsh_heap_alloc(unsigned int n) { (void)n;abort(); }
void dsh_heap_free(kword_t *p) { (void)p;abort(); }

int u_text_getpacked_fd(int fd,kword_t *p,unsigned int n)
{
        if(!worker_mode || fd!=worker_r || !n || files[fd]!=91 ||
            worker_waits)abort();
        ++worker_reads;
        /* A retained writer cannot be modeled as a successful EOF.
         * Surface an I/O error instead; do not pretend to test blocking. */
        if(files[worker_w])return U_TEXT_ERROR;
        if(worker_reads==1) {
                p[0]=0575300000000UL; /* OK */
                return 2;
        }
        return U_TEXT_EOF;
}
int dsys_write_words(int fd,kword_t *p,unsigned int n)
{
        if(worker_mode || fd!=worker_w || files[fd]!=92 ||
            worker_waits || !(n&SYS_WRITE_PIPE_NOEVENT))abort();
        n&=~SYS_WRITE_PIPE_NOEVENT;
        ++worker_writes;
        if(worker_fail==4)return -1;
        if(worker_writes==1) {
                if(n!=1U || *p!=((0137UL<<18U)|3U))abort();
        } else if(worker_writes==2) {
                if(n!=3U || memcmp(p,group_body,3U*sizeof(kword_t)))abort();
        } else abort();
        return (int)n;
}
int dsys_read_words(int fd,kword_t *p,unsigned int n)
{ (void)fd;(void)p;(void)n;abort(); }
int dsys_wait(unsigned int pid,kword_t *status,unsigned int flags)
{
        if(pid!=23U || flags || worker_waits || worker_run_result!=23)
                abort();
        if(!worker_mode && worker_fail==4 && worker_cancels!=1)abort();
        ++worker_waits;
        *status=SYS_WAIT_STATUS(SYS_WAIT_EXITED,0U);
        return (int)pid;
}
int dsys_procctl(unsigned int op,unsigned int arg)
{
        if(op!=SYS_PROCCTL_SCOPE_CANCEL || arg!=23U || worker_mode ||
            worker_fail!=4 || worker_waits)abort();
        ++worker_cancels;
        return 0;
}
int dsys_sleep(unsigned int ticks) { (void)ticks;abort(); }
int u_putc(int fd,int ch) { (void)fd;(void)ch;return 0; }
int u_put_uint(int fd,kword_t v) { (void)fd;(void)v;return 0; }
int u_text_sink_attach(int fd) { (void)fd;abort(); }
int u_text_sink_detach(void) { abort(); }

static int worker_cases(void)
{
        static const kword_t cmd[]={4U,0454346570000UL};
        struct dsh_s6 out;
        unsigned int mask,tests=0U;
        int mode,fail,rc,j,expected_fd;
        kword_t pair;
        if(pf62_validate(group_body,4U))return 30;
        for(mask=0U;mask<8U;++mask)
            for(mode=0;mode<2;++mode)
                for(fail=0;fail<(mode?4:5);++fail) {
                        reset(mask);
                        pair=dsh_fd_pipe();
                        if(pair==(kword_t)-1)return 31;
                        worker_r=(int)(pair>>18U);
                        worker_w=(int)(pair&0777777UL);
                        reset(mask);
                        worker_mask=mask;worker_mode=mode;worker_fail=fail;
                        worker_run_result=fail==1?-1:23;
                        worker_runs=worker_reads=worker_writes=0;
                        worker_waits=worker_cancels=0;
                        rc=mode?dsh_capture_subst(&state,cmd,&out):
                            dsh_exec_background_group(&state,group_body+3U);
                        if(worker_runs!=1 || !same_standard(mask))return 32;
                        if(fail==1) {
                                if(rc!=DSH_NOT_FOUND || worker_reads ||
                                    worker_writes || worker_waits || state.jobs[0] ||
                                    dsh_owned_fds)return 33;
                        } else {
                                expected_fd=fail==2?(mode?worker_w:worker_r):
                                    fail==3?(mode?worker_r:worker_w):-1;
                                if(dsh_owned_fds!=(expected_fd>=0?
                                    1U<<expected_fd:0U))return 34;
                                if(mode) {
                                        if(rc!=(fail?DSH_ERROR:DSH_OK) ||
                                            worker_waits!=1 || worker_cancels ||
                                            state.jobs[0] ||
                                            worker_reads!=(fail==2?1:2))return 35;
                                        if(!fail && !dsh_s6_eq_text(&out,"OK"))return 36;
                                } else if(fail==4) {
                                        if(rc!=DSH_ERROR || state.jobs[0] ||
                                            worker_waits!=1 || worker_cancels!=1 ||
                                            worker_writes!=1)return 37;
                                } else {
                                        if(rc!=DSH_OK || worker_waits || worker_cancels ||
                                            worker_writes!=2 || !state.jobs[0] ||
                                            state.jobs[0]->progress.last_pid!=23U ||
                                            state.jobs[0]->progress.remaining!=1U)
                                                return 38;
                                }
                                /* The retained descriptor must still be
                                 * owned, not silently forgotten. */
                                close_refuse=-1;
                                if(expected_fd>=0 && dsh_fd_close(expected_fd))
                                        return 39;
                                if(dsh_owned_fds)return 40;
                        }
                        ++tests;
                }
        for(mode=0;mode<2;++mode) {
                reset(7);
                for(j=3;j<16;++j)files[j]=100+j;
                worker_runs=0;worker_mode=mode;
                rc=mode?dsh_capture_subst(&state,cmd,&out):
                    dsh_exec_background_group(&state,group_body+3U);
                if(rc!=DSH_ERROR || worker_runs || state.jobs[0] ||
                    dsh_owned_fds)return 41;
        }
        printf("Worker capture/group: %u launch/refusal/close/transfer cases and full FD tables PASS\n",tests);
        return 0;
}

int main(void)
{
        unsigned int mask; int fd,r,w,a,b,i; kword_t pair;
        for(mask=0;mask<8;++mask){
                reset(mask);fd=dsh_fd_open(0,0);
                if(fd<3 || !same_standard(mask) || dsh_owned_fds!=(1U<<fd))return 1;
                if(dsh_fd_close(fd)||dsh_owned_fds)return 2;
                pair=dsh_fd_pipe();r=(int)(pair>>18U);w=(int)(pair&0777777UL);
                if(pair==(kword_t)-1||r<3||w<3||r==w||!same_standard(mask)||files[r]!=91||files[w]!=92)return 3;
                if(dsh_fd_close(r)||dsh_fd_close(w)||dsh_owned_fds)return 4;
                files[8]=81;files[9]=82;
                if(dsh_builtin_fds(8,9,&a,&b)||files[0]!=81||files[1]!=82)return 5;
                if((mask&1U)?a<3:a!=-2)return 6;
                if((mask&2U)?b<3:b!=-2)return 7;
                dsh_builtin_fds_restore(a,b);
                if(!same_standard(mask)||dsh_owned_fds)return 8;
                replace_refuse=1;
                if(dsh_builtin_fds(8,9,&a,&b)!=-1||a!=-1||b!=-1||!same_standard(mask)||dsh_owned_fds)return 9;
        }
        reset(7);files[8]=81;files[9]=82;
        if(dsh_builtin_fds(8,9,&a,&b))return 10;
        replace_refuse=0;
        dsh_builtin_fds_restore(a,b);
        if(files[a]!=1||files[0]!=81||files[1]!=2||dsh_owned_fds!=((1U<<a)|DSH_FD_BROKEN))return 11;
        if(dsh_fd_status(&state,0)!=DSH_ERROR||!state.exit_requested||state.exit_status!=DSH_ERROR)return 12;
        reset(6);files[8]=81;
        if(dsh_builtin_fds(8,1,&a,&b)||a!=-2)return 13;
        close_refuse=0;dsh_builtin_fds_restore(a,b);
        if(!(dsh_owned_fds&DSH_FD_BROKEN)||files[0]!=81)return 14;
        reset(6);close_refuse=0;
        if(dsh_fd_open(0,0)!=-1 || files[0]!=90 || dsh_owned_fds!=(1U|DSH_FD_BROKEN)||files[3])return 15;
        reset(6);for(i=3;i<16;++i)files[i]=100+i;files[7]=77;
        if(dsh_fd_open(0,0)!=-1||!same_standard(6)||dsh_owned_fds)return 16;
        reset(7);fd=dsh_fd_open(0,0);close_refuse=fd;
        if(dsh_fd_close(fd)!=-1||dsh_owned_fds!=(1U<<fd)||files[fd]!=90)return 17;
        i=worker_cases();
        if(i)return i;
        puts("DSH FD ownership: 8 standard-stream patterns, open/pipe/map/rollback, refusal and full table PASS");return 0;
}
