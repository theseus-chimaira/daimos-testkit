/* Native SIMH guest: start both children before waiting for either. */
#include "dsys.h"
static unsigned int append(kword_t *b, unsigned int p, const char *s)
{
    unsigned int n=0U,i;
    while(s[n]) ++n;
    b[p++]=n;
    for(i=0;i<n;++i) {
        if(i%6U==0U) b[p+i/6U]=0;
        b[p+i/6U]|=((kword_t)(s[i]-040))<<(30U-6U*(i%6U));
    }
    return p+(n+5U)/6U;
}
static int start(const char *out)
{
    kword_t b[64];
    struct sys_run_v2 *r=(struct sys_run_v2 *)b;
    unsigned int p=SYS_RUN_V2_FIXED_WORDS;
    p=append(b,p,"/CONFIG/ASOVL");
    p=append(b,p,"ASOVL"); p=append(b,p,"-A");
    p=append(b,p,"-O"); p=append(b,p,out);
    p=append(b,p,"/CONFIG/PARALLEL.A");
    b[p++]=SYS_RUN_FD_MAP(1U,1U);
    b[p++]=SYS_RUN_FD_MAP(2U,2U);
    r->version_words=SYS_RUN_HEADER(SYS_RUN_VERSION_2,p);
    r->flags=SYS_RUN_PGRP_INHERIT; r->pgrp=0;
    r->fdmap_count=2; r->argc=5; r->envc=0;
    return dsys_run(r);
}
static int join(int pid)
{
    kword_t status;
    return dsys_wait((unsigned int)pid,&status,0U)==pid &&
        SYS_WAIT_STATUS_KIND(status)==SYS_WAIT_EXITED &&
        SYS_WAIT_STATUS_VALUE(status)==0U;
}
int main(int argc, kword_t **argv, kword_t **envp)
{
    int a,b,x,y;
    (void)argc; (void)argv; (void)envp;
    a=start("/WORK/PAR1.DXR");
    if(a<=0) return 1;
    b=start("/WORK/PAR2.DXR");
    if(b<=0 || b==a) { (void)join(a); return 2; }
    x=join(a); y=join(b);
    return x&&y?0:3;
}
