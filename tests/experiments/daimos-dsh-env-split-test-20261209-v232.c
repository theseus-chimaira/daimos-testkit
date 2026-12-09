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

/* Original importer and actual candidate splitter are extracted from
 * their respective source trees by the existing native test runner. */
int old_split_v232(const kword_t *,struct dsh_s6 *,struct dsh_s6 *);
int new_split_v232(const kword_t *,struct dsh_s6 *,struct dsh_s6 *);
void dsh_state_init(struct dsh_state *,int,kword_t **,kword_t **);
int dsys_procctl(unsigned int op,unsigned int arg)
{
        (void)arg;
        return op==SYS_PROCCTL_GETPGRP?42:-1;
}

static kword_t env_record[24],env_long[24],env_replace[24];
static void env_make(kword_t *p,unsigned int nl,unsigned int vl,int sep)
{
        unsigned int i,n=nl+vl+(unsigned int)sep;
        int ch;
        for(i=0;i<24U;++i)p[i]=0;
        p[0]=n|01000000UL;
        for(i=0;i<n;++i) {
                ch=i<nl?'A'+(int)(i%26U):i==nl && sep?'=':
                    sep && i%5U==0U?'=':'V';
                p[1U+i/6U]|=(kword_t)(ch-040)<<(30U-(i%6U)*6U);
        }
        /* Poison the unused tail and the first word beyond the record. */
        if(n%6U)p[1U+n/6U]|=(1UL<<((6U-n%6U)*6U))-1UL;
        p[1U+(n+5U)/6U]=0765432101234UL;
}

static int split_check_v232(void)
{
        unsigned int nl,vl,i;
        int a,b;
        for(nl=0;nl<=65U;++nl)
            for(vl=0;vl<=65U;++vl) {
                env_make(env_record,nl,vl,1);
                a=old_split_v232(env_record,&name,&value);
                b=new_split_v232(env_record,&got_name,&got_value);
                if((a==0)!=(b==0))return 20;
                if(a==0) {
                        if(!same(&name,&got_name)||!same(&value,&got_value))return 21;
                        for(i=0;i<DSH_S6_MAX_WORDS;++i)
                                if(name.words[i]!=got_name.words[i] ||
                                    value.words[i]!=got_value.words[i])return 22;
                }
            }
        for(nl=0;nl<=103U;++nl) {
                env_make(env_record,nl,0,0);
                if(old_split_v232(env_record,&name,&value)==0 ||
                   new_split_v232(env_record,&got_name,&got_value)==0)return 23;
            }
        {
                kword_t *envp[4];
                env_make(env_record,1,64,1);
                env_make(env_long,64,37,1);
                env_make(env_replace,1,4,1);
                envp[0]=env_record;envp[1]=env_long;envp[2]=env_replace;envp[3]=0;
                dsh_state_init(&state,0,0,envp);
                if(live!=2U || bad_free || state.shell_pgrp!=42U)return 24;
                if(old_split_v232(env_replace,&name,&value) || !check(0U,1U))return 25;
                if(dsh_var_unset(&state,&name))return 26;
                if(old_split_v232(env_long,&name,&value) || !check(1U,1U))return 27;
                if(dsh_var_unset(&state,&name)||live||bad_free)return 28;
                refuse=1;
                dsh_state_init(&state,0,0,envp);
                refuse=0;
                if(live || bad_free || state.vars[0].meta || state.vars[1].meta)return 29;
        }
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
        return split_check_v232();
}
