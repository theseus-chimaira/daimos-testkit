/* Compare the actual V66 and V69 C path/alias routines. This fixture
 * deliberately refuses in-place heap growth to exercise index rebasing.
 */
#include "dsh.h"
#include "dsh_heap.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#define CHECK(e) do { if(!(e)) { fprintf(stderr,"FAIL line %d: %s\n",__LINE__,#e); exit(1); } } while(0)
static unsigned int owners;
kword_t *dsh_heap_alloc(unsigned int n)
{
        kword_t *p=calloc(n,sizeof(*p));
        if(p)++owners;
        return p;
}
int dsh_heap_grow(kword_t *p,unsigned int n)
{
        (void)p;(void)n;
        return 0;
}
void dsh_heap_free(kword_t *p)
{
        if(p){CHECK(owners);--owners;free(p);}
}
#include "packed-functions-v69.inc"

static void fill(struct dsh_s6 *s,unsigned int n,int tail)
{
        unsigned int i;
        dsh_s6_clear(s);
        for(i=0U;i<n;++i)
                CHECK(!dsh_s6_append(s,i+1U==n?tail:'A'+(int)(i%26U)));
}

int main(void)
{
        struct dsh_s6 p,n,a,b,d;
        struct dsh_mask mask;
        kword_t rec[DSH_S6_MAX_WORDS+1U];
        struct dsh_state st;
        struct dsh_alias alias;
        struct dsh_argv v,w;
        struct dsh_mask vm[DSH_MAX_ARGS],wm[DSH_MAX_ARGS];
        unsigned int i,j,k,l,t,tests=0U,alias_tests=0U;
        int x,y;
        for(i=0U;i<=64U;++i)for(j=0U;j<=64U;++j)
        for(t=0U;t<2U;++t) {
                fill(&p,i,t?'/':'B');fill(&n,j,'C');
                x=ref_make_path(&a,&p,0U,i,&n);
                y=dsh_make_path(&b,&p,0U,i,&n);
                CHECK(x==y && dsh_s6_equal(&a,&b));
                a=p;b=p;
                x=ref_path_join(&a,&a,&n);
                y=dsh_path_join(&b,&b,&n);
                CHECK(x==y && dsh_s6_equal(&a,&b));
                tests+=2U;
        }
        /* Every SIXBIT digit at every position, quoted and unquoted.
         * Position 32 crosses the shell's mask lane boundary. */
        for(i=0U;i<64U;++i)for(j=0U;j<64U;++j)
        for(t=0U;t<2U;++t) {
                dsh_s6_clear(&d);
                dsh_mask_clear(&mask);
                for(k=0U;k<64U;++k)
                        CHECK(!dsh_s6_append(&d,k==i?(int)j+040:'A'));
                if(t)dsh_mask_set(&mask,i);
                CHECK(!dsh_s6_pack(&d,rec,DSH_S6_MAX_WORDS+1U));
                CHECK(ref_has_wild(&d,&mask)==dsh_has_wild(rec,&mask));
                ++tests;
        }
        memset(&st,0,sizeof(st));
        st.aliases[0]=&alias;
        fill(&alias.name,1U,'X');
        for(i=1U;i<=DSH_MAX_ARGS;++i)
        for(j=0U;j<=24U;++j)for(t=0U;t<2U;++t) {
                dsh_s6_clear(&alias.value);
                for(k=0U;k<j;++k) {
                        CHECK(!dsh_s6_append(&alias.value,' '));
                        if(t && k%3U==0U)
                                CHECK(!dsh_s6_append(&alias.value,' '));
                        CHECK(!dsh_s6_append(&alias.value,k%2U?'*':'A'));
                }
                dsh_argv_init(&v);dsh_argv_init(&w);
                for(k=0U;k<i;++k) {
                        if(!k)d=alias.name;
                        else fill(&d,1U+((k*7U)%64U),'?');
                        CHECK(!dsh_argv_insert(&v,k,&d));
                        CHECK(!dsh_argv_insert(&w,k,&d));
                        dsh_mask_clear(vm+k);
                        dsh_mask_set(vm+k,k);
                        wm[k]=vm[k];
                }
                x=ref_alias_expand(&st,&v,vm);
                y=dsh_alias_expand(&st,&w,wm);
                CHECK(x==y);
                if(!x) {
                        CHECK(v.argc==w.argc && v.used==w.used);
                        for(k=0U;k<v.argc;++k) {
                                CHECK(!dsh_s6_from_counted(&a,v.index[k]));
                                CHECK(!dsh_s6_from_counted(&b,w.index[k]));
                                CHECK(dsh_s6_equal(&a,&b));
                                for(l=0U;l<64U;++l)
                                        CHECK(dsh_mask_test(vm+k,l)==dsh_mask_test(wm+k,l));
                        }
                }
                if(v.data!=v.local)dsh_heap_free(v.data);
                if(w.data!=w.local)dsh_heap_free(w.data);
                CHECK(!owners);
                ++alias_tests;
        }
        printf("PASS %u path/wildcard and %u alias comparisons\n",tests,alias_tests);
        return 0;
}
