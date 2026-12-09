/* Native caught-event ABI. Actual RUN, EXEC, WAIT, PIPE, STOP/CONT and SLEEP
 * paths, no synthetic event injection or mocked scheduler. */
#include "u.h"
#define ALL 7U
#define INTBIT SYS_EVENT_BIT(SYS_EVENT_INT)
#define TERMBIT SYS_EVENT_BIT(SYS_EVENT_TERM)
#define HUPBIT SYS_EVENT_BIT(SYS_EVENT_HUP)
static int mask(unsigned int v) { return dsys_procctl(SYS_PROCCTL_EVENTMASK,v); }
static int events(void) { return dsys_procctl(SYS_PROCCTL_GETEVENTS,0); }
static int send(unsigned int pid,unsigned int event) { return dsys_procctl(SYS_PROCCTL_EVENT_PID,SYS_EVENT_ARG(pid,event)); }
static int fail(int n) { (void)u_puts(1,"EV130 FAIL ");(void)u_put_uint(1,(kword_t)n);(void)u_crlf(1);return n; }
#define CHECK(x,n) do { if(!(x))return fail(n); } while(0)
static unsigned int append(kword_t *b,unsigned int off,const char *s)
{
        unsigned int len=0U,n;
        while(s[len])++len;
        n=1U+(len+5U)/6U;
        if(u_s6_pack(b+off,n,s))return 0;
        return off+n;
}
static int spawn(const char *mode,unsigned int group)
{
        kword_t b[32];struct sys_run_v2 *r=(struct sys_run_v2 *)b;
        unsigned int i,n=append(b,SYS_RUN_V2_FIXED_WORDS,"/CONFIG/EVV130");
        n=append(b,n,"EVV130");n=append(b,n,mode);
        for(i=0;i<3U;++i)b[n++]=SYS_RUN_FD_MAP(i,i);
        r->version_words=SYS_RUN_HEADER(SYS_RUN_VERSION_2,n);
        r->flags=group;r->pgrp=0;r->fdmap_count=3;r->argc=2;r->envc=0;
        return dsys_run(r);
}
static int waitexit(int p,unsigned int value)
{
        kword_t s;int got;
        do {got=dsys_wait((unsigned int)p,&s,0);} while(got==p && SYS_WAIT_STATUS_KIND(s)!=SYS_WAIT_EXITED);
        return got==p && SYS_WAIT_STATUS_VALUE(s)==value;
}
static int waitkind(int p,unsigned int kind)
{
        kword_t s;return dsys_wait((unsigned int)p,&s,0)==p && SYS_WAIT_STATUS_KIND(s)==kind;
}
static int execnext(int pending)
{
        kword_t b[32];struct sys_exec_v1 *r=(struct sys_exec_v1 *)b;
        unsigned int n=append(b,SYS_EXEC_V1_FIXED_WORDS,"/CONFIG/EVBAD0");
        n=append(b,n,"EVV130");n=append(b,n,"NEXT");
        r->version_words=SYS_RUN_HEADER(SYS_EXEC_VERSION_1,n);r->argc=2;r->envc=0;
        CHECK(mask(ALL)==0,40);
        CHECK(dsys_exec(r)==-1 && mask(SYS_EVENTMASK_QUERY)==ALL,41);
        (void)append(b,SYS_EXEC_V1_FIXED_WORDS,"/CONFIG/EVV130");
        if(pending)CHECK(send((unsigned int)dsys_getpid(),SYS_EVENT_HUP)==0,42);
        (void)dsys_exec(r);return fail(43);
}
int main(int argc,kword_t **argv,kword_t **envp)
{
        int p,rd,wr,me,rc;unsigned int i; kword_t pair,status;struct sys_procinfo info;
        (void)envp;me=dsys_getpid();
        if(argc==2){
                CHECK(mask(SYS_EVENTMASK_QUERY)==0,20);
                if(u_s6_eq(argv[1],"NEXT"))return 0;
                if(u_s6_eq(argv[1],"TTY")){
                        rc=dsys_procctl(SYS_PROCCTL_TTY_GETMODE,0);
                        CHECK(rc>=0 && mask(INTBIT)==0,60);
                        CHECK(dsys_procctl(SYS_PROCCTL_TTY_SETMODE,SYS_TTY_MODE_SIGNALS)==SYS_TTY_MODE_SIGNALS,61);
                        CHECK(dsys_readchar(0)<0 && (events()&ALL)==INTBIT,62);
                        CHECK(dsys_readchar(0)==015,63);
                        CHECK(dsys_procctl(SYS_PROCCTL_TTY_SETMODE,(unsigned int)rc)==rc,64);
                        (void)u_puts(1,"EV130 PASS TTY INT");(void)u_crlf(1);
                        return 0;
                }
                if(u_s6_eq(argv[1],"EXEC"))return execnext(0);
                if(u_s6_eq(argv[1],"PENDING"))return execnext(1);
                if(u_s6_eq(argv[1],"MIX")){
                        CHECK(mask(INTBIT)==0 && send(me,SYS_EVENT_INT)==0,21);
                        (void)send(me,SYS_EVENT_TERM);return fail(22);
                }
                if(u_s6_eq(argv[1],"RESET")){
                        CHECK(mask(ALL)==0 && send(me,SYS_EVENT_HUP)==0,23);
                        (void)mask(0);return fail(24);
                }
                if(u_s6_eq(argv[1],"GROUP")){
                        CHECK(mask(ALL)==0,25);
                        CHECK(dsys_procctl(SYS_PROCCTL_EVENT_PGRP,SYS_EVENT_ARG(dsys_procctl(SYS_PROCCTL_GETPGRP,0),SYS_EVENT_HUP))==0,26);
                        CHECK((events()&ALL)==HUPBIT,27);return 0;
                }
                if(u_s6_eq(argv[1],"STOP")){
                        CHECK(mask(HUPBIT)==0,28);
                        CHECK(dsys_sleep(3600)==-1 && (events()&ALL)==HUPBIT,29);
                        return 0;
                }
                CHECK(dsys_procinfo((unsigned int)me,&info)==0,30);
                CHECK(dsys_sleep(30)==0,31);
                CHECK(send((unsigned int)info.ppid,SYS_EVENT_TERM)==0,32);
                (void)dsys_sleep(3600);return fail(33);
        }
        CHECK(argc==1 && mask(SYS_EVENTMASK_QUERY)==0,1);
        CHECK(mask(ALL)==0 && mask(SYS_EVENTMASK_QUERY)==ALL && mask(011)==-1 && mask((unsigned int)-1)==-1,2);
        for(i=0;i<3U;++i)CHECK(send(me,i)==0 && send(me,i)==0,3);
        CHECK(dsys_sleep(1)==-1,4);
        CHECK((events()&ALL)==ALL && (events()&ALL)==0,5);
        CHECK(dsys_sleep(1)==0,6);
        p=spawn("EXEC",SYS_RUN_PGRP_NEW);CHECK(p>0 && waitexit(p,0),7);
        p=spawn("PENDING",SYS_RUN_PGRP_NEW);CHECK(p>0 && waitexit(p,SYS_WAIT_EVENT_FLAG|SYS_EVENT_HUP),8);
        p=spawn("MIX",SYS_RUN_PGRP_NEW);CHECK(p>0 && waitexit(p,SYS_WAIT_EVENT_FLAG|SYS_EVENT_TERM),9);
        p=spawn("RESET",SYS_RUN_PGRP_NEW);CHECK(p>0 && waitexit(p,SYS_WAIT_EVENT_FLAG|SYS_EVENT_HUP),10);
        p=spawn("GROUP",SYS_RUN_PGRP_NEW);CHECK(p>0 && waitexit(p,0),11);
        p=spawn("SEND",SYS_RUN_PGRP_NEW);CHECK(p>0,12);
        CHECK(dsys_wait(p,&status,0)==-1 && (events()&ALL)==TERMBIT,13);
        CHECK(send(p,SYS_EVENT_TERM)==0 && waitexit(p,SYS_WAIT_EVENT_FLAG|SYS_EVENT_TERM),14);
        pair=dsys_pipe();CHECK(pair!=~0UL,15);rd=(int)(pair>>18U);wr=(int)(pair&0777777UL);
        p=spawn("SEND",SYS_RUN_PGRP_NEW);CHECK(p>0,16);
        rc=dsys_readchar(rd);CHECK(rc<0 && (events()&ALL)==TERMBIT,17);
        CHECK(dsys_close(rd)==0 && dsys_close(wr)==0 && send(p,SYS_EVENT_TERM)==0 && waitexit(p,SYS_WAIT_EVENT_FLAG|SYS_EVENT_TERM),18);
        p=spawn("STOP",SYS_RUN_PGRP_NEW);CHECK(p>0,19);
        for(i=0;i<100U;++i){CHECK(dsys_procinfo(p,&info)==0,50);if(info.state==3UL)break;CHECK(dsys_sleep(1)==0,51);}
        CHECK(i<100U && send(p,SYS_EVENT_TSTP)==0 && waitkind(p,SYS_WAIT_STOPPED),52);
        CHECK(send(p,SYS_EVENT_HUP)==0 && send(p,SYS_EVENT_CONT)==0,53);
        CHECK(waitexit(p,0),54);
        CHECK(mask(0)==ALL && mask(SYS_EVENTMASK_QUERY)==0,55);
        (void)u_puts(1,"EV130 PASS MASK WAIT PIPE EXEC GROUP STOP CONT SLEEP");(void)u_crlf(1);return 0;
}
