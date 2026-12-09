/* Native expansion differential. Actual V100 expansion and actual
 * V108/V114 argv loop; mock only variable lookup, heap and the
 * downstream alias/glob boundary. Live probes exercise the latter. */
#include "dsh.h"
#include "dsh_lex.h"
#include "dsh_heap.h"
#include "daimos-dsh-flat-arena-20261207-v63.h"
#include "argv-under-test.h"

kword_t __test_exit;
static struct dsh_state state;
static struct dsh_s6 var, decoded, expected[24];
static struct dsh_mask expected_masks[24];
static struct dsh_token token;
static kword_t body[384], pool[3][322];
static unsigned int allocated[3], live, bad, allow_grow;
static int argc_expected, subst_count, mode, lookups;

kword_t *dsh_heap_alloc(unsigned int n)
{
        int i;
        if(!n || n>320U)return 0;
        for(i=0;i<3;++i)if(!allocated[i]) {
                allocated[i]=n;++live;
                pool[i][0]=012345UL;pool[i][321]=076543UL;
                return pool[i]+1;
        }
        return 0;
}
int dsh_heap_grow(kword_t *p,unsigned int n)
{
        int i;
        for(i=0;i<3;++i)if(p==pool[i]+1 && allocated[i]) {
                if(!allow_grow || n>320U)return 0;
                allocated[i]=n;return 1;
        }
        ++bad;return 0;
}
void dsh_heap_free(kword_t *p)
{
        int i;
        for(i=0;i<3;++i)if(p==pool[i]+1 && allocated[i]) {
                if(pool[i][0]!=012345UL || pool[i][321]!=076543UL)++bad;
                allocated[i]=0;--live;return;
        }
        ++bad;
}
const struct dsh_s6 *dsh_var_get_range(const struct dsh_state *s,
    const kword_t *p,int first,int last)
{
        (void)s;
        ++lookups;
        return last-first==1 && dsh_record_get(p,first)=='A' ? &var : 0;
}
int dsys_getpid(void) { return 123; }

static int dsh_capture_subst(struct dsh_state *st,const kword_t *p,
    struct dsh_s6 *out)
{
        (void)st;(void)p;
        ++subst_count;
        dsh_s6_clear(out);
        return dsh_s6_append(out,'S');
}
static int dsh_alias_expand(struct dsh_state *st,struct dsh_argv *v)
{
        (void)st;(void)v;
        return 0;
}
static int dsh_glob_argv(struct dsh_argv *v,const struct dsh_mask *m,
    int inserted)
{
        int i;
        if(inserted || v->argc!=argc_expected)return -1;
        for(i=0;i<argc_expected;++i) {
                if(dsh_s6_from_counted(&decoded,v->index[i]) ||
                    !dsh_s6_equal(&decoded,&expected[i]) ||
                    m[i].bits[0]!=expected_masks[i].bits[0] ||
                    m[i].bits[1]!=expected_masks[i].bits[1])return -1;
        }
        return 0;
}
#include "expand-under-test.h"

static int run_case(int selected)
{
        struct dsh_argv v;
        const kword_t *paths;
        int i,j,n=0,rc,flags=0;
        mode=selected;
        argc_expected=24;
        dsh_s6_clear(&var);
        for(i=0;i<(mode==1 || mode==5 ? 63:64);++i)
                dsh_s6_append(&var,mode==2 || mode==3 ? '*':'Z');
        for(i=0;i<24;++i) {
                dsh_token_clear(&token);token.type=DSH_T_WORD;
                if((mode==1 || (mode==5 && i>=8)) && i)
                        dsh_s6_append(&token.text,'A'+i-1);
                dsh_s6_append(&token.text,'$');
                dsh_s6_append(&token.text,'A');
                if(mode==3) {
                        dsh_mask_set(&token.quote_mask,0);
                        dsh_mask_set(&token.quote_mask,1);
                }
                (void)dsh_record_pack(&token,body+n);
                if(mode==4 && i==12) {
                        dsh_s6_clear(&expected[i]);
                        dsh_s6_append(&expected[i],'S');
                        dsh_mask_clear(&expected_masks[i]);
                } else if(dsh_expand_record(&state,body+n,&expected[i],&expected_masks[i]))
                        return 1;
                n+=dsh_record_words(body+n);
        }
        if(mode==4)flags=DSH_SUBST_ARG|(12<<4);
        body[n]=(kword_t)DSH_N_SIMPLE|((kword_t)(n+1)<<5)|
            (1UL<<15)|(24UL<<20)|((kword_t)flags<<25);
        dsh_argv_init(&v);subst_count=lookups=0;
        allow_grow=0U; /* Force moving arena growth in the mixed case. */
        rc=dsh_expand_node_argv(&state,body+n,&v,&paths);
        if(rc || paths!=body+n || subst_count!=(mode==4))return 2;
        if(v.index[0]==v.index[1])return 3;
#ifdef DSH_REUSE_V114
        if(mode==0 || mode==3) {
                if(v.used!=24 || live || lookups!=2)return 4;
        } else if(mode==5) {
                if(v.index[1]!=v.index[7] || lookups!=18)return 5;
        } else if(lookups!=(mode==4?23:24))return 6;
#endif
        /* Shared records cannot be physically erased by alias/glob:
         * command has unique ownership, and shared operands are
         * non-wild under their own identical quote masks. */
        for(i=0;i<v.argc;++i) {
                int wild=dsh_has_wild(v.index[i],&expected_masks[i]);
                for(j=0;j<i;++j)
                        if(v.index[i]==v.index[j] && (j==0 || wild))
                                return 7;
        }
        dsh_argv_erase(&v,0);
        for(i=0;i<v.argc;++i)
                if(dsh_s6_from_counted(&decoded,v.index[i]) ||
                    !dsh_s6_equal(&decoded,&expected[i+1]))return 8;
        if(v.data!=v.local)dsh_heap_free(v.data);
        return live || bad ? 9:0;
}
int main(void)
{
        int i,rc;
        for(i=0;i<6;++i) {
                rc=run_case(i);
                if(rc)return (i+1)*16+rc;
        }
        return 0;
}
