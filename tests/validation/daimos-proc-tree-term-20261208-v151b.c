/* Native connected-subtree TERM prototype. Same-group sibling survives. */
#include "u.h"
static kword_t self[U_PATH_WORDS],block[32];
static int fail(int n)
{
        (void)u_puts(1,"TREE FAIL ");(void)u_put_uint(1,(kword_t)n);(void)u_crlf(1);return n;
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
        pos=record(pos,self);(void)u_s6_pack(arg,3,"V151");pos=record(pos,arg);
        (void)u_s6_pack(arg,3,mode);pos=record(pos,arg);
        if(fd>=0) block[pos++]=SYS_RUN_FD_MAP(1,fd);
        r->version_words=SYS_RUN_HEADER(SYS_RUN_VERSION_2,pos);
        r->flags=SYS_RUN_PGRP_INHERIT;r->pgrp=0;r->argc=2;r->envc=0;r->fdmap_count=fd>=0?1:0;
        return dsys_run(r);
}
static int waitexit(int pid,unsigned int expected)
{
        kword_t status;int rc;
        do {rc=dsys_wait((unsigned int)pid,&status,0);if(rc!=pid) return 0;}
        while(SYS_WAIT_STATUS_KIND(status)!=SYS_WAIT_EXITED);
        return SYS_WAIT_STATUS_VALUE(status)==expected;
}
int main(int argc,kword_t **argv)
{
        kword_t pair,x,status;int rd,wr,root,leaf,sibling,i;
        struct sys_procinfo info;
        if(u_s6_pack(self,U_PATH_WORDS,"/CONFIG/V151W")) return 90;
        if(argc==2) {
                if(u_s6_eq(argv[1],"DOMAINLEAF")) {
                        if(dsys_procctl(SYS_PROCCTL_NEWDOMAIN,0U)<0) return 80;
                        x=(kword_t)dsys_getpid();
                        if(dsys_write_words(1,&x,1U)!=1) return 81;
                        (void)dsys_sleep(180U);return 18;
                }
                if(u_s6_eq(argv[1],"DOMAINROOT")) {
                        int p=launch(1,"DOMAINLEAF");
                        if(p<0 || !waitexit(p,18U)) return 82;
                        return 19;
                }
                if(u_s6_eq(argv[1],"SIBLING")) {
                        (void)dsys_sleep(180U);return 17;
                }
                if(dsys_procctl(SYS_PROCCTL_EVENTMASK,SYS_EVENT_BIT(SYS_EVENT_TERM))<0) return 91;
                if(u_s6_eq(argv[1],"ROOT")) {
                        int p=launch(1,"LEAF");
                        if(p<0) return 92;
                        x=(kword_t)p;
                } else if(u_s6_eq(argv[1],"LEAF")) {
                        x=0400000UL|(kword_t)dsys_getpid();
                } else return 93;
                if(dsys_write_words(1,&x,1U)!=1) return 94;
                /* TERM catch is deliberately enabled: the explicit tree
                 * operation is mandatory and must revoke that catch. */
                (void)dsys_sleep(6000U);return 95;
        }
        pair=dsys_pipe();if(pair==(kword_t)-1) return fail(1);
        rd=(int)(pair>>18U);wr=(int)(pair&0777777UL);
        root=launch(wr,"ROOT");sibling=launch(-1,"SIBLING");
        if(root<0 || sibling<0 || dsys_close(wr)) return fail(2);
        leaf=0;
        for(i=0;i<2;++i) {
                if(dsys_read_words(rd,&x,1U)!=1) return fail(3);
                if(leaf && leaf!=(int)(x&0377U)) return fail(4);
                leaf=(int)(x&0377U);
        }
        if(leaf<=0 || leaf==root || leaf==sibling) return fail(5);
        if(dsys_procctl(SYS_PROCCTL_TREE_TERM,(unsigned int)leaf)!=-1 ||
            dsys_procctl(SYS_PROCCTL_TREE_TERM,(unsigned int)dsys_getpid())!=-1 ||
            dsys_procctl(SYS_PROCCTL_TREE_TERM,0U)!=-1) return fail(6);
        if(dsys_procctl(SYS_PROCCTL_EVENT_PID,SYS_EVENT_ARG(leaf,SYS_EVENT_TSTP))) return fail(7);
        if(dsys_procctl(SYS_PROCCTL_TREE_TERM,(unsigned int)root)) return fail(8);
        if(!waitexit(root,SYS_WAIT_EVENT_FLAG|SYS_EVENT_TERM)) return fail(9);
        if(dsys_read_words(rd,&x,1U)!=0 || dsys_close(rd)) return fail(10);
        /* The connected leaf has closed its only mapped pipe and must
         * not remain RUN/SLEEP/STOP. INIT reaps adopted zombies. */
        for(i=0;i<60;++i) {
                if(dsys_procinfo((unsigned int)leaf,&info)<0 || !info.pid || info.state==4U) break;
                (void)dsys_sleep(1U);
        }
        if(i==60) return fail(11);
        if(dsys_wait((unsigned int)sibling,&status,SYS_WAIT_NOHANG)==sibling) {
                if(SYS_WAIT_STATUS_KIND(status)!=SYS_WAIT_EXITED || SYS_WAIT_STATUS_VALUE(status)!=17U) return fail(12);
        } else if(!waitexit(sibling,17U)) return fail(13);
        /* Preflight must reject an entire subtree containing a different
         * domain. Both processes must subsequently exit normally. */
        pair=dsys_pipe();if(pair==(kword_t)-1) return fail(14);
        rd=(int)(pair>>18U);wr=(int)(pair&0777777UL);
        root=launch(wr,"DOMAINROOT");
        if(root<0 || dsys_close(wr) || dsys_read_words(rd,&x,1U)!=1) return fail(15);
        if(dsys_procctl(SYS_PROCCTL_TREE_TERM,(unsigned int)root)!=-1) return fail(16);
        if(!waitexit(root,19U) || dsys_read_words(rd,&x,1U)!=0 || dsys_close(rd)) return fail(17);
        (void)u_puts(1,"TREE PASS");(void)u_crlf(1);return 0;
}
