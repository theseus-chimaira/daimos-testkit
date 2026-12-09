/* Native packed argument arena: independent logical vector oracle,
 * allocation ownership, growth, refusal, erase and insertion order. */
#include "dsh.h"
#include "dsh_heap.h"
#define LOCAL_WORDS 24U
struct dsh_argv {
        kword_t *data;
        int used, capacity, argc;
        kword_t *index[DSH_MAX_ARGS];
        kword_t local[LOCAL_WORDS];
        unsigned int shared;
};
typedef char arena_layout[sizeof(struct dsh_argv)==53U*sizeof(kword_t)?1:-1];
extern void dsh_argv_init(struct dsh_argv *);
extern int dsh_argv_insert(struct dsh_argv *,int,const struct dsh_s6 *);
extern void dsh_argv_erase(struct dsh_argv *,int);
#ifdef DSH_SHARED_V109
extern int dsh_argv_insert_shared_v109(struct dsh_argv *,int,const struct dsh_s6 *);
extern void dsh_argv_erase_shared_v109(struct dsh_argv *,int);
#define dsh_argv_insert dsh_argv_insert_shared_v109
#define dsh_argv_erase dsh_argv_erase_shared_v109
#elif defined(DSH_SHARED_V112)
extern int dsh_argv_insert_shared_v112(struct dsh_argv *,int,const struct dsh_s6 *);
extern void dsh_argv_erase_shared_v112(struct dsh_argv *,int);
#define dsh_argv_insert dsh_argv_insert_shared_v112
#define dsh_argv_erase dsh_argv_erase_shared_v112
#endif
kword_t __test_exit;
static kword_t pool[3][322];
static unsigned int allocated[3], refuse, allow_grow, live, bad;
static struct { kword_t before; struct dsh_argv v; kword_t after; } arena;
static struct dsh_s6 expected[DSH_MAX_ARGS], word, decoded;
static unsigned int narg, seed=87U;
static unsigned int rnd(unsigned int n)
{
        seed=(seed*25173U+13849U)&0177777U;
        return (seed>>5U)%n;
}
kword_t *dsh_heap_alloc(unsigned int n)
{
        unsigned int i;
        if(refuse || !n || n>320U)return 0;
        for(i=0;i<3U;++i)if(!allocated[i]) {
                allocated[i]=n;++live;
                pool[i][0]=012345UL;pool[i][321]=076543UL;
                return pool[i]+1;
        }
        return 0;
}
int dsh_heap_grow(kword_t *p,unsigned int n)
{
        unsigned int i;
        for(i=0;i<3U;++i)if(p==pool[i]+1 && allocated[i]) {
                if(refuse || !allow_grow || n>320U)return 0;
                allocated[i]=n;return 1;
        }
        ++bad;return 0;
}
void dsh_heap_free(kword_t *p)
{
        unsigned int i;
        for(i=0;i<3U;++i)if(p==pool[i]+1 && allocated[i]) {
                if(pool[i][0]!=012345UL || pool[i][321]!=076543UL)++bad;
                allocated[i]=0;--live;return;
        }
        ++bad;
}
/* Identical oracle for all variants; do not compare reference counts
 * in this timing fixture. Each operation operates on prebuilt values. */
int main(void)
{
        unsigned int i,j,round;
        struct dsh_argv *v=&arena.v;
        for(i=0;i<24U;++i) {
                dsh_s6_clear(&expected[i]);
                for(j=0;j<64U;++j) {
                        int c='A'+(int)(j%26U);
#if DSH_BENCH_MODE==1
                        if(j==0U)c='A'+(int)i;
#elif DSH_BENCH_MODE==2
                        if(j==63U)c='A'+(int)i;
#endif
                        if(dsh_s6_append(&expected[i],c))return 1;
                }
        }
        allow_grow=1U;
        for(round=0;round<12U;++round) {
                dsh_argv_init(v);
                for(i=0;i<24U;++i)
                        if(dsh_argv_insert(v,(int)i,&expected[i]))return 2;
                if(v->argc!=24)return 3;
                for(i=0;i<24U;++i)
                        if(dsh_s6_from_counted(&decoded,v->index[i]) ||
                            !dsh_s6_equal(&decoded,&expected[i]))return 4;
                for(i=0;i<24U;++i)dsh_argv_erase(v,0);
                if(v->argc || v->used)return 5;
                if(v->data!=v->local)dsh_heap_free(v->data);
                if(live || bad)return 6;
        }
        return 0;
}
