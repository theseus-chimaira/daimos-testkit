/* Exercise the exact V149 transport and receiver, not a modeled parser. */
#include <assert.h>
#include <stdio.h>
typedef unsigned long kword_t;
#define DSH_ERROR 2
#define SYS_WRITE_PIPE_NOEVENT 01000000U
#define PF62_MAX_WORDS 528U
struct dsh_state { int unused; };
static kword_t wire[600], storage[PF62_MAX_WORDS];
static unsigned int at, length, fail_alloc, invalid, frees, executes;
static unsigned int written, write_calls, write_refuse;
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
{
        unsigned int i;
        assert(fd==3 && (n&SYS_WRITE_PIPE_NOEVENT));
        n&=0777777U;
        assert(n);
        ++write_calls;
        if(write_refuse && write_calls==2U) return -1;
        if(n>3U) n=3U;
        for(i=0U;i<n;++i) assert(p[i]==wire[written+i]);
        written+=n;
        return (int)n;
}
static int pf62_validate(const kword_t *p,unsigned int n)
{assert(p==storage && n==12U);return (int)invalid;}
static int run_records(struct dsh_state *st,const kword_t *root)
{(void)st;assert(root==storage+11U);++executes;return 7;}
#include "receive-v149.h"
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
        reset(12);written=write_calls=write_refuse=0;
        assert(transfer(3,wire,12,1)==0 && written==12 && write_calls==4);
        written=write_calls=0;write_refuse=1;
        assert(transfer(3,wire,12,1)==-1 && written==3 && write_calls==2);
        puts("V149 receive and explicit nonfatal control write: 10/10 PASS");
        return 0;
}
