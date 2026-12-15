/* Execute the actual host-built merged compiler, intercepting only
 * scratch pathname mapping and the destructive EXEC syscall. */
#include "u.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

static int unpack(const kword_t *p,char *s)
{
    unsigned i,n=(unsigned)p[0];
    if(n>102) abort();
    for(i=0;i<n;++i)
        s[i]=(char)(((p[1+i/6]>>(30-(i%6)*6))&63)+32);
    s[n]=0;
    return 1+(n+5)/6;
}
int u_s6_pack(kword_t *p,unsigned n,const char *s)
{
    unsigned i,c;
    memset(p,0,n*sizeof(*p));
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
static const char *map(const char *s)
{
    return !strncmp(s,"/SCRATCH/",9) ? s+9 : s;
}
FILE *__real_fopen(const char *,const char *);
int __real_fclose(FILE *);
static FILE *pending;
FILE *__wrap_fopen(const char *s,const char *m)
{
    FILE *f;
    if(getenv("FAIL_OPEN") && !strncmp(s,"/SCRATCH/",9)) return NULL;
    f=__real_fopen(map(s),m);
    if(f && !strncmp(s,"/SCRATCH/",9) && m[0]=='w') pending=f;
    return f;
}
int __wrap_fclose(FILE *f)
{
    int failure=(f==pending && getenv("FAIL_CLOSE")!=NULL);
    if(f==pending) pending=NULL;
    if(__real_fclose(f)) return EOF;
    return failure ? EOF : 0;
}
int dsys_getpid(void) { return 012345; }
int dsys_unlink(kword_t *p)
{
    char s[103];
    unpack(p,s);
    return unlink(map(s));
}
int dsys_exec(struct sys_exec_args *e)
{
    const kword_t *p=(const kword_t *)e+3;
    unsigned i;
    char s[103],last[103];
    FILE *f,*in;
    int c;
    if(e->envc || e->argc>16 || (e->version_words>>18)!=1) abort();
    f=fopen("exec.log","w");
    if(!f) abort();
    p+=unpack(p,s);
    fprintf(f,"%s\n",s);
    for(i=0;i<e->argc;++i) {
        p+=unpack(p,last);
        fprintf(f,"%s\n",last);
    }
    if(p-(const kword_t *)e!=(e->version_words&0777777)) abort();
    fclose(f);
    in=fopen(map(last),"rb");
    f=fopen("captured.kpt","wb");
    if(!in || !f) abort();
    while((c=getc(in))!=EOF) putc(c,f);
    fclose(in);fclose(f);
    return -1; /* Simulate a failed EXEC; driver must remove scratch. */
}
