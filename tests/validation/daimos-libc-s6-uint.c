/* Independent expected-value tests for raw SIXBIT integer conversion. */
#include "u.h"
kword_t __test_exit;
static kword_t buf[12];
static void put(unsigned int i, unsigned int digit)
{
        unsigned int shift = 30U - 6U * (i % 6U);
        buf[i / 6U] = (buf[i / 6U] & ~(077UL << shift)) |
            ((kword_t)digit << shift);
}
static int number(unsigned int first, unsigned int radix, unsigned int value)
{
        unsigned int n = 0, v = value, i, limit;
        do { ++n; v /= radix; } while (v);
        v = value;
        for (i = n; i != 0; --i) {
                put(first + i - 1U, 020U + v % radix);
                v /= radix;
        }
        limit = value;
        if (u_s6_uint(buf, first+n, first, radix, limit) != (int)value)
                return 1;
        if (value && u_s6_uint(buf, first+n, first, radix, value-1U) != -1)
                return 2;
        put(first+n, 020U+radix);
        if (u_s6_uint(buf, first+n+1U, first, radix, 077777777U) != -1)
                return 3;
        return 0;
}
int main(void)
{
        unsigned int i, first, radix, n;
        if (u_s6_uint(0,0,0,10,0)!=-1 || u_s6_uint(0,2,3,10,0)!=-1)
                return 1;
        for(i=0;i<12U;++i)buf[i]=0777777777777UL;
        for(first=0;first<12U;++first)
        for(radix=2;radix<=10U;++radix) {
                if(number(first,radix,0U) || number(first,radix,1U) ||
                    number(first,radix,077777777U))return 2;
#ifdef S6_UINT_CURATED
                n=8U;
#else
                n=64U;
#endif
                for(i=0;i<n;++i)
                        if(number(first,radix,i*257U))return 3;
                for(i=0;i<50U;++i)put(first+i,020U);
                put(first+49U,021U);
                if(u_s6_uint(buf,first+50U,first,radix,1U)!=1)return 4;
                put(first+25U,017U);
                if(u_s6_uint(buf,first+50U,first,radix,077777777U)!=-1)return 5;
        }
        /* Legacy shell decimal prefix guard: 32767*10+9. */
        if(number(5U,10U,327679U) || number(5U,10U,327680U))return 6;
        if(u_s6_uint(buf,11U,5U,10U,327679U)!=-1)return 7;
        return 0;
}
