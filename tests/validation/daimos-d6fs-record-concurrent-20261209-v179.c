/* Independent O_APPEND opens in two live processes.  A separate gate per
 * writer and shared acknowledgement pipe force both writers to finish each
 * round before either may start the next.  The order within a round is free.
 * All 31 words are checked, not just record headers or the final EOF. */
#include "u.h"
#define ROUNDS 32U
#define WORDS 31U
static kword_t path[U_PATH_WORDS], self[U_PATH_WORDS], block[40], data[WORDS];
static int fail(unsigned int n)
{
        (void)u_puts(1,"RECORD CONCURRENT FAIL ");
        (void)u_put_uint(1,n);(void)u_crlf(1);return 1;
}
static kword_t value(unsigned int id,unsigned int seq,unsigned int i)
{
        return 0123000000000UL | ((kword_t)id<<24U) | ((kword_t)seq<<12U) | i;
}
static void fill(unsigned int id,unsigned int seq)
{
        unsigned int i;
        for(i=0;i<WORDS;++i) data[i]=value(id,seq,i);
}
static unsigned int record(unsigned int pos,const kword_t *p)
{
        unsigned int i,n=1U+((unsigned int)p[0]+5U)/6U;
        for(i=0;i<n;++i) block[pos+i]=p[i];
        return pos+n;
}
static int launch(int rd,int wr,const char *mode)
{
        struct sys_run_v2 *r=(struct sys_run_v2 *)block;
        kword_t arg[3];unsigned int pos=SYS_RUN_V2_FIXED_WORDS;
        pos=record(pos,self);(void)u_s6_pack(arg,3,"REC179W");pos=record(pos,arg);
        (void)u_s6_pack(arg,3,mode);pos=record(pos,arg);
        block[pos++]=SYS_RUN_FD_MAP(0,rd);
        block[pos++]=SYS_RUN_FD_MAP(1,wr);
        r->version_words=SYS_RUN_HEADER(SYS_RUN_VERSION_2,pos);
        r->flags=0;r->pgrp=0;r->argc=2;r->envc=0;r->fdmap_count=2;
        return dsys_run(r);
}
static int pipe_pair(int *rd,int *wr)
{
        kword_t p=dsys_pipe();if(p==(kword_t)-1) return -1;
        *rd=(int)(p>>18U);*wr=(int)(p&0777777UL);return 0;
}
static int waitexit(int pid)
{
        kword_t status;int rc;
        do {rc=dsys_wait((unsigned int)pid,&status,0);if(rc!=pid) return -1;}
        while(SYS_WAIT_STATUS_KIND(status)!=SYS_WAIT_EXITED);
        return SYS_WAIT_STATUS_VALUE(status)==0U?0:-1;
}
static int writer(unsigned int id)
{
        int fd;unsigned int seq;kword_t x,where;
        fd=dsys_open(path,SYS_O_WRONLY|SYS_O_APPEND);
        if(fd<0) return 11;
        x=id;if(dsys_write_words(1,&x,1U)!=1) return 12;
        for(seq=0;seq<ROUNDS;++seq) {
                if(dsys_read_words(0,&x,1U)!=1 || x!=seq) return 13;
                if(dsys_seek(fd,0UL,SYS_SEEK_SET)!=0UL) return 14;
                fill(id,seq);
                if(dsys_write_words(fd,data,SYS_WRITE_RECORD_APPEND|WORDS)!=WORDS) return 15;
                where=dsys_seek(fd,0UL,SYS_SEEK_CUR);
                if(where!=(kword_t)(4U+2U*seq+1U)*WORDS &&
                   where!=(kword_t)(4U+2U*seq+2U)*WORDS) return 16;
                x=((kword_t)id<<18U)|seq;
                if(dsys_write_words(1,&x,1U)!=1) return 17;
        }
        return dsys_close(fd)?18:0;
}
int main(int argc,kword_t **argv)
{
        int ar,aw,br,bw,rr,rw,a,b,fd,j;
        unsigned int seq,id,i,mask;
        kword_t x;
        struct sys_meminfo before,after;
        if(u_s6_pack(path,U_PATH_WORDS,"/CONFIG/REC179DATA") ||
           u_s6_pack(self,U_PATH_WORDS,"/CONFIG/REC179W")) return 90;
        if(argc==2) {
                if(u_s6_eq(argv[1],"A")) return writer(1U);
                if(u_s6_eq(argv[1],"B")) return writer(2U);
                return 91;
        }
        if(dsys_meminfo(&before)) return fail(1);
        fd=dsys_open(path,SYS_O_WRONLY|SYS_O_CREAT|SYS_O_TRUNC);
        if(fd<0) return fail(2);
        for(seq=0;seq<4U;++seq) {
                fill(0U,seq);
                if(dsys_write_words(fd,data,WORDS)!=WORDS) return fail(3);
        }
        if(dsys_close(fd) || pipe_pair(&ar,&aw) || pipe_pair(&br,&bw) || pipe_pair(&rr,&rw)) return fail(4);
        a=launch(ar,rw,"A");b=launch(br,rw,"B");
        if(a<0 || b<0 || a==b || dsys_close(ar) || dsys_close(br) || dsys_close(rw)) return fail(5);
        mask=0;
        for(j=0;j<2;++j) {
                if(dsys_read_words(rr,&x,1U)!=1 || x<1UL || x>2UL) return fail(6);
                mask|=1U<<(unsigned int)x;
        }
        if(mask!=6U) return fail(7);
        for(seq=0;seq<ROUNDS;++seq) {
                x=seq;
                if(dsys_write_words(aw,&x,1U)!=1 || dsys_write_words(bw,&x,1U)!=1) return fail(8);
                mask=0;
                for(j=0;j<2;++j) {
                        if(dsys_read_words(rr,&x,1U)!=1 || (x&0777777UL)!=seq) return fail(9);
                        id=(unsigned int)(x>>18U);
                        if(id<1U || id>2U) return fail(10);
                        mask|=1U<<id;
                }
                if(mask!=6U) return fail(11);
        }
        if(dsys_close(aw) || dsys_close(bw) || dsys_close(rr) || waitexit(a) || waitexit(b)) return fail(12);
        fd=dsys_open(path,SYS_O_RDONLY);if(fd<0) return fail(13);
        for(seq=0;seq<4U;++seq) {
                if(dsys_read_words(fd,data,WORDS)!=WORDS) return fail(14);
                for(i=0;i<WORDS;++i) if(data[i]!=value(0U,seq,i)) return fail(15);
        }
        for(seq=0;seq<ROUNDS;++seq) {
                mask=0;
                for(j=0;j<2;++j) {
                        if(dsys_read_words(fd,data,WORDS)!=WORDS) return fail(16);
                        id=(unsigned int)((data[0]>>24U)&3UL);
                        if(id<1U || id>2U) return fail(17);
                        for(i=0;i<WORDS;++i) if(data[i]!=value(id,seq,i)) return fail(18);
                        mask|=1U<<id;
                }
                if(mask!=6U) return fail(19);
        }
        if(dsys_read_words(fd,data,1U)!=0 || dsys_close(fd)) return fail(20);
        if(dsys_unlink(path) || dsys_meminfo(&after) || after.process_slots_used!=before.process_slots_used ||
           after.file_slots_used!=before.file_slots_used) return fail(21);
        (void)u_puts(1,"RECORD CONCURRENT PASS");(void)u_crlf(1);return 0;
}
