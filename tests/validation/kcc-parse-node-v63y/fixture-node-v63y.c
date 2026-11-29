/* Native compact NODE layout and allocation boundary regression. */
#include "cc.h"
#include <stdlib.h>
#include <string.h>
NODE nodes[MAXNODE];
TYPE *typeptr[TS_MAX];
static TYPE typ;
static INT pool[1600];
static unsigned used, allocs, frees;
static NODE *saved[205];
void *calloc(size_t n,size_t size)
{
    unsigned words=(n*size+sizeof(INT)-1)/sizeof(INT);
    INT *p=pool+used;
    unsigned i;
    if(words>1600-used) return 0;
    for(i=0;i<words;++i) p[i]=0;
    used+=words;
    ++allocs;
    return p;
}
void free(void *p) { if(p) ++frees; }
void *memcpy(void *dst,void *src,size_t n)
{
    char *d=dst;
    const char *s=src;
    while(n--) *d++=*s++;
    return dst;
}
void efatal(char *fmt,...) { (void)fmt; exit(99); }
int main(void)
{
    unsigned i;
    if(sizeof(NODE)!=6*sizeof(INT)) return 1;
    inttype=&typ;
    for(i=0;i<205;++i) {
        NODE *n=ndeficonst((INT)i+123);
        saved[i]=n;
        if(n->Nop!=N_ICONST || n->Ntype!=&typ ||
           n->Niconst!=(INT)i+123 ||
           nodeidx(n)!=(int)(i<99 ? i : i+1)) return 2;
    }
    if(allocs!=2 || used!=1404) return 3;
    for(i=0;i<205;++i)
        if(saved[i]->Niconst!=(INT)i+123) return 4;
    nodeinit();
    if(frees!=2 || ndeficonst(9)!=nodes) return 5;
    return 0;
}
