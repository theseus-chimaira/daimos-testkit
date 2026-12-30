/* Exercise the actual DD entry with short I/O and injected failures. */
#include <stdio.h>
#include <string.h>
#include "utility.h"
#define CAP 128U
static kword_t input[CAP], output[CAP];
static unsigned int ip, op, length, limit, opened, cases;
static int stream, read_error;
static char report[128];
static unsigned int rn;
int dsys_open(kword_t *p, unsigned int mode)
{
        ++opened;
        if (u_s6_eq(p,"A")) return 0;
        if (!u_s6_eq(p,"B")) return -1;
        if (mode & SYS_O_TRUNC) memset(output,0,sizeof(output));
        return 1;
}
int dsys_close(int fd) { (void)fd; return 0; }
kword_t dsys_seek(int fd,kword_t offset,unsigned int whence)
{
        (void)whence;
        if ((fd==0 && stream) || offset>CAP) return (kword_t)-1;
        if (fd==0) ip=(unsigned int)offset;
        else op=(unsigned int)offset;
        return offset;
}
int dsys_read_words(int fd,kword_t *buf,unsigned int n)
{
        if (fd!=0 || read_error) return -1;
        if (ip>=length) return 0;
        if (n>3U) n=3U;
        if (n>length-ip) n=length-ip;
        memcpy(buf,input+ip,n*sizeof(*buf)); ip+=n; return (int)n;
}
int dsys_write_words(int fd,kword_t *buf,unsigned int n)
{
        if (fd!=1 || op>=limit) return -1;
        if (n>2U) n=2U;
        if (n>limit-op) n=limit-op;
        memcpy(output+op,buf,n*sizeof(*buf)); op+=n; return (int)n;
}
int dsys_writechar(int fd,int ch)
{
        if (fd!=2 || rn+1>=sizeof(report)) return -1;
        report[rn++]=(char)ch; return 0;
}
int dsys_procctl(unsigned int op,unsigned int arg)
{ (void)op; return arg==2U ? 0 : -1; }
static void reset(void)
{
        unsigned int i;
        ip=op=opened=rn=0; length=67; limit=CAP; stream=read_error=0;
        memset(report,0,sizeof(report));
        for(i=0;i<CAP;++i) { input[i]=i+1; output[i]=0777; }
}
static int run(unsigned int argc,const char **args)
{
        kword_t storage[16][U_ARG_WORDS], *argv[16];
        struct u_io io;
        unsigned int i;
        io.in_fd=0; io.out_fd=1; io.err_fd=2;
        for(i=0;i<argc;++i) {
                argv[i]=storage[i];
                if(u_s6_pack(argv[i],U_ARG_WORDS,args[i])) return 99;
        }
        return UTILITY_PROGRAM_ENTRY(DD)(argc,argv,0,&io);
}
#define RUN(a) run(sizeof(a)/sizeof((a)[0]),a)
#define CHECK(x) do { ++cases; if (!(x)) { fprintf(stderr,"FAIL line %d: %s\n",__LINE__,#x); return 1; } } while(0)
int main(void)
{
        const char *plain[]={"DD"};
        const char *blocks[]={"DD","IBS","5","OBS","7","COUNT","3","SKIP","2","SEEK","1"};
        const char *overflow[]={"DD","OF","B","BS","262144","SEEK","262144"};
        const char *bad[]={"DD","BS","68719476736"};
        reset(); CHECK(RUN(plain)==0 && op==67 && !memcmp(input,output,67*sizeof(kword_t)));
        reset(); CHECK(RUN(blocks)==0 && ip==25 && op==22 && output[6]==0777 && !memcmp(input+10,output+7,15*sizeof(kword_t)));
        reset(); stream=1; CHECK(RUN(blocks)==0 && ip==25 && op==22);
        reset(); limit=4; CHECK(RUN(plain)==1 && op==4 && strstr(report,"4 WORDS COPIED"));
        reset(); read_error=1; CHECK(RUN(plain)==1 && op==0);
        reset(); CHECK(RUN(overflow)==2 && opened==0);
        reset(); CHECK(RUN(bad)==2 && opened==0);
        printf("PASS DD: %u cases\n",cases); return 0;
}
