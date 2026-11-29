/* Validate the retained KGEN EXEC packet on the actual PDP-6 runtime. */
#include "u.h"
#include <string.h>
static int calls, bad, expected;
static const char *want[]={
    "/OPTION/BASE/LIBEXEC/KCC/KGEN","KGEN","-N","A.KIR","-R=B.KP","-X=C.S"
};
int u_s6_pack(kword_t *dst,unsigned int words,const char *src)
{
    unsigned int n=0,i,j;
    while(src[n]) ++n;
    if(n>102 || 1+(n+5)/6>words) return -1;
    dst[0]=n;
    for(i=1;i<words;++i) dst[i]=0;
    for(i=0;i<n;++i) {
        j=(unsigned char)src[i];
        if(j>='a' && j<='z') j-='a'-'A';
        if(j<040 || j>0137) return -1;
        dst[1+i/6]|=(kword_t)(j-040)<<(30-6*(i%6));
    }
    return 0;
}
static unsigned match(kword_t *p,const char *s)
{
    unsigned i,n=0;
    while(s[n]) ++n;
    if(p[0]!=n) { bad=1; return 0; }
    for(i=0;i<n;++i)
        if(((p[1+i/6]>>(30-6*(i%6)))&077)+040!=(unsigned char)s[i])
            bad=1;
    return 1+(n+5)/6;
}
int dsys_exec(struct sys_exec_v1 *p)
{
    unsigned i,words=SYS_EXEC_V1_FIXED_WORDS,n;
    kword_t *raw=(kword_t *)p;
    ++calls;
    if(p->argc!=(unsigned)expected || p->envc!=0) bad=1;
    for(i=0;i<6;++i) {
        if(i==2 && expected==4) continue;
        n=match(raw+words,want[i]);
        if(!n) return -1;
        words+=n;
    }
    if(p->version_words!=SYS_RUN_HEADER(SYS_EXEC_VERSION_1,words)) bad=1;
    return -1;
}
size_t strlen(char *s)
{
    size_t n=0;
    while(s[n]) ++n;
    return n;
}
char *strcpy(char *d,char *s)
{
    char *p=d;
    while((*p++=*s++)!=0) ;
    return d;
}
extern int daimos_exec_kgen(char *,char *,char *,int);
int main(void)
{
    char longpath[101];
    unsigned i;
    expected=4;
    if(daimos_exec_kgen("A.KIR","B.KP","C.S",1)!=126 || bad || calls!=1) return 1;
    expected=5;
    if(daimos_exec_kgen("A.KIR","B.KP","C.S",0)!=126 || bad || calls!=2) return 2;
    for(i=0;i<100;++i) longpath[i]='A';
    longpath[100]=0;
    if(daimos_exec_kgen("A.KIR",longpath,"C.S",1)!=126 || calls!=2) return 3;
    return 0;
}
