/* Native structured lifetime witness. No test hooks in the kernel. */
#include "u.h"
static kword_t self[U_PATH_WORDS],block[32];
/* Concurrent large images may not fit in the 96K full profile. */
static volatile kword_t pressure[020000];
static unsigned int swapped;
static int
process_leaf_path_v74(unsigned int pid, const char *leaf, kword_t path[8])
{
        static const char prefix[] = "/MONITOR/PROCESSES/";
        char ascii[42];
        unsigned int i;
        unsigned int j;
        unsigned int n;
        unsigned int digits[3];

        for (i = 0U; i < 8U; ++i)
                path[i] = 0UL;
        n = 0U;
        for (i = 0U; prefix[i] != 0; ++i)
                ascii[n++] = prefix[i];
        if (pid >= 1000U)
                return -1;
        digits[0] = pid / 100U;
        digits[1] = (pid / 10U) % 10U;
        digits[2] = pid % 10U;
        if (digits[0] != 0U)
                ascii[n++] = (char)('0' + digits[0]);
        if (digits[0] != 0U || digits[1] != 0U)
                ascii[n++] = (char)('0' + digits[1]);
        ascii[n++] = (char)('0' + digits[2]);
        ascii[n++] = '/';
        for (i = 0U; leaf[i] != 0; ++i) {
                if (n >= 42U)
                        return -1;
                ascii[n++] = leaf[i];
        }
        path[0] = (kword_t)n;
        for (j = 0U; j < n; ++j)
                path[1U + j / 6U] |=
                    ((kword_t)(((unsigned int)ascii[j] - 040U) & 077U)) <<
                    (30U - (j % 6U) * 6U);
        return 0;
}
static int observe(int pid)
{
        kword_t path[8],got[2],name[2];
        int fd,n;
        if(process_leaf_path_v74((unsigned int)pid,"STATE",path)) return -1;
        fd=dsys_open(path,SYS_O_RDONLY);
        if(fd<0) return -1;
        n=dsys_read_words(fd,got,2U);
        if(dsys_close(fd) || n!=2) return -1;
        (void)u_s6_pack(name,2,"SWAP");
        if(got[0]==010000000004UL && got[1]==name[1]) {++swapped;return 1;}
        return 0;
}
static int cancel(int pid)
{
        int rc,i;
        for(i=0;i<600;++i) {
                rc=dsys_procctl(SYS_PROCCTL_SCOPE_CANCEL,(unsigned int)pid);
                if(rc!=SYS_SCOPE_CANCEL_BUSY) return rc;
                (void)dsys_sleep(1U);
        }
        return -99;
}
static int fail(int n)
{
        (void)u_puts(1,"SCOPE FAIL ");(void)u_put_uint(1,(kword_t)n);(void)u_crlf(1);return n;
}
static unsigned int record(unsigned int pos,const kword_t *p)
{
        unsigned int i,n=1U+((unsigned int)p[0]+5U)/6U;
        for(i=0;i<n;++i) block[pos+i]=p[i];return pos+n;
}
static int launch(int rd,int wr,const char *mode,unsigned int flags)
{
        struct sys_run_v2 *r=(struct sys_run_v2 *)block;
        kword_t arg[3];unsigned int pos=SYS_RUN_V2_FIXED_WORDS,n=0;
        pos=record(pos,self);(void)u_s6_pack(arg,3,"V166");pos=record(pos,arg);
        (void)u_s6_pack(arg,3,mode);pos=record(pos,arg);
        if(rd>=0) {block[pos++]=SYS_RUN_FD_MAP(0,rd);++n;}
        if(wr>=0) {block[pos++]=SYS_RUN_FD_MAP(1,wr);++n;}
        r->version_words=SYS_RUN_HEADER(SYS_RUN_VERSION_2,pos);
        r->flags=flags;r->pgrp=0;r->argc=2;r->envc=0;r->fdmap_count=n;
        return dsys_run(r);
}
static int exec_mid(void)
{
        struct sys_exec_v1 *r=(struct sys_exec_v1 *)block;
        kword_t arg[3];unsigned int pos=SYS_EXEC_V1_FIXED_WORDS;
        pos=record(pos,self);(void)u_s6_pack(arg,3,"V166");pos=record(pos,arg);
        (void)u_s6_pack(arg,3,"MID");pos=record(pos,arg);
        r->version_words=SYS_RUN_HEADER(SYS_EXEC_VERSION_1,pos);
        r->argc=2;r->envc=0;
        return dsys_exec(r);
}
static int waitexit(int pid,unsigned int expected)
{
        kword_t status;int rc;
        do {rc=dsys_wait((unsigned int)pid,&status,0);if(rc!=pid) return 0;}
        while(SYS_WAIT_STATUS_KIND(status)!=SYS_WAIT_EXITED);
        return SYS_WAIT_STATUS_VALUE(status)==expected;
}
static int pipe_pair(int *rd,int *wr)
{
        kword_t p=dsys_pipe();if(p==(kword_t)-1) return -1;
        *rd=(int)(p>>18U);*wr=(int)(p&0777777UL);return 0;
}
static int gone(int pid)
{
        struct sys_procinfo p;
        return dsys_procinfo((unsigned int)pid,&p)<0 || p.state==0U;
}
static int witness(int forced)
{
        int rd,wr,gate,go,srd,swr,root,mid=0,leaf=0,sibling,i;
        kword_t x,floor,brk;
        unsigned int prior;
        if(pipe_pair(&rd,&wr) || pipe_pair(&gate,&go) || pipe_pair(&srd,&swr)) return 1;
        root=launch(gate,wr,"ROOT",SYS_RUN_SCOPED);
        sibling=launch(srd,-1,"SIBLING",0U);
        if(root<0 || sibling<0 || dsys_close(gate) || dsys_close(wr) || dsys_close(srd)) return 2;
        for(i=0;i<2;++i) {
                if(dsys_read_words(rd,&x,1U)!=1) {
                        struct sys_procinfo pi;
                        if(dsys_procinfo((unsigned int)root,&pi)==0) {
                                (void)u_puts(1,"ROOT STATE ");(void)u_put_uint(1,(unsigned int)pi.state);(void)u_crlf(1);
                        }
                        (void)u_puts(1,"READY COUNT ");(void)u_put_uint(1,(unsigned int)i);(void)u_crlf(1);
                        return 3;
                }
                if(x&0400000UL) leaf=(int)(x&0377U);else mid=(int)x;
        }
        if(mid<=0 || leaf<=0 || mid==leaf) return 4;
        if(dsys_procctl(SYS_PROCCTL_EVENT_PID,SYS_EVENT_ARG(leaf,SYS_EVENT_TSTP))) return 5;
        floor=dsys_brk(0UL);
        if(floor==(kword_t)-1) return 50;
        prior=swapped;
        for(i=0;i<=10;++i) {
                if(observe(root)<0 || observe(mid)<0 || observe(leaf)<0) return 51;
                if(swapped!=prior || i==10) break;
                brk=floor+(kword_t)(i+1)*04000UL;
                if(dsys_brk(brk)!=brk) return 52;
        }
        (void)u_puts(1,"PRESSURE WORDS ");(void)u_put_uint(1,(unsigned int)i*04000U);(void)u_crlf(1);
        if(swapped==prior) return 53;
        (void)u_puts(1,"SWAP PHASE ");(void)u_put_uint(1,(unsigned int)forced);(void)u_crlf(1);
        if(forced) {
                if(dsys_procctl(SYS_PROCCTL_SCOPE_CANCEL,(unsigned int)leaf)!=-1) return 6;
                if(dsys_procctl(SYS_PROCCTL_SCOPE_CANCEL,(unsigned int)sibling)!=-1) return 16;
                if(dsys_procctl(SYS_PROCCTL_SCOPE_CANCEL,(unsigned int)dsys_getpid())!=-1) return 17;
                if(dsys_procctl(SYS_PROCCTL_SCOPE_CANCEL,0U)!=-1) return 18;
                if(dsys_procctl(SYS_PROCCTL_EVENT_PID,SYS_EVENT_ARG(root,SYS_EVENT_TERM))!=-1) return 15;
                if(cancel(root)) return 13;
                if(cancel(root)) return 14;
        } else {
                x=1;
                if(dsys_write_words(go,&x,1U)!=1) return 7;
        }
        if(dsys_close(go)) return 8;
        if(!waitexit(root,forced?(SYS_WAIT_EVENT_FLAG|SYS_EVENT_TERM):23U)) return 9;
        /* Root WAIT cannot complete until all descendant slots are free. */
        if(!gone(mid) || !gone(leaf)) return 10;
        if(dsys_brk(floor)!=floor) return 54;
        if(dsys_read_words(rd,&x,1U)!=0 || dsys_close(rd)) return 11;
        x=1;
        if(dsys_write_words(swr,&x,1U)!=1 || dsys_close(swr) || !waitexit(sibling,17U)) return 12;
        return 0;
}
int main(int argc,kword_t **argv)
{
        kword_t x;int p,rc;
        struct sys_meminfo before,after;
        pressure[0]=0123456701234UL;
        pressure[017777]=0765432107654UL;
        if(u_s6_pack(self,U_PATH_WORDS,"/CONFIG/V166W")) return 90;
        if(argc==2) {
                if(u_s6_eq(argv[1],"SIBLING")) {
                        return dsys_read_words(0,&x,1U)==1?17:79;
                }
                if(u_s6_eq(argv[1],"EXECMID")) return exec_mid();
                if(u_s6_eq(argv[1],"PLAIN")) {
                        p=launch(-1,1,"ORPHAN",0U);
                        if(p<0) return 80;
                        x=(kword_t)p;
                        return dsys_write_words(1,&x,1U)==1?24:81;
                }
                if(u_s6_eq(argv[1],"ORPHAN")) {
                        (void)dsys_sleep(180U);return 25;
                }
                if(u_s6_eq(argv[1],"ROOT")) {
                        if(dsys_procctl(SYS_PROCCTL_EVENTMASK,SYS_EVENT_BIT(SYS_EVENT_TERM))<0) return 99;
                        p=launch(-1,1,"EXECMID",0U);
                        if(p<0) return 91;
                        if(dsys_procctl(SYS_PROCCTL_NEWDOMAIN,0U)<0) return 89;
                        x=(kword_t)p;
                        if(dsys_write_words(1,&x,1U)!=1) return 92;
                        if(dsys_read_words(0,&x,1U)!=1) return 93;
                        return 23;
                }
                if(dsys_procctl(SYS_PROCCTL_EVENTMASK,SYS_EVENT_BIT(SYS_EVENT_TERM))<0) return 94;
                if(u_s6_eq(argv[1],"MID")) {
                        p=launch(-1,1,"LEAF",0U);
                        if(p<0) return 95;
                } else if(u_s6_eq(argv[1],"LEAF")) {
                        x=0400000UL|(kword_t)dsys_getpid();
                        if(dsys_write_words(1,&x,1U)!=1) return 96;
                } else return 97;
                (void)dsys_sleep(6000U);return 98;
        }
        if(dsys_meminfo(&before)) return fail(44);
        if(launch(-1,-1,"SIBLING",010U)>=0) return fail(13);
        rc=witness(0);if(rc) return fail(rc);
        rc=witness(1);if(rc) return fail(20+rc);
        if(dsys_meminfo(&after) || after.process_slots_used!=before.process_slots_used ||
            after.file_slots_used!=before.file_slots_used) return fail(45);
        if(!swapped) return fail(46);
        if(pressure[0]!=0123456701234UL || pressure[017777]!=0765432107654UL) return fail(47);
        (void)u_puts(1,"SWAPPED ");(void)u_put_uint(1,swapped);(void)u_crlf(1);
        (void)u_puts(1,"SCOPE PASS");(void)u_crlf(1);return 0;
}
