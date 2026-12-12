/* Test the actual native utility entry with deliberately unequal short reads. */
#include <stdio.h>
#include <string.h>
#include "utility.h"

#define CAP 128U
#define MAXWORD 0777777777777UL
static kword_t data[3][CAP], records[2][CAP];
static unsigned int len[3], pos[3], chunk[3], closed[3], recn[2];
static unsigned int opened, cases;
static int failread, failclose, failwrite, redirect[2];
static char output[2][1024];
static unsigned int outn[2];

static int index_of(int fd)
{
        return fd == 0 ? 0 : fd == 3 ? 1 : fd == 4 ? 2 : -1;
}

int dsys_open(kword_t *p, unsigned int mode)
{
        (void)mode;
        ++opened;
        if (u_s6_eq(p, "A")) return 3;
        if (u_s6_eq(p, "B") || u_s6_eq(p, "-B")) return 4;
        return -1;
}

int dsys_close(int fd)
{
        int i;
        i = index_of(fd);
        if (i < 0) return -1;
        ++closed[i];
        return fd == failclose ? -1 : 0;
}

int dsys_read_words(int fd, kword_t *buf, unsigned int n)
{
        int i;
        i = index_of(fd);
        if (i < 0 || fd == failread) return -1;
        if (n > chunk[i]) n = chunk[i];
        if (n > len[i]-pos[i]) n = len[i]-pos[i];
        memcpy(buf, data[i]+pos[i], n*sizeof(*buf));
        pos[i] += n;
        return (int)n;
}

int dsys_write_words(int fd, kword_t *buf, unsigned int n)
{
        unsigned int i;
        i = (unsigned int)(fd-1);
        if (i >= 2U || !redirect[i] || fd == failwrite || recn[i]+n > CAP)
                return -1;
        if (n > 2U) n = 2U;
        memcpy(records[i]+recn[i], buf, n*sizeof(*buf));
        recn[i] += n;
        return (int)n;
}

int dsys_writechar(int fd, int ch)
{
        unsigned int i;
        i = (unsigned int)(fd-1);
        if (i >= 2U || redirect[i] || fd == failwrite || outn[i]+1 >= sizeof(output[i]))
                return -1;
        output[i][outn[i]++] = (char)ch;
        return 0;
}

int dsys_procctl(unsigned int op, unsigned int arg)
{
        (void)op;
        return arg >= 1U && arg <= 2U && !redirect[arg-1U] ? 0 : -1;
}

static void reset(void)
{
        unsigned int i,j;
        memset(pos,0,sizeof(pos)); memset(closed,0,sizeof(closed));
        memset(output,0,sizeof(output)); memset(outn,0,sizeof(outn));
        memset(recn,0,sizeof(recn)); memset(redirect,0,sizeof(redirect));
        opened=0; failread=failclose=failwrite=-1;
        for(i=0;i<3U;++i) {
                len[i]=67U;
                chunk[i]=i*3U+2U;
                for(j=0;j<CAP;++j) data[i][j]=(kword_t)j;
        }
}

static int run(int argc, const char **args)
{
        kword_t storage[8][U_ARG_WORDS], *argv[8];
        struct u_io io;
        int i;
        io.in_fd=0; io.out_fd=1; io.err_fd=2;
        for(i=0;i<argc;++i) {
                argv[i]=storage[i];
                if(u_s6_pack(argv[i],U_ARG_WORDS,args[i])) return 99;
        }
        return UTILITY_PROGRAM_ENTRY(CMP)(argc,argv,0,&io);
}

static int record_equals(unsigned int fd, const char *s)
{
        unsigned int i, n, k;
        kword_t w;
        n=(unsigned int)strlen(s);
        if(recn[fd] != 1U+(n+5U)/6U || records[fd][0] != ((1UL<<30)|n)) return 0;
        for(i=0;i<n;i+=6U) {
                w=0UL;
                for(k=0;k<6U && i+k<n;++k)
                        w|=(kword_t)(s[i+k]-040)<<(30U-6U*k);
                if(records[fd][1U+i/6U]!=w) return 0;
        }
        return 1;
}

#define CHECK(x) do { ++cases; if(!(x)) { \
        fprintf(stderr,"FAIL %u line %d: %s\n",cases,__LINE__,#x); return 1; \
        } } while(0)

int main(void)
{
        static const char *plain[]={"CMP","A","B"};
        static const char *silent[]={"CMP","-S","A","B"};
        static const char *list[]={"CMP","-L","A","B"};
        static const char *stdin1[]={"CMP","-","B"};
        static const char *stdin2[]={"CMP","A","-"};
        static const char *both[]={"CMP","-","-"};
        static const char *skip[]={"CMP","A","B","2","1"};
        static const char *skipone[]={"CMP","A","B","1"};
        static const char *skipstdin[]={"CMP","-","B","2","1"};
        static const char *skipmax[]={"CMP","A","B","68719476735"};
        static const char *overflow[]={"CMP","A","B","68719476736"};
        static const char *negative[]={"CMP","A","B","-1"};
        static const char *invalid[]={"CMP","A","B","1X"};
        static const char *empty[]={"CMP","A","B",""};
        static const char *missing[]={"CMP","A","X"};
        static const char *silentmissing[]={"CMP","-S","A","X"};
        static const char *bad[]={"CMP","-Z","A","B"};
        static const char *conflict[]={"CMP","-LS","A","B"};
        static const char *literal[]={"CMP","--","A","-B"};
        static const char *exactend[]={"CMP","A","B","67","67"};
        static const char *longflags[]={"CMP","-SSSSSSSSSSSSS","A","B"};
        static const char *badlong[]={"CMP","-SSSSSSSSZ","A","B"};
        unsigned int i;

        reset(); CHECK(run(3,plain)==0 && !outn[0] && !outn[1] && closed[1]==1 && closed[2]==1);
        reset(); data[2][16]=MAXWORD; CHECK(run(3,plain)==1 && !strcmp(output[0],"DIFFER WORD 16\r\n"));
        reset(); len[1]=0; CHECK(run(3,plain)==1 && !strcmp(output[0],"INPUT 1 EOF AT WORD 0\r\n"));
        reset(); len[2]=66; CHECK(run(3,plain)==1 && !strcmp(output[0],"INPUT 2 EOF AT WORD 66\r\n"));
        reset(); len[1]=len[2]=0; CHECK(run(3,plain)==0 && !outn[0]);
        reset(); data[2][1]=MAXWORD; data[2][32]=0; CHECK(run(4,list)==1 && !strcmp(output[0],"1 000000000001 777777777777\r\n32 000000000040 000000000000\r\n"));
        reset(); data[1][0]=MAXWORD; len[2]=1; CHECK(run(4,list)==1 && !strcmp(output[0],"0 777777777777 000000000000\r\nINPUT 2 EOF AT WORD 1\r\n"));
        reset(); CHECK(run(4,silent)==0 && !outn[0] && !outn[1]);
        reset(); data[1][0]=MAXWORD; CHECK(run(4,silent)==1 && !outn[0] && !outn[1]);
        reset(); CHECK(run(3,stdin1)==0 && !closed[0] && closed[2]==1);
        reset(); CHECK(run(3,stdin2)==0 && !closed[0] && closed[1]==1);
        reset(); CHECK(run(3,both)==2 && !opened);
        reset(); for(i=1;i<67U;++i)data[2][i]=i+1U; len[2]=66;
        CHECK(run(5,skip)==0);
        reset(); for(i=0;i<66U;++i)data[2][i]=i+1U; len[2]=66;
        CHECK(run(4,skipone)==0);
        reset(); for(i=1;i<67U;++i)data[2][i]=i+1U; len[2]=66;
        CHECK(run(5,skipstdin)==0 && !closed[0]);
        reset(); CHECK(run(5,exactend)==0);
        reset(); CHECK(run(4,skipmax)==1 && strstr(output[0],"68719476735"));
        reset(); CHECK(run(4,overflow)==2 && !opened);
        reset(); CHECK(run(4,negative)==2 && !opened);
        reset(); CHECK(run(4,invalid)==2 && !opened);
        reset(); CHECK(run(4,empty)==2 && !opened);
        reset(); CHECK(run(3,missing)==2 && closed[1]==1 && strstr(output[1],"OPEN FAILED"));
        reset(); CHECK(run(4,silentmissing)==2 && !outn[0] && !outn[1]);
        reset(); CHECK(run(4,bad)==2 && !opened);
        reset(); CHECK(run(4,conflict)==2 && !opened);
        reset(); CHECK(run(4,literal)==0);
        reset(); failread=3; CHECK(run(3,plain)==2 && closed[1]==1 && closed[2]==1);
        reset(); failread=4; CHECK(run(4,silent)==2 && !outn[0] && !outn[1]);
        reset(); failclose=3; CHECK(run(3,plain)==2 && closed[2]==1);
        reset(); failclose=4; data[2][0]=1; CHECK(run(3,plain)==2);
        reset(); failwrite=1; data[2][0]=1; CHECK(run(3,plain)==2);
        reset(); redirect[0]=1; data[2][0]=1; CHECK(run(3,plain)==1 && record_equals(0,"DIFFER WORD 0"));
        reset(); redirect[1]=1; CHECK(run(3,missing)==2 && record_equals(1,"CMP: OPEN FAILED: X"));
        reset(); redirect[0]=1; failwrite=1; data[2][0]=1; CHECK(run(3,plain)==2);
        reset(); failread=3; CHECK(run(5,skip)==2);
        reset(); redirect[0]=redirect[1]=1; CHECK(run(4,silentmissing)==2 && !recn[0] && !recn[1]);
        reset(); data[2][0]=1; CHECK(run(4,longflags)==1 && !outn[0] && !outn[1]);
        reset(); CHECK(run(4,badlong)==2 && !opened && !outn[1]);
        printf("PASS CMP V20261212-1: %u command cases\n",cases);
        return 0;
}
