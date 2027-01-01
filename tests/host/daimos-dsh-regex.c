/* Exercise the actual REGEX builtin, including output and heap ownership. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "dsh.h"
#include "dsh_regex.h"

static unsigned int live, budget=10000, used;
static char output[512];

kword_t *dsh_heap_alloc(unsigned int words)
{
    kword_t *p;
    if(words>budget-live) return 0;
    p=malloc((words+1)*sizeof(*p));
    if(!p) return 0;
    p[0]=words;
    live+=words;
    return p+1;
}

void dsh_heap_free(kword_t *p)
{
    if(p) { live-=p[-1]; free(p-1); }
}

int u_putc(int fd,int ch)
{
    if(fd!=1 || used+1>=sizeof(output)) return 1;
    output[used++]=(char)ch;
    output[used]=0;
    return 0;
}

int u_crlf(int fd) { return u_putc(fd,'\n'); }
int u_put_uint(int fd,kword_t n)
{
    char buf[32],*p;
    sprintf(buf,"%lu",(unsigned long)n);
    for(p=buf;*p;++p) if(u_putc(fd,*p)) return 1;
    return 0;
}

int u_put_s6(int fd,const kword_t *s)
{
    unsigned int i;
    for(i=0;i<s[0];++i)
        if(u_putc(fd,040+(int)((s[1+i/6]>>(30-6*(i%6)))&077))) return 1;
    return 0;
}

static int check(const char *const *args,int status,const char *want)
{
    kword_t packed[7][12],*argv[7];
    unsigned int argc,i;
    memset(packed,0,sizeof(packed));
    for(argc=0;args[argc];++argc) {
        argv[argc]=packed[argc];
        for(i=0;args[argc][i];++i)
            argv[argc][1+i/6]|=(kword_t)(args[argc][i]-040)<<(30-6*(i%6));
        argv[argc][0]=i;
    }
    used=0; output[0]=0;
    {
        int rc=dsh_regex_command(argc,argv);
        if(rc==status && !strcmp(output,want) && !live) return 1;
        fprintf(stderr,"REGEX: status %d expected %d; output <%s> expected <%s>; live %u\n",
            rc,status,output,want,live);
        return 0;
    }
}

int main(void)
{
    static const char *const bre[]={"REGEX","^A.*Z$","ABZ",0};
    static const char *const nomatch[]={"REGEX","^A.*Z$","AB",0};
    static const char *const ere[]={"REGEX","-E","A+B","AAAB",0};
    static const char *const cap[]={"REGEX","-E","-C","(A)?(B)","B",0};
    static const char *const sub[]={"REGEX","-S","\\(AB\\)","XABAB","&-\\1",0};
    static const char *const bad[]={"REGEX","-S","AB","AB","\\1",0};
    static const char *const unchanged[]={"REGEX","-S","ZZ","AB","X",0};
    static const char *const cap0[]={"REGEX","-C","AB","AB",0};
    static const char *const dash[]={"REGEX","--","-C","ABC-C",0};
    if(!check(bre,0,"") || !check(nomatch,1,"") || !check(ere,0,"")) return 1;
    if(!check(cap,0,"0 0 1 B\n1 -\n2 0 1 B\n")) return 2;
    if(!check(sub,0,"XAB-ABAB\n") || !check(bad,2,"")) return 3;
    if(!check(unchanged,1,"AB\n") || !check(dash,0,"")) return 4;
    budget=6;
    if(!check(cap0,0,"0 0 2 AB\n")) return 7;
    budget=0;
    if(!check(bre,2,"")) return 5;
    budget=9;
    if(!check(sub,2,"")) return 6;
    puts("DSH REGEX match, captures, substitution and memory pressure: PASS");
    return 0;
}
