/* Matched native decimal output and expansion workload. Real V79/V80
 * implementations, common independent expected digits and mocked I/O. */
#include "dsh.h"
#include "dsh_lex.h"
kword_t __test_exit;
static struct dsh_state state;
static struct dsh_token token;
static struct dsh_s6 result;
static struct dsh_mask quote;
static kword_t record[16], digits[3];
static unsigned int emitted;
static kword_t output[12];
const struct dsh_s6 *dsh_var_get(const struct dsh_state *s,const struct dsh_s6 *name)
{
        (void)s; (void)name; return 0;
}
int dsys_getpid(void) { return 012345; }
int u_putc(int fd,int ch)
{
        if(fd!=7 || emitted>=12U)return 1;
        output[emitted++]=(kword_t)ch;
        return 0;
}
static int number(kword_t v,unsigned int prefix,int quoted)
{
        unsigned int i,n,keep;
        int rc;
        u_uint_s6(digits,v);
        n=(unsigned int)digits[0];
        emitted=0;
        if(u_put_uint(7,v) || emitted!=n)return 1;
        for(i=0;i<n;++i)if(output[i]!=040UL+((digits[1U+i/6U]>>(30U-6U*(i%6U)))&077UL))return 2;
        dsh_token_clear(&token);token.type=DSH_T_WORD;
        for(i=0;i<prefix;++i)dsh_s6_append(&token.text,'A');
        dsh_s6_append(&token.text,'$');dsh_s6_append(&token.text,'?');
        if(quoted)dsh_mask_set(&token.quote_mask,prefix);
        dsh_record_pack(&token,record);
        state.status=(unsigned int)v;
        rc=dsh_expand_record(&state,record,&result,&quote);
        keep=64U-prefix;
        if(keep>n)keep=n;
        if(rc!=(keep<n?-1:0) || result.len!=prefix+keep)return 3;
        for(i=0;i<prefix;++i)if(dsh_s6_get(&result,i)!='A')return 4;
        for(i=0;i<keep;++i) {
                if(dsh_s6_get(&result,prefix+i)!=(int)output[i])return 5;
                if(dsh_mask_test(&quote,prefix+i)!=(quoted && keep==n))return 6;
        }
        return 0;
}
int main(void)
{
        static const kword_t values[]={0UL,1UL,127UL,012345UL,10000000000UL,0377777777777UL,0400000000000UL,0777777777777UL};
        unsigned int i,j;
        for(i=0;i<sizeof(values)/sizeof(values[0]);++i)
                for(j=0;j<12U;++j)if(number(values[i],j<6U?0U:62U,j&1U))return 1;
        return 0;
}
