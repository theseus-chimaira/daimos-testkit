/* Compare actual old and new matchers on independently generated ranges.
 * The oracle uses the usual dynamic-programming recurrence, not greedy
 * backtracking. The native fixture keeps its scratch arrays in BSS. */
#include "dsh.h"
#include "dsh_parse.h"
#ifdef HOST_TEST
#include <stdio.h>
#endif
extern int old_match(const struct dsh_s6 *, const struct dsh_s6 *,
    const struct dsh_mask *);
extern int new_match(const struct dsh_s6 *, const struct dsh_s6 *,
    const struct dsh_mask *);
kword_t __test_exit;
static struct dsh_s6 value, pattern, part;
static struct dsh_mask quotes, part_quotes;
static unsigned char dp[DSH_S6_MAX_CHARS+1U];
static unsigned int seed=17U;
static unsigned int random_small(unsigned int n)
{
        /* Modulo 2^16 explicitly, identical on host and target. */
        seed=(seed*25173U+13849U)&0177777U;
        return (seed>>5U)%n;
}
static int oracle(int first,int last)
{
        int i,j,old,diag,ch,quoted;
        dp[0]=1;
        for(j=1;j<=(int)value.len;++j)dp[j]=0;
        for(i=first;i<last;++i) {
                ch=dsh_s6_get(&pattern,i);
                quoted=dsh_mask_test(&quotes,i);
                diag=dp[0];
                dp[0]=(unsigned char)(dp[0] && ch=='*' && !quoted);
                for(j=1;j<=(int)value.len;++j) {
                        old=dp[j];
                        if(ch=='*' && !quoted)
                                dp[j]=(unsigned char)(old || dp[j-1]);
                        else
                                dp[j]=(unsigned char)(diag &&
                                    ((ch=='?' && !quoted) ||
                                     ch==dsh_s6_get(&value,j-1)));
                        diag=old;
                }
        }
        return dp[value.len];
}
static int compare(int first,int last)
{
        int i,ref;
        dsh_s6_clear(&part);
        dsh_mask_clear(&part_quotes);
        for(i=first;i<last;++i) {
                if(dsh_s6_append(&part,dsh_s6_get(&pattern,i)))return 1;
                if(dsh_mask_test(&quotes,i))dsh_mask_set(&part_quotes,i-first);
        }
        ref=oracle(first,last);
        if(old_match(&value,&part,&part_quotes)!=ref)return 2;
        if(new_match(&value,&part,&part_quotes)!=ref)return 3;
        return 0;
}
int main(void)
{
        unsigned int i,j,n,m,first,last,rc;
        static const char alphabet[]="AB*? /";
#ifdef HOST_TEST
        const unsigned int trials=12000U;
#else
        const unsigned int trials=420U;
#endif
        for(i=0;i<trials;++i) {
                dsh_s6_clear(&value);
                dsh_s6_clear(&pattern);
                dsh_mask_clear(&quotes);
                if(i%4U==0U) {
                        n=random_small(65U); m=random_small(65U);
                } else {
                        n=random_small(9U); m=random_small(9U);
                }
                first=random_small(65U-m); last=first+m;
                for(j=0;j<n;++j)
                        if(dsh_s6_append(&value,alphabet[random_small(6U)]))return 4;
                for(j=0;j<last;++j) {
                        if(dsh_s6_append(&pattern,alphabet[random_small(6U)]))return 5;
                        if(random_small(3U)==0U)dsh_mask_set(&quotes,j);
                }
                if(i%5U==0U) {
                        /* Positive literal match with arbitrary quotes. */
                        dsh_s6_clear(&value);
                        for(j=first;j<last;++j)
                                if(dsh_s6_append(&value,dsh_s6_get(&pattern,j)))return 6;
                }
                /* Deliberately irrelevant suffix must not affect range. */
                if(last<64U && dsh_s6_append(&pattern,'Z'))return 7;
                rc=compare((int)first,(int)last);
                if(rc)return (int)(010U+rc);
        }
        /* Check all starts, including the 31/32 mask-lane boundary. */
        for(first=0;first<64U;++first) {
                dsh_s6_clear(&value);
                dsh_s6_clear(&pattern);
                dsh_mask_clear(&quotes);
                for(j=0;j<first;++j)dsh_s6_append(&pattern,'X');
                dsh_s6_append(&pattern,'*');
                dsh_s6_append(&value,'A');
                if(compare((int)first,(int)first+1))return 020;
                dsh_mask_set(&quotes,first);
                if(compare((int)first,(int)first+1))return 021;
        }
        for(j=0;j<64U;++j) {
                dsh_s6_clear(&value);
                dsh_s6_clear(&pattern);
                dsh_mask_clear(&quotes);
                for(i=0;i<64U;++i) {
                        dsh_s6_append(&value,(int)j+32);
                        dsh_s6_append(&pattern,(int)j+32);
                        if(i%2U) dsh_mask_set(&quotes,i);
                }
                if(compare(0,64)) return 022;
        }
#ifdef HOST_TEST
        printf("PASS %u independent range/quote comparisons\n",trials+192U);
#endif
        return 0;
}
