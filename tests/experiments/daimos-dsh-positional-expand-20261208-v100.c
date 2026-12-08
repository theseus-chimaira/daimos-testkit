/* Native packed positional expansion, exact characters and quote bits.
 * Run identical logical state on each private state representation. */
#include "dsh.h"
#include "dsh_lex.h"
kword_t __test_exit;
static struct dsh_state state;
static struct dsh_token token;
static struct dsh_s6 out, word, var;
static struct dsh_mask quote;
static kword_t records[DSH_MAX_ARGS][12], *argv[DSH_MAX_ARGS];
static kword_t rec[18];
static int lookups;

static void pack(struct dsh_s6 *s,const char *p)
{
        dsh_s6_clear(s);
        while(*p)(void)dsh_s6_append(s,*p++);
}
const struct dsh_s6 *dsh_var_get_range(const struct dsh_state *s,
    const kword_t *p,int first,int last)
{
        (void)s;
        ++lookups;
        return last-first==1 && dsh_record_get(p,first)=='A' ? &var : 0;
}
int dsys_getpid(void) { return 123; }

static int check(const char *input,const char *expected,int status,int quoted,
    int literal,int wantmask)
{
        int i,n,rc;
        dsh_token_clear(&token);token.type=DSH_T_WORD;
        pack(&token.text,input);
        for(i=0;i<(int)token.text.len;++i) {
                if(quoted)dsh_mask_set(&token.quote_mask,i);
                if(literal)dsh_mask_set(&token.literal_mask,i);
        }
        rec[0]=rec[17]=012345670123UL;
        (void)dsh_record_pack(&token,rec+1);
        rc=dsh_expand_record(&state,rec+1,&out,wantmask?&quote:0);
        if(rc!=status || rec[0]!=012345670123UL || rec[17]!=012345670123UL)return 1;
        for(n=0;expected[n];++n)
                if(dsh_s6_get(&out,n)!=expected[n])return 2;
        if(out.len!=(unsigned int)n)return 3;
        if(wantmask && !status)
                for(i=0;i<64;++i)
                        if(dsh_mask_test(&quote,i)!=(quoted && i<n))return 4;
        return 0;
}
int main(void)
{
        int i,j,k;
        pack(&state.identity,"/CONFIG/F");
#ifdef OLD_STATE
        state.arg0=&state.identity;state.args=0;
#endif
        pack(&var,"V*?");
        for(i=0;i<(int)DSH_MAX_ARGS;++i) {
                dsh_s6_clear(&word);
                if(i!=1)(void)dsh_s6_append(&word,'A'+i);
                if(dsh_s6_pack(&word,records[i],12U))return 1;
                argv[i]=records[i];
        }
        state.counted_args=argv;state.argc=3;state.status=127;
        for(j=0;j<2;++j)for(k=0;k<2;++k) {
                if(check("$0:$1:$2:$3:$9:$#:$?","/CONFIG/F:A::C::3:127",0,j,0,k))return 2;
                if(check("$@","A  C",0,j,0,k))return 3;
                if(check("$$:$A:$[A]","123:V*?:V*?",0,j,0,k))return 4;
                if(check("$[1A]","",-1,j,0,k))return 5;
                if(check("$0:$@:$#","$0:$@:$#",0,j,1,k))return 6;
                if(check("$[MISSING]","",0,j,0,k))return 7;
        }
        state.counted_args=argv+2;state.argc=1;
        if(check("$0:$1:$2:$@:$#","/CONFIG/F:C::C:1",0,1,0,1))return 8;
        state.counted_args=0;state.argc=0;
        if(check("$0:$1:$@:$#","/CONFIG/F:::0",0,0,0,1))return 9;
        state.counted_args=argv;state.argc=DSH_MAX_ARGS;
        if(check("$9:$#","I:24",0,0,0,1))return 10;
        /* Overflow preserves the partial fitting prefix, not a second
         * evaluation. The overflowing expansion is not quote-marked. */
        dsh_s6_clear(&var);
        for(i=0;i<64;++i)(void)dsh_s6_append(&var,'Z');
        lookups=0;
        if(check("X$A","XZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ",-1,1,0,1))return 11;
        if(lookups!=1 || !dsh_mask_test(&quote,0) || dsh_mask_test(&quote,1))return 12;
        return 0;
}
