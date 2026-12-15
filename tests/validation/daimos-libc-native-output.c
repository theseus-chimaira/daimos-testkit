/* Native output ABI, exact characters and first-error behavior. */
#include "dsh.h"
kword_t __test_exit;
static unsigned int emitted, fail_at;
static int output[181];
static unsigned char text[185];
static kword_t packed[32];
static struct dsh_s6 fixed;
static kword_t seed=1UL;
static unsigned int next(void)
{
        seed=(seed*1664525UL+1013904223UL)&0777777777777UL;
        return (unsigned int)(seed&0777UL);
}
int u_putc(int fd,int ch)
{
        if(fd!=7 || emitted>=181U || emitted==fail_at)return 1;
        output[emitted++]=ch;
        return 0;
}
static void reset(unsigned int fail)
{
        emitted=0;
        fail_at=fail;
}
static int check(int rc,unsigned int n,unsigned int fail)
{
        unsigned int keep=n<fail?n:fail;
        return emitted!=keep || rc!=(fail<n?1:0);
}
static int strings(unsigned int start,unsigned int n,unsigned int fail)
{
        unsigned int i;
        for(i=0;i<185U;++i)text[i]=(unsigned char)(next()|1U);
        text[start+n]=0;
        reset(fail);
        if(check(u_puts(7,(const char *)(text+start)),n,fail))return 1;
        for(i=0;i<emitted;++i)if(output[i]!=(int)text[start+i])return 2;
        return 0;
}
static int sixbit(unsigned int n,unsigned int fail,int dsh)
{
        unsigned int i,sh;
        kword_t v;
        packed[0]=(1UL<<30)|n;
        fixed.len=n;
        for(i=0;i<31U;++i) {
                v=((kword_t)next()<<27)|((kword_t)next()<<18)|((kword_t)next()<<9)|next();
                packed[i+1U]=v;
                if(i<11U)fixed.words[i]=v;
        }
        reset(fail);
        if(check(dsh?dsh_s6_put(7,&fixed):u_put_s6(7,packed),n,fail))return 1;
        for(i=0;i<emitted;++i) {
                sh=30U-6U*(i%6U);
                if(output[i]!=(dsh && i>=64U?-1:(int)(040UL+((packed[1U+i/6U]>>sh)&077UL))))return 2;
        }
        return 0;
}
static int octal(kword_t v,unsigned int n,unsigned int fail)
{
        unsigned int i;
        reset(fail);
        if(check(u_put_octal(7,v,n),n,fail))return 1;
        for(i=0;i<emitted;++i)if(output[i]!=(int)(060UL+((v>>((n-i-1U)*3U))&7UL)))return 2;
        return 0;
}
static int decimal(kword_t v,unsigned int fail)
{
        kword_t q=v;
        unsigned int n=0U,i;
        int digits[12];
        do {digits[n++]=060+(int)(q%10UL);q/=10UL;}while(q);
        reset(fail);
        if(check(u_put_uint(7,v),n,fail))return 1;
        for(i=0;i<emitted;++i)if(output[i]!=digits[n-i-1U])return 2;
        return 0;
}
int main(void)
{
        unsigned int i,j,n;
        static const kword_t values[]={0UL,1UL,010UL,077777UL,10000000000UL,0377777777777UL,0400000000000UL,0777777777777UL};
        reset(181U);
        if(u_puts(7,0)!=1 || u_put_s6(7,0)!=1 || dsh_s6_put(7,0)!=-1 || emitted)return 1;
        fixed.len=67U;
        if(dsh_s6_put(7,&fixed)!=-1 || emitted)return 2;
        if(u_put_octal(7,0UL,0U)!=1 || u_put_octal(7,0UL,13U)!=1 || u_put_octal(7,0UL,~0U)!=1 || emitted)return 3;
        for(i=0;i<8U;++i) {
#ifdef OUTPUT_CURATED
                for(n=0U;n<=16U;n+=4U)
#else
                for(n=0U;n<=72U;++n)
#endif
                        if(strings(i,n,181U)||strings(i,n,n/2U))return 4;
        }
        for(n=0;n<=66U;++n)if(sixbit(n,181U,1)||sixbit(n,n/2U,1))return 5;
        for(n=0;n<=180U;n+=5U)if(sixbit(n,181U,0)||sixbit(n,n/2U,0))return 6;
        for(i=0;i<sizeof(values)/sizeof(values[0]);++i) {
                for(n=1;n<=12U;++n)if(octal(values[i],n,181U)||octal(values[i],n,n/2U))return 7;
                for(j=0;j<=12U;++j)if(decimal(values[i],j))return 8;
        }
        return 0;
}
