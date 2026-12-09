/* Real MM/D6FS/RUN witness for opt-in FILE cursor sharing. C99. */
#include "u.h"
#define SHARE_FD SYS_DUP2_SHARE_CURSOR
#define NWRITE 24U
static kword_t path[U_PATH_WORDS], self[U_PATH_WORDS];
static kword_t block[32];
static int fail(int n)
{
        (void)u_puts(1,"CURSOR FAIL ");
        (void)u_put_uint(1,(kword_t)n);
        (void)u_crlf(1);
        return n;
}
static unsigned int record(unsigned int pos,const kword_t *p)
{
        unsigned int i,n=1U+((unsigned int)p[0]+5U)/6U;
        for(i=0U;i<n;++i) block[pos+i]=p[i];
        return pos+n;
}
static int launch(int fd,int invalid,int variant)
{
        struct sys_run_v2 *r=(struct sys_run_v2 *)block;
        kword_t arg[2];
        unsigned int pos=SYS_RUN_V2_FIXED_WORDS;
        pos=record(pos,self);
        (void)u_s6_pack(arg,2,"CURSOR");pos=record(pos,arg);
        (void)u_s6_pack(arg,2,variant?"B":"A");pos=record(pos,arg);
        block[pos++]=SYS_RUN_FD_MAP(1,fd);
        block[pos++]=SYS_RUN_FD_MAP(2,fd);
        if(invalid) block[pos++]=SYS_RUN_FD_MAP(3,15);
        r->version_words=SYS_RUN_HEADER(SYS_RUN_VERSION_2,pos);
        r->flags=SYS_RUN_PGRP_INHERIT;r->pgrp=0;
        r->argc=2;r->envc=0;r->fdmap_count=invalid?3:2;
        return dsys_run(r);
}
static int waitok(int pid)
{
        kword_t status;
        return dsys_wait((unsigned int)pid,&status,0)==pid &&
            SYS_WAIT_STATUS_KIND(status)==SYS_WAIT_EXITED &&
            SYS_WAIT_STATUS_VALUE(status)==0;
}
int main(int argc,kword_t **argv)
{
        unsigned int i,a=0,b=0;
        kword_t v,word;
        int fd,dup,ind,pid1,pid2;
        struct sys_meminfo start,end;
        if(argc==2) {
                v=u_s6_eq(argv[1],"A")?011111UL:022222UL;
                for(i=0;i<NWRITE;++i) {
                        if(dsys_write_words(1+(int)(i&1U),&v,1)!=1) return 90;
                }
                return 0;
        }
        if(u_s6_pack(path,U_PATH_WORDS,"/CONFIG/CUR144DATA") ||
            u_s6_pack(self,U_PATH_WORDS,"/CONFIG/CUR144")) return fail(1);
        if(dsys_meminfo(&start)) return fail(2);
        fd=dsys_open(path,SYS_O_RDWR|SYS_O_CREAT|SYS_O_TRUNC);
        if(fd<0) return fail(3);
        ind=dsys_dup(fd);
        if(ind<0) return fail(4);
        /* Legacy invalid descriptor 16 stays invalid; only the explicit
         * high flag is recognized, and only on self-promotion. */
        if(dsys_dup2(fd,020)>=0 || dsys_dup2(fd,SHARE_FD|020|fd)>=0 ||
            dsys_dup2(fd,SHARE_FD|ind)>=0) return fail(18);
        if(dsys_dup2(fd,fd|SHARE_FD)!=fd) return fail(5);
        dup=dsys_dup(fd);
        if(dup<0 || dsys_dup2(fd,fd|SHARE_FD)!=fd) return fail(6);
        if(dsys_seek(dup,0123,0)!=0123 || dsys_seek(fd,0,1)!=0123 ||
            dsys_seek(ind,0,1)!=0 || dsys_seek(fd,0,0)!=0) return fail(7);
        /* Unpublished child maps must not acquire permanent cursor refs. */
        for(i=0;i<4;++i) if(launch(fd,1,0)>=0) return fail(8);
        pid1=launch(fd,0,0);pid2=launch(dup,0,1);
        if(pid1<0 || pid2<0) return fail(9);
        if(!waitok(pid1) || !waitok(pid2)) return fail(10);
        if(dsys_seek(fd,0,1)!=2U*NWRITE || dsys_seek(dup,0,1)!=2U*NWRITE ||
            dsys_seek(ind,0,1)!=0) return fail(11);
        if(dsys_seek(fd,0,0)!=0) return fail(12);
        for(i=0;i<2U*NWRITE;++i) {
                if(dsys_read_words((i&1U)?fd:dup,&word,1)!=1) return fail(13);
                if(word==011111UL) ++a;
                else if(word==022222UL) ++b;
                else return fail(14);
        }
        if(a!=NWRITE || b!=NWRITE || dsys_read_words(fd,&word,1)!=0) return fail(15);
        if(dsys_close(fd) || dsys_seek(dup,0,1)!=2U*NWRITE ||
            dsys_close(dup) || dsys_close(ind)) return fail(16);
        /* More promotions than the physical MM descriptor-table ceiling.
         * Repeated open/promote/dup/close must recycle the actual extent. */
        for(i=0;i<160U;++i) {
                fd=dsys_open(path,SYS_O_RDWR);
                if(fd<0 || dsys_dup2(fd,fd|SHARE_FD)!=fd) return fail(19);
                dup=dsys_dup(fd);
                if(dup<0 || dsys_close(fd) || dsys_close(dup)) return fail(20);
        }
        if(dsys_unlink(path)) return fail(21);
        if(dsys_meminfo(&end) || start.file_slots_used!=end.file_slots_used ||
            start.process_slots_used!=end.process_slots_used) return fail(17);
        (void)u_puts(1,"CURSOR PASS");(void)u_crlf(1);
        return 0;
}
