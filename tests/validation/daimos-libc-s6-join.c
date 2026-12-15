/* Test the native SIXBIT primitive against expected digits.
 * No second library implementation. Include null empty inputs,
 * every separator, exact extents and guards.
 */
#include "u.h"
kword_t __test_exit;
static kword_t left[24],right[24],actual[51];

static void fill(kword_t *p,unsigned int len,unsigned int seed)
{
        unsigned int i;
        for(i=0;i<24U;++i)p[i]=0;
        for(i=0;i<len;++i)
                p[i/6U]|=(kword_t)((i*17U+seed)&63U)<<(30U-6U*(i%6U));
}
static int check(unsigned int a,unsigned int b,unsigned int sep)
{
        unsigned int i,n,m,j,digit,got;
        const kword_t *l=a?left:0,*r=b?right:0;
        fill(left,a,a+b+sep);
        fill(right,b,b+sep);
        for(i=0;i<51U;++i)actual[i]=012345670123UL;
        n=(a+b+6U)/6U;
        m=u_s6_join(actual+1,l,a,sep,r,b);
        if(n!=m)return 1;
        /* The expected sequence comes from the original test seeds,
         * not from repacking a second destination. Check padding too. */
        for(i=0;i<n*6U;++i) {
                if(i<a)
                        digit=(i*17U+a+b+sep)&63U;
                else if(i==a)
                        digit=sep;
                else if(i<=a+b) {
                        j=i-a-1U;
                        digit=(j*17U+b+sep)&63U;
                } else
                        digit=0U;
                got=(unsigned int)((actual[1U+i/6U]>>
                    (30U-6U*(i%6U)))&077UL);
                if(got!=digit)return 2;
        }
        if(actual[0]!=012345670123UL)return 3;
        for(i=n+1U;i<51U;++i)
                if(actual[i]!=012345670123UL)return 4;
        return 0;
}
int main(void)
{
        unsigned int a,b,s;
        int rc;
#ifdef S6_JOIN_CURATED
        for(a=0;a<=13U;++a)for(b=0;b<=13U;++b) {
#else
        for(a=0;a<=64U;++a)for(b=0;b<=64U;++b) {
#endif
                rc=check(a,b,(a*13U+b)&63U);
                if(rc)return rc;
        }
        for(s=0;s<64U;++s)for(a=0;a<6U;++a) {
                rc=check(a,6U-a,s);
                if(rc)return rc+2;
        }
        for(a=130U;a<=144U;++a) {
                rc=check(a,144U,035U);
                if(rc)return rc+4;
        }
        return 0;
}
