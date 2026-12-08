/* Native regression of the exact extracted V100b/V101 function store.
 * Validate descriptor-derived body ownership and replacement limits. */
#include "dsh.h"
#include "dsh_heap.h"
#include "daimos-dsh-flat-arena-20261207-v63.h"
#include "function-body-v101.h"
kword_t __test_exit;
static struct dsh_state state;
static kword_t pool[6][26];
static unsigned int allocated[6], live, refuse, bad;
static struct dsh_s6 name;
static kword_t def[24];
static kword_t header(int type,unsigned int span,unsigned int count,unsigned int argc)
{
        return (kword_t)type|((kword_t)span<<5U)|((kword_t)count<<15U)|((kword_t)argc<<20U);
}
kword_t *dsh_heap_alloc(unsigned int n)
{
        unsigned int i;
        if(refuse || !n || n>24U)return 0;
        for(i=0;i<6U;++i)if(!allocated[i]) {
                allocated[i]=n;++live;
                pool[i][0]=012345UL;pool[i][25]=076543UL;
                return pool[i]+1;
        }
        return 0;
}
void dsh_heap_free(kword_t *p)
{
        unsigned int i;
        for(i=0;i<6U;++i)if(p==pool[i]+1 && allocated[i]) {
                if(pool[i][0]!=012345UL || pool[i][25]!=076543UL)++bad;
                allocated[i]=0;--live;return;
        }
        ++bad;
}
static void key(int ch,unsigned int n)
{
        unsigned int i;
        dsh_s6_clear(&name);
        for(i=0;i<n;++i)dsh_s6_append(&name,ch);
}
static int define(int ch,unsigned int len,unsigned int nodes)
{
        unsigned int i,n;
        key(ch,len);n=1U+(len+5U)/6U;
        if(dsh_s6_pack(&name,def,n))return DSH_ERROR;
        def[n]=header(DSH_N_EMPTY,1U,1U,0U);
        for(i=1;i<nodes;++i)def[n+i]=header(DSH_N_GROUP,i+1U,i+1U,0U);
        def[n+nodes]=header(DSH_N_DEF,n+nodes+1U,nodes+1U,1U);
        return dsh_define_function(&state,def+n+nodes);
}
static int check(int ch,unsigned int len,unsigned int nodes)
{
        const struct dsh_function_store *fn;
        const kword_t *root,*start;
        unsigned int i,j,n;
        key(ch,len);fn=test_find(&name);
        if(!nodes)return fn!=0;
        if(!fn || !dsh_s6_equal_record(&name,fn->name))return 1;
        root=fn->name-1;start=PF62_START(root);
        if(PF62_COUNT(*root)!=nodes || PF62_SPAN(*root)!=nodes)return 2;
        for(i=0;i<nodes;++i)if(start[i]!=header(i?DSH_N_GROUP:DSH_N_EMPTY,i+1U,i+1U,0U))return 3;
        n=nodes+1U+(len+5U)/6U;
        for(j=0;j<6U;++j)if(start==pool[j]+1 && allocated[j]==n)return 0;
        return 4;
}
int main(void)
{
        unsigned int i;
        /* A failed insertion must not leave a hole in the dense prefix. */
        refuse=1;
        if(define('X',1,1)!=DSH_ERROR || live || check('X',1,0))return 8;
        refuse=0;
        if(define('A',1,1)||define('B',6,1)||define('C',7,1)||define('D',64,1))return 1;
        if(live!=4U || dsh_function_nodes_used!=4U || define('E',1,1)!=DSH_ERROR)return 2;
        if(define('A',1,5)||check('A',1,5)||dsh_function_nodes_used!=8U)return 3;
        if(define('B',6,2)!=DSH_ERROR || check('B',6,1))return 4;
        state.call_depth=1;
        if(define('A',1,1)!=DSH_ERROR || check('A',1,5))return 5;
        state.call_depth=0;refuse=1;
        if(define('A',1,1)!=DSH_ERROR || check('A',1,5))return 6;
        refuse=0;
        for(i=0;i<96U;++i) {
                unsigned int n=1U+i%5U;
                if(define('A',1,n)||check('A',1,n)||check('B',6,1)||
                    check('C',7,1)||check('D',64,1)||check('E',1,0)||
                    dsh_function_nodes_used!=n+3U || live!=4U || bad)return 7;
        }
        return 0;
}
