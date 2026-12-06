/* Exercise valid DAS command lines with large, unrelated environment
 * records. Each child has its own output/scratch path. */
#include "dsys.h"

static kword_t block[400];

static unsigned int append(unsigned int pos, const char *s)
{
    unsigned int n=0U,i;
    while (s[n]) ++n;
    block[pos++]=n;
    for (i=0U;i<n;++i) {
        if (i%6U==0U) block[pos+i/6U]=0;
        block[pos+i/6U]|=((kword_t)(s[i]-040))<<(30U-6U*(i%6U));
    }
    return pos+(n+5U)/6U;
}

int main(int argc, kword_t **argv, kword_t **envp)
{
    struct sys_run_v2 *r=(struct sys_run_v2 *)block;
    unsigned int nenv, i, j, p;
    char name[103], output[24], scratch[16];
    const char *base="/WORK/START";
    int pid;
    kword_t status;
    (void)argv; (void)envp;
    if (argc<1 || argc>5) return 2;
    nenv=(unsigned int)(argc-1)*4U;
    for (i=0U;base[i];++i) scratch[i]=base[i];
    scratch[i++]='0'+(char)(nenv/10U);
    scratch[i++]='0'+(char)(nenv%10U);
    scratch[i]=0;
    for (j=0U;j<i;++j) output[j]=scratch[j];
    output[j++]='.';output[j++]='D';output[j++]='O';
    output[j++]='B';output[j++]='J';output[j]=0;
    p=SYS_RUN_V2_FIXED_WORDS;
    p=append(p,"/OPTION/BASE/EXEC/DAS");
    p=append(p,"DAS"); p=append(p,"-S"); p=append(p,"-C");
    p=append(p,"-T"); p=append(p,scratch);
    p=append(p,"-O"); p=append(p,output);
    p=append(p,"/CONFIG/FORWARD.S");
    for (i=0U;i<nenv;++i) {
        name[0]='E'; name[1]='N'; name[2]='V';
        name[3]='0'+(char)(i/10U); name[4]='0'+(char)(i%10U);
        name[5]='=';
        for (j=6U;j<102U;++j) name[j]='A';
        name[102]=0;
        p=append(p,name);
    }
    block[p++]=SYS_RUN_FD_MAP(1U,1U);
    block[p++]=SYS_RUN_FD_MAP(2U,2U);
    r->version_words=SYS_RUN_HEADER(SYS_RUN_VERSION_2,p);
    r->flags=SYS_RUN_PGRP_INHERIT; r->pgrp=0;
    r->fdmap_count=2U; r->argc=8U; r->envc=nenv;
    pid=dsys_run(r);
    if (pid<=0) return 3;
    if (dsys_wait((unsigned int)pid,&status,0U)!=pid) return 4;
    if (SYS_WAIT_STATUS_KIND(status)!=SYS_WAIT_EXITED) return 5;
    return (int)SYS_WAIT_STATUS_VALUE(status);
}
