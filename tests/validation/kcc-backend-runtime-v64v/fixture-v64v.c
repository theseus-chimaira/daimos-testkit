/* Native backend runtime: simultaneous binary input and text/binary output. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "u.h"

static kword_t input[4], output[4], pool[3][0200];
static unsigned int in_count, in_next, out_count;
static int allocated, opened, recursion;
static char console[64];
static int console_count;

int u_s6_pack(kword_t *dst, unsigned int words, const char *src)
{
    if (!words || !src || !*src) return -1;
    dst[0]=(unsigned char)*src;
    return 0;
}
int dsys_open(kword_t *p, unsigned int f)
{
    int fd = (f & SYS_O_WRONLY) ? 4 : 3;
    int mask = 1 << (fd-3);
    (void)p;
    if (opened & mask) return -1;
    opened |= mask;
    if (fd==3) in_next=0; else out_count=0;
    return fd;
}
int dsys_close(int fd)
{
    int mask = 1 << (fd-3);
    if (fd<3 || fd>4 || !(opened & mask)) return -1;
    opened &= ~mask;
    return 0;
}
int dsys_read_words(int fd,kword_t *b,unsigned int n)
{
    unsigned int i=0;
    if(fd!=3 || !(opened & 1)) return -1;
    while(i<n && in_next<in_count) b[i++]=input[in_next++];
    return i;
}
int dsys_write_words(int fd,kword_t *b,unsigned int n)
{
    unsigned int i;
    if(fd!=4 || !(opened & 2) || n>4-out_count) return -1;
    for(i=0;i<n;++i) output[out_count++]=b[i];
    return n;
}
int dsys_readchar(int fd) { (void)fd; return EOF; }
int dsys_writechar(int fd,int ch)
{
    if ((fd!=1 && fd!=2) || console_count>=63) return -1;
    console[console_count++]=ch;
    console[console_count]=0;
    return 0;
}
kword_t dsys_seek(int fd,kword_t offset,unsigned int whence)
{
    (void)fd; (void)offset; (void)whence;
    in_next=0;
    return 0;
}
void *malloc(size_t n)
{
    int i;
    if(n>sizeof(pool[0])) return 0;
    for(i=0;i<3;++i) if(!(allocated & (1<<i))) {
        allocated |= 1<<i;
        return pool[i];
    }
    return 0;
}
void free(void *p)
{
    int i;
    for(i=0;i<3;++i) if(p==pool[i]) allocated &= ~(1<<i);
}
void *memset(void *p,int c,size_t n)
{
    unsigned char *s=p;
    while(n--) *s++=c;
    return p;
}
char *strchr(char *s,int c)
{
    while(*s && *s!=c) ++s;
    return *s==c ? (char *)s : 0;
}
static int eq(const char *a,const char *b)
{
    while(*a && *a==*b) ++a,++b;
    return *a==*b;
}
extern int kcc_native_start(int,kword_t **,kword_t **);

int main(int argc,char **argv)
{
    FILE *f,*o;
    unsigned char bytes[8];
    char fmt[32];
    int i;
    static kword_t av0[]={1,(041UL<<30)};
    static kword_t av1[]={2,(042UL<<30)|(043UL<<24)};
    static kword_t *av[]={av0,av1};
    if(recursion) {
        return argc==2 && argv[2]==0 && eq(argv[0],"A")
               && eq(argv[1],"BC") ? 0 : 1;
    }

    /* Read and write concurrently, including ninth-bit characters and
     * an embedded NUL. The last output word is partially filled. */
    input[0]=(0777UL<<27)|(0UL<<18)|(0401UL<<9)|0123UL;
    input[1]=(1UL<<27)|(2UL<<18)|(3UL<<9)|4UL;
    in_count=2;
    f=fopen("B","rb");
    o=fopen("O","wb");
    if(!f || !o) return 1;
    if(fread(bytes,2,4,f)!=4 || bytes[0]!=0777 || bytes[1]!=0 ||
       bytes[2]!=0401 || bytes[3]!=0123) return 2;
    for(i=4;i<8;++i) if(bytes[i]!=i-3) return 3;
    for(i=0;i<5;++i) if(fputc(bytes[i],o)!=bytes[i]) return 4;
    if(fread(bytes,1,1,f)!=0 || !feof(f) || ferror(f)) return 5;
    if(fclose(o) || fclose(f) || allocated || opened || out_count!=2 ||
       output[0]!=input[0] || output[1]!=(1UL<<27)) return 6;

    /* KOPT text output is still packed ASCII7, not binary. */
    o=fopen("A","w");
    if(!o || fputs("ABCDEF",o) || fclose(o) || allocated ||
       out_count!=2 ||
       output[0]!=((0101UL<<29)|(0102UL<<22)|(0103UL<<15)|
                   (0104UL<<8)|(0105UL<<1)) ||
       output[1]!=(0106UL<<29)) return 7;
#ifdef KCC_TEST_BACKEND_V64V
    /* Backend source-text input is outside the phase contract. */
    if(fopen("A","r") || opened) return 8;
#endif

    if(sprintf(fmt,"%s:%04o:%d","K",7,-2)<0 || !eq(fmt,"K:0007:-2"))
        return 9;
    if(fprintf(stderr,"%s %u","ERR",5)<0 || !eq(console,"ERR 5")) return 10;
    recursion=1;
    if(kcc_native_start(2,av,0)!=0 ||
       kcc_native_start(17,av,0)!=126 ||
       kcc_native_start(1,0,0)!=126) return 11;
    recursion=0;
    return 0;
}
