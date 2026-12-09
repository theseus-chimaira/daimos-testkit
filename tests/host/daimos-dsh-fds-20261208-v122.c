/* Exercise the actual executor FD helpers. The model implements the native
 * FILE lowest-free allocation and DUP2's fail-closed replacement contract. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "dsh_exec.c"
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
        puts("DSH FD ownership: 8 standard-stream patterns, open/pipe/map/rollback, refusal and full table PASS");return 0;
}
