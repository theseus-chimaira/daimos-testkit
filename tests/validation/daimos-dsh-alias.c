/* Exercise the actual ALIAS/UNALIAS cases with guarded mock heap extents.
 * Every valid length split and allocation refusal is observable. */
#include "dsh.h"
#include "dsh_lex.h"
#include "dsh_heap.h"
#include "dsh_bounded_s6.h"
#include "u.h"
kword_t __test_exit;
#define GUARD 012345670123UL
#define SLOTS DSH_MAX_ALIASES
#define ALIAS_CAPACITY DSH_ALIAS_PAIR_WORDS
static struct dsh_state state;
static kword_t arena[SLOTS][26];
static int used[SLOTS], allocs, frees, denied, active;
static char output[600];
static int outlen;
kword_t *dsh_heap_alloc(unsigned int words)
{
        int i,j;
        ++allocs;
        if(denied)return 0;
        if(words!=ALIAS_CAPACITY)return 0;
        for(i=0;i<(int)SLOTS;++i)if(!used[i]) {
                used[i]=1; ++active;
                for(j=0;j<26;++j)arena[i][j]=GUARD;
                return arena[i]+1;
        }
        return 0;
}
void dsh_heap_free(kword_t *p)
{
        int i;
        for(i=0;i<(int)SLOTS;++i)if(used[i] && p==arena[i]+1) {
                used[i]=0; ++frees; --active; return;
        }
}
int u_putc(int fd,int ch)
{
        (void)fd;
        if(outlen>=600)return 1;
        output[outlen++]=(char)ch;
        return 0;
}
int u_crlf(int fd)
{
        if(u_putc(fd,013))return 1;
        return u_putc(fd,012);
}
/* The shared builtin helper also serves variable operations.
 * These paths must never be reached by an alias-only invocation. */
static int unexpected_variable_call;
static int dsh_unset_var(struct dsh_state *st,const struct dsh_s6 *name)
{
        (void)st; (void)name;
        unexpected_variable_call=1;
        return -1;
}
int dsh_assign_var(struct dsh_state *st,const struct dsh_s6 *name,
    const struct dsh_s6 *value,int exported)
{
        (void)st; (void)name; (void)value; (void)exported;
        unexpected_variable_call=1;
        return -1;
}
const kword_t *dsh_var_view(const struct dsh_state *st,
    const struct dsh_s6 *name,unsigned int *len)
{
        (void)st; (void)name; (void)len;
        unexpected_variable_call=1;
        return 0;
}
#include "alias-implementation.inc"

static int test_alias(struct dsh_state *st,unsigned int argc,
    const kword_t *arg,int builtin)
{
        kword_t *argv[2];
        int rc;
        argv[0]=0;
        argv[1]=(kword_t *)arg;
        rc=dsh_builtin_variables(st,argc,argv,builtin);
        return unexpected_variable_call ? -1 : rc;
}
static int guards(void)
{
        int i,j;
        for(i=0;i<(int)SLOTS;++i)if(used[i]) {
                if(arena[i][0]!=GUARD)return 1;
                for(j=ALIAS_CAPACITY+1;j<26;++j)if(arena[i][j]!=GUARD)return 2;
        }
        return 0;
}
static void make(struct dsh_s6 *s,int n,int v,int tag)
{
        int i;
        dsh_s6_clear(s);
        for(i=0;i<n;++i)(void)dsh_s6_append(s,'A'+(tag+i)%26);
        if(v>=0) {
                (void)dsh_s6_append(s,'=');
                for(i=0;i<v;++i)(void)dsh_s6_append(s,'0'+i%10);
        }
}
static int call(struct dsh_s6 *s,int bi)
{
        return test_alias(&state,2U,(const kword_t *)s,bi);
}
static int check_list(struct dsh_s6 *s)
{
        int i;
        outlen=0;
        if(test_alias(&state,1U,0,DSH_BI_ALIAS))return 1;
        if(outlen!=(int)s->len+2)return 2;
        for(i=0;i<(int)s->len;++i)if(output[i]!=dsh_s6_get(s,i))return 3;
        return output[i]==013 && output[i+1]==012 ? 0 : 4;
}
int main(void)
{
        struct dsh_s6 s,key;
        int n,v,i,before;
        /* Exhaust all nonempty name/value partitions up to 64 chars.
         * Start with empty value, replace in the same slot with heap denied. */
        for(n=1;n<64;++n) {
#ifdef ALIAS_CURATED
                if(n!=1 && n!=5 && n!=6 && n!=7 && n!=11 && n!=12 &&
                    n!=13 && n!=31 && n!=32 && n!=33 && n!=57 &&
                    n!=58 && n!=59 && n!=62 && n!=63)continue;
#endif
                make(&s,n,0,0);
                if(call(&s,DSH_BI_ALIAS))return 1;
                before=allocs; denied=1;
                for(v=0;n+v+1<=64;++v) {
#ifdef ALIAS_CURATED
                        if(v!=0 && v!=1 && v!=5 && v!=6 && v!=7 &&
                            v!=62-n && v!=63-n)continue;
#endif
                        make(&s,n,v,0);
                        if(call(&s,DSH_BI_ALIAS) || allocs!=before)return 2;
                        if(check_list(&s) || guards())return 3;
                }
                denied=0; make(&key,n,-1,0);
                if(call(&key,DSH_BI_UNALIAS) || active)return 4;
        }
        for(i=0;i<(int)SLOTS;++i) {
                make(&s,1,1,i);
                if(call(&s,DSH_BI_ALIAS))return 5;
        }
        before=allocs; make(&s,1,1,8);
        if(call(&s,DSH_BI_ALIAS)!=1 || allocs!=before)return 6;
        denied=1; make(&s,1,62,7);
        if(call(&s,DSH_BI_ALIAS) || allocs!=before || guards())return 7;
        denied=0; make(&key,1,-1,3);
        if(call(&key,DSH_BI_UNALIAS) || active!=7)return 8;
        denied=1; make(&s,1,1,8);
        if(call(&s,DSH_BI_ALIAS)!=1 || active!=7)return 9;
        denied=0;
        if(call(&s,DSH_BI_ALIAS) || active!=8)return 10;
        for(i=0;i<9;++i) {
                make(&key,1,-1,i);
                if(call(&key,DSH_BI_UNALIAS))return 11;
        }
        if(active || guards() || unexpected_variable_call)return 12;
        return 0;
}
