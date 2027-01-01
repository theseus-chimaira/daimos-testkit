/* Native tests against expected digits, not a second implementation. */
#include "u.h"
kword_t __test_exit;
static kword_t src[25],dst[26];
static unsigned int digit(unsigned int i)
{
        return (i*17U+3U)&63U;
}
static void fill(unsigned int len)
{
        unsigned int i;
        for(i=0;i<25U;++i)src[i]=0777777777777UL;
        for(i=0;i<len;++i) {
                unsigned int shift=30U-6U*(i%6U);
                src[i/6U]=(src[i/6U]&~(077UL<<shift))|
                    ((kword_t)digit(i)<<shift);
        }
}
static int slice(unsigned int first,unsigned int count)
{
        unsigned int i,n=(count+5U)/6U,d;
        for(i=0;i<26U;++i)dst[i]=012345670123UL;
        u_s6_slice(dst+1,src,first,count);
        for(i=0;i<n*6U;++i) {
                d=(unsigned int)((dst[1U+i/6U]>>(30U-6U*(i%6U)))&077UL);
                if(d!=(i<count?digit(first+i):0U))return 1;
        }
        if(dst[0]!=012345670123UL)return 2;
        for(i=n+1U;i<26U;++i)if(dst[i]!=012345670123UL)return 3;
        return 0;
}
/* The first 64 generated digits are distinct. A nonempty match
 * therefore begins exactly at first, independent of dirty padding. */
static int match(unsigned int len)
{
        unsigned int first,count;
        if(u_s6_match(0,0,0,0,0)!=1)return 1;
        for(first=0;first<len;++first)
        for(count=1;count<=len-first;++count) {
                if(!u_s6_match(src,first,src,first,count))return 2;
                if(first && u_s6_match(src,first-1U,src,first,count))return 3;
                if(!u_s6_match(src,len-count,src,first,count))return 4;
        }
        /* A long partial match followed by a mismatch, then a match
         * at the next (overlapping, cross-word) starting position. */
        src[0]=0UL;
        src[1]=0777777777777UL;
        dst[0]=077UL;
        if(u_s6_match(src,0,dst,0,6))return 5;
        if(!u_s6_match(src,1,dst,0,6))return 6;
        return 0;
}
int main(void)
{
        unsigned int first,count,len,d,i;
        int expected;
        u_s6_slice(0,0,0,0);
        if(u_s6_find(0,0,0,0)!=-1)return 4;
#ifdef S6_RANGE_CURATED
        len=18U;
#else
        len=64U;
#endif
        fill(len);
        for(first=0;first<=len;++first)
        for(count=0;count<=len-first;++count)
                if(slice(first,count))return 5;
        for(first=0;first<=len+1U;++first)
        for(d=0;d<64U;++d) {
                expected=-1;
                for(i=first;i<len;++i)
                        if(digit(i)==d){expected=(int)i;break;}
                if(u_s6_find(src,len,first,d)!=expected)return 6;
        }
        if(match(len))return 11;
        /* Every partial-tail length, with dirty source padding. */
        for(len=1;len<=12U;++len) {
                fill(len);
                for(first=0;first<=len;++first)
                        if(slice(first,len-first))return 7;
                if(u_s6_find(src,len,0,63U)!=-1)return 8;
        }
        fill(144U);
        for(first=0;first<6U;++first)
                for(count=130U;count<=144U-first;++count)
                        if(slice(first,count))return 9;
        if(u_s6_find(src,144U,70U,digit(70U))!=70)return 10;
        return 0;
}
