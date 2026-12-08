/* Native one-word variable descriptors: real assembly routines, bounded
 * allocator with ownership checks and an injectable allocation failure. */
#include "dsh.h"

#define SLOTS 66U
static kword_t pool[SLOTS][22];
static unsigned int allocated[SLOTS], live, refuse, bad_free;
struct dsh_s6 dsh_var_scratch;
kword_t __test_exit;
static struct dsh_state state;
static struct dsh_s6 name, value;

kword_t *dsh_heap_alloc(unsigned int words)
{
        unsigned int i;
        if (refuse || !words || words > 22U)
                return 0;
        for (i = 0U; i < SLOTS; ++i)
                if (!allocated[i]) {
                        allocated[i] = words;
                        ++live;
                        return pool[i];
                }
        return 0;
}

void dsh_heap_free(kword_t *p)
{
        unsigned int i;
        if (!p)
                return;
        for (i = 0U; i < SLOTS; ++i)
                if (p == pool[i] && allocated[i]) {
                        allocated[i] = 0U;
                        --live;
                        return;
                }
        ++bad_free;
}

static void fill(struct dsh_s6 *s, unsigned int n, int ch)
{
        unsigned int i;
        dsh_s6_clear(s);
        for (i = 0U; i < n; ++i)
                (void)dsh_s6_append(s, ch);
}

static int same(const struct dsh_s6 *a, const struct dsh_s6 *b)
{
        unsigned int i;
        if (!a || a->len != b->len)
                return 0;
        for (i = 0U; i < a->len; ++i)
                if (dsh_s6_get(a, i) != dsh_s6_get(b, i))
                        return 0;
        return 1;
}

/* Each lookup input is a counted token, with arbitrary alignment and
 * dirty trailing bits. Compare against independent expected value. */
extern const struct dsh_s6 *dsh_var_get_range(const struct dsh_state *,
    const kword_t *, int, int);
static struct dsh_s6 input;
static kword_t record[14];
static int range(unsigned int first,unsigned int len,int miss)
{
        unsigned int i;
        const struct dsh_s6 *got;
        dsh_s6_clear(&input);
        for(i=0;i<first;++i)dsh_s6_append(&input,'Z');
        for(i=0;i<len;++i)dsh_s6_append(&input,miss?'B':'A');
        if(input.len<64U)dsh_s6_append(&input,'X');
        record[0]=012345UL; record[13]=076543UL;
        if(dsh_s6_pack(&input,record+1,12U))return 1;
        record[1]|=1UL<<18U;
        /* Poison the scratch each time to exercise tail canonicality. */
        dsh_var_scratch.len=64U;
        for(i=0;i<11U;++i)dsh_var_scratch.words[i]=0777777777777UL;
        got=dsh_var_get_range(&state,record+1,(int)first,(int)(first+len));
        if(miss || !len) { if(got)return 2; }
        else {
                fill(&value,len-1U,'V');
                if(!same(got,&value))return 3;
                for(i=(value.len+5U)/6U;i<11U;++i)if(got->words[i])return 4;
        }
        if(record[0]!=012345UL || record[13]!=076543UL)return 5;
        return 0;
}
int main(void)
{
        unsigned int i,j;
        for(i=1;i<=64U;++i) {
                fill(&name,i,'A');fill(&value,i-1U,'V');
                if(dsh_var_set(&state,&name,&value,0))return 1;
        }
        for(i=0;i<6U;++i)for(j=0;j+i<=64U;++j) {
                if(range(i,j,0)||range(i,j,1))return 2;
        }
        if(dsh_var_get_range(&state,record+1,-1,1) ||
            dsh_var_get_range(&state,record+1,0,65) ||
            dsh_var_get_range(&state,record+1,3,2))return 3;
        if(live!=64U || bad_free)return 4;
        return 0;
}
