#include "u.h"
extern void u_uint_s6(kword_t *, kword_t);
kword_t __test_exit;
static kword_t record[5];
static unsigned int emitted, fail_at;
static kword_t output[12];
/* Observe exact fd, character order and first-error propagation. */
int u_putc(int fd, int ch)
{
        if(fd!=7 || emitted>=12U)return 1;
        if(emitted==fail_at)return 1;
        output[emitted++]=(kword_t)ch;
        return 0;
}
static int number(kword_t value)
{
        kword_t v=value;
        unsigned int n=0U,i,shift;
        do { ++n; v/=10UL; } while(v);
        record[0]=012345UL; record[4]=076543UL;
        record[1]=record[2]=record[3]=0777777777777UL;
        u_uint_s6(record+1,value);
        if(record[0]!=012345UL || record[4]!=076543UL || record[1]!=n)return 1;
        for(i=n;i!=0U;--i) {
                shift=30U-6U*((i-1U)%6U);
                if(((record[2U+(i-1U)/6U]>>shift)&077UL)!=020UL+value%10UL)return 2;
                value/=10UL;
        }
        for(i=n;i<12U;++i) {
                shift=30U-6U*(i%6U);
                if((record[2U+i/6U]>>shift)&077UL)return 3;
        }
        return 0;
}
static int printing(kword_t v)
{
        unsigned int i,j,n;
        u_uint_s6(record+1,v);
        n=(unsigned int)record[1];
        for(i=0U;i<=n;++i) {
                emitted=0U; fail_at=i;
                if(u_put_uint(7,v)!=(i<n?1:0) || emitted!=i)return 1;
                for(j=0U;j<i;++j)
                        if(output[j]!=040UL+((record[2U+j/6U]>>(30U-6U*(j%6U)))&077UL))return 2;
        }
        return 0;
}
int main(void)
{
        kword_t p=1UL,v=1UL;
        unsigned int i;
        if(number(0UL)||number(0777777777777UL)||number(0400000000000UL)||number(0377777777777UL))return 1;
        for(i=0U;i<11U;++i) {
                if(number(p)||number(p-1UL)||number(p+1UL))return 2;
                if(i<10U)p*=10UL;
        }
        for(i=0U;i<36U;++i)if(number(1UL<<i)||number((1UL<<i)-1UL))return 3;
        for(i=0U;i<256U;++i) {
                v=(v*1664525UL+1013904223UL)&0777777777777UL;
                if(number(v))return 4;
        }
        if(printing(0UL)||printing(1UL)||printing(100000UL)||
            printing(0400000000000UL)||printing(0777777777777UL))return 5;
        return 0;
}
