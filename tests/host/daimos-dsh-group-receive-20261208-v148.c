/* Exercise the exact V148 transport and receiver, not a modeled parser. */
#include <assert.h>
#include <stdio.h>
typedef unsigned long kword_t;
#define DSH_ERROR 2
#define PF62_MAX_WORDS 528U
struct dsh_state { int unused; };
static kword_t wire[600], storage[PF62_MAX_WORDS];
static unsigned int at, length, fail_alloc, invalid, frees, executes;
static kword_t *dsh_heap_alloc(unsigned int n)
{
        assert(n && n<=PF62_MAX_WORDS);
        return fail_alloc?0:storage;
}
static void dsh_heap_free(kword_t *p) {assert(p==storage);++frees;}
static int dsys_read_words(int fd,kword_t *p,unsigned int n)
{
        unsigned int i;
        assert(fd==0);
        if(n>length-at) n=length-at;
        if(n>3U) n=3U; /* native short transfer */
        for(i=0U;i<n;++i) p[i]=wire[at++];
        return (int)n;
}
static int dsys_write_words(int fd,const kword_t *p,unsigned int n)
{(void)fd;(void)p;(void)n;assert(0);return -1;}
static int pf62_validate(const kword_t *p,unsigned int n)
{assert(p==storage && n==12U);return (int)invalid;}
static int run_records(struct dsh_state *st,const kword_t *root)
{(void)st;assert(root==storage+11U);++executes;return 7;}
#include "receive-v148.h"
static void reset(unsigned int words)
{
        unsigned int i;
        at=frees=executes=invalid=fail_alloc=0;
        length=words+1U;wire[0]=(0137UL<<18U)|words;
        for(i=1U;i<length;++i) wire[i]=i;
}
int main(void)
{
        struct dsh_state st={0};
        reset(12);assert(dsh_ir_worker_v62(&st)==7 && at==13 && executes==1 && frees==1);
        reset(12);fail_alloc=1;assert(dsh_ir_worker_v62(&st)==2 && at==13 && !executes && !frees);
        reset(528);fail_alloc=1;assert(dsh_ir_worker_v62(&st)==2 && at==529 && !executes && !frees);
        reset(12);fail_alloc=1;length=5;assert(dsh_ir_worker_v62(&st)==2 && at==5 && !executes);
        reset(12);length=5;assert(dsh_ir_worker_v62(&st)==2 && frees==1 && !executes);
        reset(12);invalid=1;assert(dsh_ir_worker_v62(&st)==2 && frees==1 && !executes);
        reset(12);++length;assert(dsh_ir_worker_v62(&st)==2 && frees==1 && !executes);
        reset(12);wire[0]=0;assert(dsh_ir_worker_v62(&st)==2 && at==1 && !frees && !executes);
        puts("V148 receive, validation and allocation refusal: 8/8 PASS");
        return 0;
}
