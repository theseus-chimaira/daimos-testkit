/* Exercise the actual executor FD helpers. The model implements the native
 * FILE lowest-free allocation and DUP2's fail-closed replacement contract. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "dsh_exec.c"
int u_text_sink_flush(void) { return 0; }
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
        *a=rc?-1:saved[0];
        *b=rc?-1:saved[1];
        return rc;
}
static void dsh_builtin_fds_restore(int a,int b)
{
        int saved[3]={a,b,-1};
        dsh_redirect_restore(saved);
}
union dsh_transient_v43 dsh_transient_v43;
static int run_result=23,run_in,run_out,run_calls;
int dsys_run(struct sys_run_v2 *r)
{
        kword_t *p=(kword_t *)r;
        unsigned int i,n=(unsigned int)(p[0]&0777777UL),maps=(unsigned int)p[3];
        run_in=run_out=-1;
        for(i=n-maps;i<n;++i) {
                unsigned int fd;
                for(fd=0;fd<16;++fd) {
                        if(p[i]==SYS_RUN_FD_MAP(0,fd)) run_in=(int)fd;
                        if(p[i]==SYS_RUN_FD_MAP(1,fd)) run_out=(int)fd;
                }
        }
        ++run_calls;
        return run_result;
}
int dsys_exec(struct sys_exec_v1 *r) { (void)r; abort(); }
int dsys_stat(kword_t *p,struct vfs_stat *st) { (void)p;(void)st;return -1; }
kword_t *dsh_heap_alloc(unsigned int n) { (void)n;abort(); }
void dsh_heap_free(kword_t *p) { (void)p;abort(); }
void u_s6_slice(kword_t *dst,const kword_t *src,unsigned int first,unsigned int count)
{ (void)dst;(void)src;(void)first;(void)count;abort(); }
int u_puts(int fd,const char *s) { (void)fd;(void)s;return 0; }
int u_crlf(int fd) { (void)fd;return 0; }
int u_write_words_all(int fd,const kword_t *p,unsigned int n)
{ (void)fd;(void)p;(void)n;abort(); }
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
        {
                int mode,fail,fd,pid,expected_drop,j,oldcalls;
                kword_t cmd[2]={4U,0454346570000UL};
                for(mask=0;mask<8;++mask)
                    for(mode=0;mode<2;++mode)
                        for(fail=0;fail<3;++fail) {
                                reset(mask);
                                /* Probe allocation to find the native private endpoints. */
                                pair=dsh_fd_pipe();
                                r=(int)(pair>>18U);w=(int)(pair&0777777UL);
                                reset(mask);
                                expected_drop=mode?w:r;
                                run_result=fail==1?-1:23;
                                if(fail==2) close_refuse=expected_drop;
                                fd=pid=-99;oldcalls=run_calls;
                                i=dsh_worker_pipe_v229(&state,mode?cmd:0,&fd,&pid);
                                if(run_calls!=oldcalls+1 || !same_standard(mask)) return 18;
                                if(mode?run_out!=w:run_in!=r) return 19;
                                if(fail==1) {
                                        if(i==0 || fd!=-99 || pid!=-99 || dsh_owned_fds)
                                                return 20;
                                } else {
                                        j=mode?r:w;
                                        if(i || pid!=23 || fd!=j ||
                                            dsh_owned_fds!=((1U<<j)|
                                            (fail==2?(1U<<expected_drop):0U)))
                                                return 21;
                                        close_refuse=-1;
                                        if(fail==2 && dsh_fd_close(expected_drop)) return 22;
                                        if(dsh_fd_close(fd)||dsh_owned_fds) return 23;
                                }
                        }
                reset(7);
                for(j=3;j<16;++j) files[j]=100+j;
                oldcalls=run_calls;fd=pid=-99;
                if(dsh_worker_pipe_v229(&state,cmd,&fd,&pid)!=DSH_ERROR ||
                    run_calls!=oldcalls || fd!=-99 || pid!=-99 || dsh_owned_fds)
                        return 24;
                dsh_fd_release_v229(-1);
                puts("V229: 48 worker pipe success/refusal cases and full table PASS");
        }
        puts("DSH FD ownership: 8 standard-stream patterns, open/pipe/map/rollback, refusal and full table PASS");return 0;
}
