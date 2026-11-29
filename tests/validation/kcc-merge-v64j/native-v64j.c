/* Execute the actual native driver, with the preprocessor and kernel
 * entry points mocked. Use the real DAIMOS syscall header. */
#include <stdio.h>
#include <string.h>
#include "u.h"
extern int driver_main_v64j(int,char **);
extern int daimos_driver_active_v64j;
extern void daimos_driver_cleanup_v64j(void);
static FILE errfile;
FILE *stderr=&errfile;
static int calls, unlinks, execs, failure, cppresult, standalone;
static char *expected[]={
    "/OPTION/BASE/LIBEXEC/KCC/KPARSE","KPARSE",
    "-R=/SCRATCH/KCC012345.KIR","-X=/SCRATCH/KCC012345.KP2",
    "-Y=OUT.S","-T=PDP6","-PGNU99","-T=PDP6","-M=GAS","-Z",
    "/SCRATCH/KCC012345.KPT"
};
int fprintf(FILE *f,const char *fmt,...) { (void)f;(void)fmt;return 0; }
int fclose(FILE *f) { (void)f;return 0; }
int u_s6_pack(kword_t *p,unsigned n,const char *s)
{
    unsigned i,c;
    for(i=0;i<n;++i) p[i]=0;
    for(i=0;s[i];++i) {
        if(1+i/6>=n) return -1;
        c=(unsigned char)s[i];
        if(c>='a' && c<='z') c-=32;
        if(c<32 || c>95) return -1;
        p[1+i/6]|=(kword_t)(c-32)<<(30-(i%6)*6);
    }
    p[0]=i;
    return 0;
}
static unsigned unpack(kword_t *p,char *s)
{
    unsigned i,n=(unsigned)p[0];
    if(n>102) {failure=1;return 0;}
    for(i=0;i<n;++i)
        s[i]=(char)(((p[1+i/6]>>(30-(i%6)*6))&63)+32);
    s[n]=0;
    return 1+(n+5)/6;
}
int dsys_getpid(void) { return 012345; }
int dsys_unlink(kword_t *p)
{
    char s[103];
    unpack(p,s);
    if(strncmp(s,"/SCRATCH/KCC012345.",19)) failure=1;
    ++unlinks;
    return 0;
}
int dsys_exec(struct sys_exec_v1 *e)
{
    kword_t *p=(kword_t *)e+SYS_EXEC_V1_FIXED_WORDS;
    char s[103];
    unsigned i;
    ++execs;
    if(e->argc!=10 || e->envc || (e->version_words>>18)!=SYS_EXEC_VERSION_1)
        failure=1;
    for(i=0;i<11;++i) {
        p+=unpack(p,s);
        if(strcmp(s,expected[i])) failure=1;
    }
    if(p-(kword_t *)e!=(e->version_words&0777777)) failure=1;
    return -1;
}
int kcpp_main_v64j(int argc,char **argv)
{
    ++calls;
    if(standalone) {
        if(daimos_driver_active_v64j || argc!=2 ||
           strcmp(argv[1],"SRC.C")) failure=1;
        return cppresult;
    }
    if(!daimos_driver_active_v64j || argc!=8 || argv[argc] ||
       strcmp(argv[0],"KCPP") || strcmp(argv[1],"-R=/SCRATCH/KCC012345.KPT") ||
       strcmp(argv[2],"-X=PDP6") || strcmp(argv[3],"-PGNU99") ||
       strcmp(argv[4],"-X=PDP6") || strcmp(argv[5],"-M=GAS") ||
       strcmp(argv[6],"-DVALUE=42") || strcmp(argv[7],"SRC.C"))
        failure=1;
    /* Model native normalization and consumption of the argv vector. */
    argv[4][1]='x';argv[5][1]='m';argv[3]=0;argv[4]=0;argv[5]=0;
    return cppresult;
}
int main(void)
{
    char p[]="-PGNU99", x[]="-X=PDP6", m[]="-M=GAS";
    char *av[]={"KCC","-N","-S","-O","OUT.S",p,x,m,"-DVALUE=42","SRC.C",0};
    char *alias[]={"/OPTION/BASE/LIBEXEC/KCC/KCPP","SRC.C",0};
    char *explicit[]={"KCC","-KPT","SRC.C",0};
    if(driver_main_v64j(10,av)!=126 || calls!=1 || execs!=1 ||
       unlinks!=6 || failure || daimos_driver_active_v64j) return 1;
    x[1]='X';m[1]='M';cppresult=1;
    if(driver_main_v64j(10,av)!=1 || calls!=2 || execs!=1 ||
       unlinks!=12 || failure || daimos_driver_active_v64j) return 2;
    standalone=1;cppresult=7;
    if(driver_main_v64j(2,alias)!=7 || driver_main_v64j(3,explicit)!=7 ||
       calls!=4 || execs!=1 || unlinks!=12 || failure) return 3;
    return 0;
}
