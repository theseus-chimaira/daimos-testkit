/* Native one-word variable descriptors: real assembly routines, bounded
 * allocator with ownership checks and an injectable allocation failure. */
#include "dsh.h"

#define SLOTS 66U
static kword_t pool[SLOTS][22];
static unsigned int allocated[SLOTS], live, refuse, bad_free;

kword_t __test_exit;
static struct dsh_state state;
static struct dsh_s6 name, value, got_name, got_value;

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

/* Test-only independent reader; it checks the raw slot layout and the
 * production borrowed view, without restoring obsolete production APIs. */
static int test_at(const struct dsh_state *st,unsigned int slot,
    struct dsh_s6 *n,struct dsh_s6 *v)
{
        kword_t m=st->vars[slot].meta;
        const kword_t *p=DSH_VAR_PAYLOAD(&st->vars[slot]);
        unsigned int nl=(m>>DSH_VAR_NAME_SHIFT)&DSH_VAR_LENGTH_MASK;
        unsigned int vl=(m>>DSH_VAR_VALUE_SHIFT)&DSH_VAR_LENGTH_MASK;
        if(!m || (m&DSH_VAR_HIDDEN)) return 0;
        dsh_s6_clear(n);dsh_s6_clear(v);
        if(dsh_s6_append_words_v209(n,nl,p) ||
            dsh_s6_append_words_v209(v,vl,p+(nl+5U)/6U)) return -1;
        return (m&DSH_VAR_EXPORTED)?2:1;
}
static const struct dsh_s6 *test_get(const struct dsh_state *st,
    const struct dsh_s6 *n)
{
        static struct dsh_s6 v;
        unsigned int len;
        const kword_t *p=dsh_var_view_v209(st,n,&len);
        if(!p) return 0;
        dsh_s6_clear(&v);
        if(dsh_s6_append_words_v209(&v,len,p)) return 0;
        return &v;
}
static int check(unsigned int slot, unsigned int exported)
{
        kword_t meta = state.vars[slot].meta;
        unsigned int len;
        const kword_t *view=dsh_var_view_v209(&state,&name,&len);
        if(view!=DSH_VAR_PAYLOAD(&state.vars[slot])+(name.len+5U)/6U ||
            len!=value.len) return 0;
        if (((meta >> DSH_VAR_NAME_SHIFT) & DSH_VAR_LENGTH_MASK) != name.len ||
            ((meta >> DSH_VAR_VALUE_SHIFT) & DSH_VAR_LENGTH_MASK) != value.len ||
            ((meta & DSH_VAR_EXPORTED) != 0UL) != exported ||
            !DSH_VAR_PAYLOAD(&state.vars[slot]))
                return 0;
        return test_at(&state, slot, &got_name, &got_value) ==
            (int)(1U + exported) && same(&name, &got_name) &&
            same(&value, &got_value) && same(test_get(&state, &name), &value);
}

/* The actual LOCAL routines use the same allocator and descriptor
 * as the existing V209 tests. Include the candidate's C routines
 * without the rest of the executor. */
#include "local-v238.inc"

static int local_check_v238(void)
{
        struct dsh_local_frame outer,inner;
        kword_t a[12],b[12],empty[1]={0},*args[3];
        unsigned int i,n,c;
        kword_t old;
        int valid;
        /* Compare admitted names for every leading/following SIXBIT
         * character, including exactly the 64-character upper bound. */
        for(c=32;c<96;++c)
            for(n=1;n<=64;n+=63)
                for(i=0;i<2;++i) {
                        fill(&name,n,'A');
                        if(i && n==1)continue;
                        if(i) {
                                unsigned int j=n-1U,shift=30U-6U*(j%6U);
                                name.words[j/6U]&=~(077UL<<shift);
                                name.words[j/6U]|=(kword_t)(c-32U)<<shift;
                        } else {
                                name.words[0]&=~(077UL<<30U);
                                name.words[0]|=(kword_t)(c-32U)<<30U;
                        }
                        valid=(c>='A' && c<='Z') || c=='_' ||
                            (i && c>='0' && c<='9');
                        if(dsh_name_valid_v208((const kword_t *)&name)!=valid)
                                return 20;
                }
        fill(&name,0U,'A');
        if(dsh_name_valid_v208((const kword_t *)&name))return 21;
        a[0]=65U;
        if(dsh_name_valid_v208(a))return 22;

        /* Exact count records (including header-only empty value).
         * LOCAL must not borrow their storage after publishing. */
        fill(&name,64U,'A');fill(&value,64U,'V');
        if(dsh_var_set(&state,&name,&value,1))return 23;
        old=state.vars[0].meta;
        dsh_s6_pack(&name,a,12);
        fill(&value,64U,'X');dsh_s6_pack(&value,b,12);
        args[0]=empty;args[1]=a;args[2]=b;
        outer.used=0;dsh_local_frame=&outer;
        refuse=1;
        if(dsh_local_set(&state,3,args)!=DSH_ERROR || outer.used ||
            state.vars[0].meta!=old || live!=1U)return 24;
        refuse=0;
        if(dsh_local_set(&state,3,args) || outer.used!=1U ||
            live!=2U || !check(0U,0U))return 25;
        if(dsh_local_set(&state,3,args)!=DSH_ERROR || live!=2U)return 26;
        b[1]=0;
        if(!check(0U,0U))return 27;
        inner.used=0;dsh_local_frame=&inner;
        args[2]=empty;
        if(dsh_local_set(&state,3,args) || live!=3U)return 28;
        fill(&value,0U,'X');
        if(!check(0U,0U))return 29;
        dsh_local_restore(&state,&inner);
        fill(&value,64U,'X');
        if(live!=2U || !check(0U,0U))return 30;
        dsh_local_restore(&state,&outer);
        fill(&value,64U,'V');
        if(live!=1U || state.vars[0].meta!=old || !check(0U,1U))return 31;
        if(dsh_var_unset(&state,&name) || live)return 32;

        a[0]=6U;a[1]=0576064515644UL;
        outer.used=0;dsh_local_frame=&outer;dsh_opt_offset=5U;
        if(dsh_local_set(&state,2,args) || dsh_opt_offset ||
            outer.used!=1U || live!=1U)return 33;
        dsh_opt_offset=2U;
        dsh_local_restore(&state,&outer);
        if(dsh_opt_offset!=5U || live || bad_free)return 34;
        dsh_local_frame=0;
        return 0;
}

int main(void)
{
        unsigned int i;
        const struct dsh_s6 *old;
        kword_t saved;
        if (sizeof(struct dsh_var) != sizeof(kword_t)) return 1;
        state.status = 012345U;
        for (i = 0U; i < DSH_MAX_VARS; ++i) {
                fill(&name, i+1U, 'A');
                fill(&value, i, 'V');
                if (dsh_var_set(&state, &name, &value, (int)(i&1U)) ||
                    !check(i, i&1U)) return 2;
        }
        if (live != 64U || bad_free || state.status != 012345U) return 3;
        fill(&name, 1U, 'Z');
        if (!dsh_var_set(&state, &name, &value, 1) || live != 64U) return 4;
        fill(&name, 64U, 'A');
        fill(&value, 64U, 'X');
        saved = state.vars[63].meta;
        refuse = 1U;
        if (!dsh_var_set(&state, &name, &value, 0) ||
            state.vars[63].meta != saved || live != 64U) return 5;
        refuse = 0U;
        fill(&value, 63U, 'V');
        if (!check(63U, 1U)) return 6;
        fill(&value, 64U, 'X');
        if (dsh_var_set(&state, &name, &value, -1) || !check(63U, 1U)) return 7;
        old = test_get(&state, &name);
        if (dsh_var_set(&state, &name, old, 0) || !check(63U, 0U)) return 8;
        fill(&name, 18U, 'A');
        if (dsh_var_unset(&state, &name) || state.vars[17].meta ||
            test_get(&state, &name) || live != 63U) return 9;
        fill(&name, 1U, 'Z');
        fill(&value, 0U, 'X');
        if (dsh_var_set(&state, &name, &value, 1) || !check(17U, 1U)) return 10;
        if (dsh_var_unset(&state, &name)) return 11;
        for (i = 0U; i < DSH_MAX_VARS; ++i) {
                fill(&name, i+1U, 'A');
                if (dsh_var_unset(&state, &name) || state.vars[i].meta ||
                    test_at(&state, i, &got_name, &got_value)) return 12;
        }
        if (live || bad_free || state.status != 012345U) return 13;
        return local_check_v238();
}
