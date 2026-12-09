/* Native sender: a child sends a real event to its parent, remains live
 * long enough to make the interrupted WAIT observable, then exits. */
#include "u.h"
int main(int argc, kword_t **argv, kword_t **envp)
{
        struct sys_procinfo p;
        unsigned int event;
        (void)envp;
        if(argc!=2 || dsys_procinfo(dsys_getpid(),&p)!=0)return 9;
        if(u_s6_eq(argv[1],"INT"))event=SYS_EVENT_INT;
        else if(u_s6_eq(argv[1],"TERM"))event=SYS_EVENT_TERM;
        else if(u_s6_eq(argv[1],"HUP"))event=SYS_EVENT_HUP;
        else return 9;
        if(dsys_sleep(30)!=0 || dsys_procctl(SYS_PROCCTL_EVENT_PID,
            SYS_EVENT_ARG(p.ppid,event))!=0)return 8;
        if(dsys_sleep(60)!=0)return 7;
        return 0;
}
