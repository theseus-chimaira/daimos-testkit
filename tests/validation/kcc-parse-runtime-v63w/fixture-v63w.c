/* Exercise the actual native bootstrap with in-memory syscall fixtures.
 * Run the same fixture with full and parser-specialized runtime objects.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "u.h"

static kword_t input[4], output[4], pool[0200];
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
    (void)p; (void)f;
    if (opened) return -1;
    opened=1;
    in_next=out_count=0;
    return 3;
}
int dsys_close(int fd)
{
    if (fd!=3 || !opened) return -1;
    opened=0;
    return 0;
}
int dsys_read_words(int fd,kword_t *b,unsigned int n)
{
    unsigned int i=0;
    if(fd!=3 || !opened) return -1;
    while(i<n && in_next<in_count) b[i++]=input[in_next++];
    return i;
}
int dsys_write_words(int fd,kword_t *b,unsigned int n)
{
    unsigned int i;
    if(fd!=3 || !opened || n>4-out_count) return -1;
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
    if (allocated || n>sizeof(pool)) return 0;
    allocated=1;
    return pool;
}
void free(void *p)
{
    if(p==pool) allocated=0;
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
    FILE *f;
    char fmt[32];
    int i;
    static kword_t av0[]={1,(041UL<<30)};
    static kword_t av1[]={2,(042UL<<30)|(043UL<<24)};
    static kword_t *av[]={av0,av1};
    if(recursion) {
        return argc==2 && argv[2]==0 && eq(argv[0],"A")
               && eq(argv[1],"BC") ? 0 : 1;
    }

    /* Read two words including ninth-bit characters and embedded NUL. */
    input[0]=(0777UL<<27)|(0UL<<18)|(0401UL<<9)|0123UL;
    input[1]=(1UL<<27)|(2UL<<18)|(3UL<<9)|4UL;
    in_count=2;
    f=fopen("B","rb");
    if(!f || getc(f)!=0777 || getc(f)!=0 || getc(f)!=0401 ||
       getc(f)!=0123) return 1;
    for(i=1;i<=4;++i) if(getc(f)!=i) return 2;
    if(getc(f)!=EOF || !feof(f) || ferror(f) || fclose(f) || allocated)
        return 3;

    /* Binary output, including a short final word. */
    f=fopen("B","wb");
    if(!f) return 4;
    for(i=1;i<=5;++i) if(fputc(i,f)!=i) return 5;
    if(fclose(f) || allocated || out_count!=2 ||
       output[0]!=((1UL<<27)|(2UL<<18)|(3UL<<9)|4UL) ||
       output[1]!=(5UL<<27)) return 6;

    /* Packed ASCII argument file. */
    input[0]=(0101UL<<29)|(040UL<<22)|(0102UL<<15)|(012UL<<8);
    in_count=1;
    f=fopen("A","r");
    if(!f || getc(f)!='A' || getc(f)!=' ' || getc(f)!='B' ||
       getc(f)!='\n' || getc(f)!=EOF || !feof(f) || fclose(f)) return 7;

    /* S6REC text argument file, including its synthesized newline. */
    input[0]=(1UL<<30)|2UL;
    input[1]=(041UL<<30)|(042UL<<24);
    in_count=2;
    f=fopen("S","r");
    if(!f || getc(f)!='A' || getc(f)!='B' || getc(f)!='\n' ||
       getc(f)!=EOF || !feof(f) || fclose(f) || allocated) return 8;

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
