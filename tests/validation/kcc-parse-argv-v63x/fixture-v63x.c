/* Validate the actual native startup adapter, exact allocation size,
 * full argument bounds, writable storage and allocation failure. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "u.h"
static kword_t pool[420], records[16][18];
static kword_t *args[16];
static unsigned int requested;
static int allocated, fail_alloc, calls, mode, nested;
void *malloc(size_t n)
{
    requested=n;
    if (allocated || fail_alloc || n>sizeof(pool)) return 0;
    allocated=1;
    return pool;
}
void free(void *p) { if(p==pool) allocated=0; }
void *memset(void *p,int c,size_t n)
{
    unsigned char *s=p;
    while(n--) *s++=c;
    return p;
}
char *strchr(char *s,int c)
{
    while(*s && *s!=c) ++s;
    return *s==c ? s : 0;
}
int u_s6_pack(kword_t *p,unsigned int n,const char *s)
{ (void)p;(void)n;(void)s;return -1; }
int dsys_open(kword_t *p,unsigned int f)
{ (void)p;(void)f;return -1; }
int dsys_close(int fd) { (void)fd;return -1; }
int dsys_read_words(int fd,kword_t *b,unsigned int n)
{ (void)fd;(void)b;(void)n;return -1; }
int dsys_write_words(int fd,kword_t *b,unsigned int n)
{ (void)fd;(void)b;(void)n;return -1; }
int dsys_readchar(int fd) { (void)fd;return -1; }
int dsys_writechar(int fd,int ch) { (void)fd;(void)ch;return -1; }
extern int kcc_native_start(int,kword_t **,kword_t **);
int main(int argc,char **argv)
{
    int i,j;
    if(nested) {
        ++calls;
        if(argv[argc]!=0) return 101;
        if(mode==0) {
            if(argc!=0 || allocated) return 102;
        } else if(mode==1) {
            if(argc!=3 || requested!=5 || !allocated ||
               argv[0][0]!='A' || argv[0][1] ||
               argv[1][0]!='B' || argv[1][1] ||
               argv[2][0]) return 103;
            argv[0][0]='Z';
            if(argv[1][0]!='B') return 104;
            argv[0]=0; /* main may modify the vector */
        } else {
            if(argc!=16 || requested!=1648 || !allocated) return 105;
            for(i=0;i<16;++i) {
                for(j=0;j<102;++j)
                    if(argv[i][j]!='A'+i) return 106;
                if(argv[i][102]) return 107;
            }
        }
        return 42;
    }
    nested=1;
    if(kcc_native_start(0,0,0)!=42 || calls!=1 || allocated) return 1;
    mode=1;
    for(i=0;i<16;++i) args[i]=records[i];
    records[0][0]=1; records[0][1]=041UL<<30;
    records[1][0]=1; records[1][1]=042UL<<30;
    records[2][0]=0;
    if(kcc_native_start(3,args,0)!=42 || calls!=2 || allocated) return 2;
    fail_alloc=1;
    if(kcc_native_start(3,args,0)!=126 || calls!=2 || allocated) return 3;
    fail_alloc=0;
    records[2][0]=103; requested=0;
    if(kcc_native_start(3,args,0)!=126 || requested || allocated) return 4;
    args[2]=0;
    if(kcc_native_start(3,args,0)!=126 || requested || allocated) return 5;
    args[2]=records[2];
    if(kcc_native_start(17,args,0)!=126 || kcc_native_start(-1,args,0)!=126 ||
       kcc_native_start(1,0,0)!=126 || requested || allocated) return 6;
    mode=2;
    for(i=0;i<16;++i) {
        records[i][0]=102;
        for(j=1;j<18;++j) {
            unsigned int k;
            kword_t v=0;
            for(k=0;k<6;++k) v=(v<<6)|(041U+i);
            records[i][j]=v;
        }
    }
    if(kcc_native_start(16,args,0)!=42 || calls!=3 || allocated) return 7;
    return 0;
}
