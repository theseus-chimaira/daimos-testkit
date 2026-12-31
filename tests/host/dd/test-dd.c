/* Exercise the actual DD entry with short I/O and injected failures. */
#include <stdio.h>
#include <string.h>
#include "utility.h"
#define CAP 128U
static kword_t input[CAP], output[CAP];
static unsigned int ip, op, length, limit, opened, cases;
static int stream, read_error, input_fd, output_fd, error_fd;
static unsigned int closed;
static char report[128];
static unsigned int rn;
int dsys_open(kword_t *p, unsigned int mode)
{
        ++opened;
        if (u_s6_eq(p,"A") || u_s6_eq(p,"/CONFIG/A=BCDEF")) return input_fd;
        if (!u_s6_eq(p,"B") && !u_s6_eq(p,"/TEMP/B=GHIJK")) return -1;
        if (mode & SYS_O_TRUNC) memset(output,0,sizeof(output));
        return output_fd;
}
int dsys_close(int fd)
{
        if (fd != input_fd && fd != output_fd) return -1;
        closed |= 1U << fd;
        return 0;
}
kword_t dsys_seek(int fd,kword_t offset,unsigned int whence)
{
        (void)whence;
        if ((fd==input_fd && stream) || offset>CAP) return (kword_t)-1;
        if (fd==input_fd) ip=(unsigned int)offset;
        else op=(unsigned int)offset;
        return offset;
}
int dsys_read_words(int fd,kword_t *buf,unsigned int n)
{
        if (fd!=input_fd || read_error) return -1;
        if (ip>=length) return 0;
        if (n>3U) n=3U;
        if (n>length-ip) n=length-ip;
        memcpy(buf,input+ip,n*sizeof(*buf)); ip+=n; return (int)n;
}
int dsys_write_words(int fd,kword_t *buf,unsigned int n)
{
        if (fd!=output_fd || op>=limit) return -1;
        if (n>2U) n=2U;
        if (n>limit-op) n=limit-op;
        memcpy(output+op,buf,n*sizeof(*buf)); op+=n; return (int)n;
}
int dsys_writechar(int fd,int ch)
{
        if (fd!=error_fd || rn+1>=sizeof(report)) return -1;
        report[rn++]=(char)ch; return 0;
}
int dsys_procctl(unsigned int op,unsigned int arg)
{ (void)op; return arg==(unsigned int)error_fd ? 0 : -1; }
static void reset(void)
{
        unsigned int i;
        ip=op=opened=rn=closed=0;
        input_fd=0; output_fd=1; error_fd=2; length=67; limit=CAP; stream=read_error=0;
        memset(report,0,sizeof(report));
        for(i=0;i<CAP;++i) { input[i]=i+1; output[i]=0777; }
}
static int run(unsigned int argc,const char **args)
{
        kword_t storage[16][U_ARG_WORDS], *argv[16];
        struct u_io io;
        unsigned int i;
        io.in_fd=input_fd; io.out_fd=output_fd; io.err_fd=error_fd;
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
        const char *owned[]={"DD","IF=A","OF=B","BS=35"};
        const char *blocks[]={"DD","IBS=5","OBS=7","COUNT=3","SKIP=2","SEEK=1"};
        const char *overflow[]={"DD","OF=B","BS=262144","SEEK=262144"};
        const char *bad[]={"DD","BS=68719476736"};
        const char *named[]={"DD","IF=A","OF=B","BS=5","COUNT=2","CONV=NOTRUNC"};
        const char *longpaths[]={"DD","IF=/CONFIG/A=BCDEF","OF=/TEMP/B=GHIJK","COUNT=3"};
        const char *legacy[]={"DD","BS","5"};
        const char *empty[]={"DD","IF="};
        const char *unknown[]={"DD","BOGUS=1"};
        const char *badconv[]={"DD","CONV=NOTRUNC,UNKNOWN"};
        reset(); CHECK(RUN(named)==0 && opened==2 && op==10 && output[10]==0777);
        reset(); CHECK(RUN(longpaths)==0 && opened==2 && op==3);
        reset(); CHECK(RUN(legacy)==2 && opened==0);
        reset(); CHECK(RUN(empty)==2 && opened==0);
        reset(); CHECK(RUN(unknown)==2 && opened==0);
        reset(); CHECK(RUN(badconv)==2 && opened==0);
        reset(); CHECK(RUN(plain)==0 && op==67 && !memcmp(input,output,67*sizeof(kword_t)));
        reset(); CHECK(RUN(blocks)==0 && ip==25 && op==22 && output[6]==0777 && !memcmp(input+10,output+7,15*sizeof(kword_t)));
        reset(); stream=1; CHECK(RUN(blocks)==0 && ip==25 && op==22);
        reset(); limit=4; CHECK(RUN(plain)==1 && op==4 && strstr(report,"4 WORDS COPIED"));
        reset(); read_error=1; CHECK(RUN(plain)==1 && op==0);
        reset(); input_fd=15; output_fd=14; error_fd=13;
        CHECK(RUN(plain)==0 && op==67 && closed==0 &&
            strstr(report,"67 WORDS COPIED") && !memcmp(input,output,67*sizeof(kword_t)));
        reset(); input_fd=14; output_fd=15; error_fd=13;
        CHECK(RUN(owned)==0 && opened==2 && closed==((1U<<14)|(1U<<15)) &&
            op==67 && strstr(report,"67 WORDS COPIED") && !memcmp(input,output,67*sizeof(kword_t)));
        reset(); input_fd=15; output_fd=14; error_fd=13; limit=4;
        CHECK(RUN(owned)==1 && opened==2 && closed==((1U<<14)|(1U<<15)) &&
            op==4 && strstr(report,"4 WORDS COPIED"));
        reset(); CHECK(RUN(overflow)==2 && opened==0);
        reset(); CHECK(RUN(bad)==2 && opened==0);
        printf("PASS DD: %u cases\n",cases); return 0;
}
