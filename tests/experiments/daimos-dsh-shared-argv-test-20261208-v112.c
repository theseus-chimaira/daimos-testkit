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
#ifdef DSH_SHARED_V112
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
static int verify(void)
{
        unsigned int i,j,n,total=0,shared;
        struct dsh_argv *v=&arena.v;
        if(v->argc!=(int)narg || v->used<0 || v->used>v->capacity || bad ||
            arena.before!=012345UL || arena.after!=076543UL)return 1;
        for(i=0;i<narg;++i) {
                n=1U+(expected[i].len+5U)/6U;shared=0U;
                if(v->index[i]<v->data || v->index[i]+n>v->data+v->used)return 2;
                if(dsh_s6_from_counted(&decoded,v->index[i]) || !dsh_s6_equal(&decoded,&expected[i]))return 3;
                for(j=0;j<i;++j) {
                        unsigned int prev=1U+(expected[j].len+5U)/6U;
                        if(v->index[i]==v->index[j]) {
                                if(!dsh_s6_equal(&expected[i],&expected[j]))
                                        return 4;
                                shared=1U;
                        } else if(v->index[i]<v->index[j]+prev &&
                            v->index[j]<v->index[i]+n)return 4;
                }
                if(!shared)total+=n;
        }
        if(total!=(unsigned int)v->used)return 5;
#ifdef DSH_SHARED_V112
        {
                unsigned int extra=0;
                for(i=0;i<narg;++i)
                        for(j=0;j<i;++j)
                                if(v->index[i]==v->index[j]) {
                                        ++extra;
                                        break;
                                }
                if(v->shared!=extra)return 26;
        }
#endif
        return 0;
}
static void make(unsigned int len)
{
        unsigned int j;
        dsh_s6_clear(&word);
        for(j=0;j<len;++j)dsh_s6_append(&word,040+(int)rnd(64U));
}
static int insert_word(unsigned int slot)
{
        unsigned int j;
        if(dsh_argv_insert(&arena.v,(int)slot,&word))return 1;
        for(j=narg;j>slot;--j)expected[j]=expected[j-1U];
        expected[slot]=word;++narg;
        return verify();
}
static int insert(unsigned int slot,unsigned int len)
{
        make(len);
        return insert_word(slot);
}
static int erase(unsigned int slot)
{
        unsigned int j;
        dsh_argv_erase(&arena.v,(int)slot);--narg;
        for(j=slot;j<narg;++j)expected[j]=expected[j+1U];
        return verify();
}
static void reset(void)
{
        arena.before=012345UL;arena.after=076543UL;
        dsh_argv_init(&arena.v);narg=0U;
}
static void release(void)
{
        if(arena.v.data!=arena.v.local)dsh_heap_free(arena.v.data);
}
int main(void)
{
        unsigned int mode,i;
        kword_t *base=(kword_t *)&arena.v;
        if((kword_t *)&arena.v.data!=base ||
            (kword_t *)&arena.v.used!=base+1U ||
            (kword_t *)&arena.v.capacity!=base+2U ||
            (kword_t *)&arena.v.argc!=base+3U ||
            (kword_t *)&arena.v.index[0]!=base+4U ||
            arena.v.local!=base+28U)return 12;
        for(mode=0;mode<2U;++mode) {
                allow_grow=mode;reset();
                for(i=0;i<24U;++i)if(insert(rnd(narg+1U),i==0U?0U:64U))return 1;
                if(dsh_argv_insert(&arena.v,0,&word)!=-1 || verify())return 2;
                for(i=0;i<24U;++i)if(erase(rnd(narg)))return 3;
                for(i=0;i<144U;++i) {
                        if(narg==0U || (narg<24U && rnd(3U)!=0U)) {
                                if(insert(rnd(narg+1U),rnd(65U)))return 4;
                        } else if(erase(rnd(narg)))return 5;
                }
                release();if(live || bad)return 6;
        }
        reset();if(insert(0,64U)||insert(1,64U))return 7;
        refuse=1U;make(64U);
        if(dsh_argv_insert(&arena.v,1,&word)!=-1 || arena.v.used!=24 || live || bad)return 8;
        refuse=0U;release();
        reset();allow_grow=0U;
        for(i=0;i<4U;++i)if(insert(i,64U))return 9;
        refuse=1U;make(64U);
        if(dsh_argv_insert(&arena.v,0,&word)!=-1 || arena.v.used!=48 || live!=1U || bad)return 10;
        refuse=0U;release();
        if(live || bad)return 11;
        /* Repeated long values at arbitrary logical positions. Mutation
         * of the original input must not affect stored argument values. */
        reset();make(64U);
        for(i=0;i<24U;++i)
                if(insert_word(rnd(narg+1U)))return 13;
#ifdef DSH_SHARED_V112
        if(arena.v.used!=12 || arena.v.data!=arena.v.local || live)return 14;
#endif
        make(64U);
        if(verify())return 15;
        if(erase(0U) || erase(narg-1U))return 16;
        /* Interleave unique and shared records, including moving growth
         * and physical erase below several shared indices. */
        if(insert_word(0U) || insert(1U,63U))return 17;
        if(erase(0U) || erase(0U))return 18;
        for(i=0;i<24U && narg;++i)
                if(erase(rnd(narg)))return 19;
        release();
        if(live || bad)return 20;
        reset();allow_grow=0U;
        if(insert(0U,64U) || insert(1U,64U))return 21;
        word=expected[0];
#ifdef DSH_SHARED_V112
        refuse=1U;
#endif
        if(insert_word(1U))return 22;
        refuse=0U;
        if(insert(0U,64U) || insert(0U,64U) || insert(0U,64U))return 23;
        if(erase(0U) || erase(0U) || erase(0U) || erase(0U))return 24;
        release();
        return live || bad ? 25:0;
}
