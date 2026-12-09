/* Native opt-in control write. Ordinary broken pipe stays fatal. */
#include "u.h"
#define FLAG SYS_WRITE_PIPE_NOEVENT
static kword_t self[U_PATH_WORDS], block[32], data[12];
static int pipe_pair(int *rd,int *wr)
{
        kword_t p=dsys_pipe();
        if(p==(kword_t)-1) return -1;
        *rd=(int)(p>>18U);*wr=(int)(p&0777777UL);return 0;
}
static int fail(int n)
{
        (void)u_puts(1,"NOEVENT FAIL ");(void)u_put_uint(1,(kword_t)n);(void)u_crlf(1);return n;
}
static unsigned int record(unsigned int pos,const kword_t *p)
{
        unsigned int i,n=1U+((unsigned int)p[0]+5U)/6U;
        for(i=0;i<n;++i) block[pos+i]=p[i];return pos+n;
}
static int launch(int fd,const char *mode)
{
        struct sys_run_v2 *r=(struct sys_run_v2 *)block;
        kword_t arg[3];unsigned int pos=SYS_RUN_V2_FIXED_WORDS;
        pos=record(pos,self);(void)u_s6_pack(arg,3,"V149");pos=record(pos,arg);
        (void)u_s6_pack(arg,3,mode);pos=record(pos,arg);
        block[pos++]=SYS_RUN_FD_MAP(1,fd);
        r->version_words=SYS_RUN_HEADER(SYS_RUN_VERSION_2,pos);
        r->flags=SYS_RUN_PGRP_INHERIT;r->pgrp=0;r->argc=2;r->envc=0;r->fdmap_count=1;
        return dsys_run(r);
}
int main(int argc,kword_t **argv)
{
        int rd,wr,pid,n,i;
        kword_t status,x=012345670123UL;
        if(argc==2) {
                if(u_s6_eq(argv[1],"FATAL")) {
                        (void)dsys_write_words(1,&x,1U);return 99;
                }
                if(u_s6_eq(argv[1],"WAIT")) {
                        return dsys_write_words(1,&x,FLAG|1U)==-1?0:98;
                }
                return 97;
        }
        if(u_s6_pack(self,U_PATH_WORDS,"/CONFIG/V149W")) return fail(1);
        if(pipe_pair(&rd,&wr)) return fail(2);
        for(i=0;i<12;++i) data[i]=012345670000UL+(kword_t)i;
        if(dsys_write_words(wr,data,FLAG|12U)!=8) return fail(3);
        for(i=0;i<8;++i) if(dsys_read_words(rd,&x,1)!=1 || x!=data[i]) return fail(4);
        if(dsys_write_words(wr,data,FLAG|3U)!=3) return fail(5);
        for(i=0;i<3;++i) if(dsys_read_words(rd,&x,1)!=1 || x!=data[i]) return fail(6);
        if(dsys_write_words(wr,data,FLAG)!=-1 || dsys_write_words(wr,data,(FLAG<<1U)|1U)!=-1 ||
            dsys_write_words(1,data,FLAG|1U)!=-1 || dsys_write_words(rd,data,FLAG|1U)!=-1) return fail(7);
        if(dsys_close(rd) || dsys_write_words(wr,data,FLAG|1U)!=-1) return fail(8);
        pid=launch(wr,"FATAL");if(pid<0 || dsys_wait((unsigned int)pid,&status,0)!=pid ||
            SYS_WAIT_STATUS_KIND(status)!=SYS_WAIT_EXITED ||
            SYS_WAIT_STATUS_VALUE(status)!=(SYS_WAIT_EVENT_FLAG|SYS_EVENT_PIPE)) return fail(9);
        if(dsys_close(wr) || pipe_pair(&rd,&wr)) return fail(10);
        if(dsys_write_words(wr,data,8U)!=8) return fail(11);
        pid=launch(wr,"WAIT");if(pid<0) return fail(12);
        (void)dsys_sleep(20U); /* child blocks on the full pipe */
        n=dsys_wait((unsigned int)pid,&status,SYS_WAIT_NOHANG);
        if(n!=0 || dsys_close(rd) || dsys_close(wr)) return fail(13);
        if(dsys_wait((unsigned int)pid,&status,0)!=pid ||
            SYS_WAIT_STATUS_KIND(status)!=SYS_WAIT_EXITED || SYS_WAIT_STATUS_VALUE(status)!=0) return fail(14);
        (void)u_puts(1,"NOEVENT PASS");(void)u_crlf(1);return 0;
}
