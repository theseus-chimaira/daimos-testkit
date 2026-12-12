/* V384 adapts the V209 native descriptor fixture to stable sparse chunks. */
#include "dsh.h"

#define SLOTS 70U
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
        kword_t m=dsh_var_at_v383(st,slot)->meta;
        const kword_t *p=DSH_VAR_PAYLOAD(dsh_var_at_v383(st,slot));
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
        kword_t meta = dsh_var_at_v383(&state,slot)->meta;
        unsigned int len;
        const kword_t *view=dsh_var_view_v209(&state,&name,&len);
        if(view!=DSH_VAR_PAYLOAD(dsh_var_at_v383(&state,slot))+(name.len+5U)/6U ||
            len!=value.len) return 0;
        if (((meta >> DSH_VAR_NAME_SHIFT) & DSH_VAR_LENGTH_MASK) != name.len ||
            ((meta >> DSH_VAR_VALUE_SHIFT) & DSH_VAR_LENGTH_MASK) != value.len ||
            ((meta & DSH_VAR_EXPORTED) != 0UL) != exported ||
            !DSH_VAR_PAYLOAD(dsh_var_at_v383(&state,slot)))
                return 0;
        return test_at(&state, slot, &got_name, &got_value) ==
            (int)(1U + exported) && same(&name, &got_name) &&
            same(&value, &got_value) && same(test_get(&state, &name), &value);
}

int main(void)
{
        unsigned int i;
        const struct dsh_s6 *old;
        kword_t saved;
        if (sizeof(struct dsh_var) != sizeof(kword_t)) return 1;
        state.status = 012345U;
        /* An absent lookup and UNSET must not allocate a chunk. */
        fill(&name,1U,'Z');
        if(test_get(&state,&name) || dsh_var_unset(&state,&name) || live)
                return 14;
        refuse=1U;
        if(!dsh_var_set(&state,&name,&value,0) || live || state.vars[0])
                return 15;
        refuse=0U;
        for (i = 0U; i < DSH_MAX_VARS; ++i) {
                fill(&name, i+1U, 'A');
                fill(&value, i, 'V');
                if (dsh_var_set(&state, &name, &value, (int)(i&1U)) ||
                    !check(i, i&1U)) return 2;
        }
        if (live != 68U || bad_free || state.status != 012345U) return 3;
        fill(&name, 1U, 'Z');
        if (!dsh_var_set(&state, &name, &value, 1) || live != 68U) return 4;
        fill(&name, 64U, 'A');
        fill(&value, 64U, 'X');
        saved = dsh_var_at_v383(&state,63)->meta;
        refuse = 1U;
        if (!dsh_var_set(&state, &name, &value, 0) ||
            dsh_var_at_v383(&state,63)->meta != saved || live != 68U) return 5;
        refuse = 0U;
        fill(&value, 63U, 'V');
        if (!check(63U, 1U)) return 6;
        fill(&value, 64U, 'X');
        if (dsh_var_set(&state, &name, &value, -1) || !check(63U, 1U)) return 7;
        old = test_get(&state, &name);
        if (dsh_var_set(&state, &name, old, 0) || !check(63U, 0U)) return 8;
        fill(&name, 18U, 'A');
        if (dsh_var_unset(&state, &name) || dsh_var_at_v383(&state,17)->meta ||
            test_get(&state, &name) || live != 67U) return 9;
        fill(&name, 1U, 'Z');
        fill(&value, 0U, 'X');
        if (dsh_var_set(&state, &name, &value, 1) || !check(17U, 1U)) return 10;
        if (dsh_var_unset(&state, &name)) return 11;
        for (i = 0U; i < DSH_MAX_VARS; ++i) {
                fill(&name, i+1U, 'A');
                if (dsh_var_unset(&state, &name) || dsh_var_at_v383(&state,i)->meta ||
                    test_at(&state, i, &got_name, &got_value)) return 12;
        }
        if (live != 4U || bad_free || state.status != 012345U) return 13;
        /* Empty chunks remain at stable addresses. LOCAL can hold a slot
         * while other assignments fill or clear adjacent chunks. */
        {
                struct dsh_var *slot;
                fill(&name,1U,'Z');
                slot=dsh_var_slot_v208(&state,&name);
                if(slot!=dsh_var_at_v383(&state,0U)) return 16;
                if(dsh_var_shadow_v208(slot,&name,&value)) return 17;
                if(dsh_var_unset(&state,&name) || !(slot->meta&DSH_VAR_HIDDEN))
                        return 18;
                dsh_heap_free(DSH_VAR_PAYLOAD(slot));
                slot->meta=0;
                if(dsh_var_slot_v208(&state,&name)!=slot || live!=4U)
                        return 19;
        }
        for(i=0;i<4U;++i) dsh_heap_free((kword_t *)dsh_var_at_v383(&state,i*16U));
        return live || bad_free ? 20 : 0;
}
