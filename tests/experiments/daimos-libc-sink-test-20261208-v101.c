/* Native text sink oracle: check exact record bytes, partial transfers,
 * retained data on failed flush, empty lines and repeated attachments. */
#include "u.h"
kword_t __test_exit;
#define LIMIT 258
#define HDR (1UL << 30)
static kword_t result[44];
static int used, calls, chunk, failure, bad, chars;
int dsys_write_words(int fd,kword_t *p,unsigned int n)
{
        int i,m;
        ++calls;
        if(fd!=7 || !n || n>44U) { ++bad;return -1; }
        if(failure) { if(failure==2)return (int)n+1;return -1; }
        m=(int)n;if(m>chunk)m=chunk;
        if(used+m>44) { ++bad;return -1; }
        for(i=0;i<m;++i)result[used++]=p[i];
        return m;
}
int dsys_writechar(int fd,int ch)
{
        if(fd!=8 || ch!='Z') { ++bad;return -1; }
        ++chars;return 0;
}
#include "sink-v101.inc"
static int letter(int i,int pattern)
{
        return 040+(i*13+pattern*17)%64;
}
static int check(int len,int pattern)
{
        int i,j,n;
        kword_t expect;
        n=1+(len+5)/6;
        if(used!=n || result[0]!=(HDR|(kword_t)len))return 1;
        for(i=1;i<n;++i) {
                expect=0;
                for(j=0;j<6 && (i-1)*6+j<len;++j)
                        expect|=(kword_t)(letter((i-1)*6+j,pattern)-040)<<(30-6*j);
                if(result[i]!=expect)return 2;
        }
        return bad!=0;
}
static int emit(int len,int pattern)
{
        int i;
        used=0;
        for(i=0;i<len;++i)if(u_putc(7,letter(i,pattern)))return 1;
        if(u_putc(7,'\r') || u_putc(7,'\n'))return 2;
        return check(len,pattern);
}
int main(void)
{
        int i,j,base;
        chunk=44;
        if(u_text_sink_attach(-1)!=-1 || u_text_sink_detach())return 1;
        if(u_text_sink_attach(7) || u_text_sink_attach(7)!=-1)return 2;
        if(u_putc(8,'Z') || chars!=1 || u_putc(7,037)!=1 || u_putc(7,0140)!=1)return 3;
        /* Alternate long and short records with distinct patterns, so
         * stale bits in a reused word cannot escape the oracle. */
        for(j=0;j<3;++j) {
                chunk=j==0?44:j==1?3:1;
                for(i=0;i<20;++i) {
                        if(emit(i%8,i+j) || emit(258-i,i+j+1))return 4;
                }
        }
        used=0;chunk=44;
        for(i=0;i<LIMIT;++i)if(u_putc(7,letter(i,3)))return 5;
        if(u_putc(7,'A')!=1)return 6;
        failure=1;
        if(u_putc(7,'\n')!=1 || used)return 7;
        failure=0;
        if(u_putc(7,'\n') || check(LIMIT,3))return 8;
        used=0;
        if(u_putc(7,letter(0,5)))return 9;
        failure=2;
        if(u_text_sink_detach()!=-1 || used)return 10;
        failure=0;
        if(u_text_sink_attach(7) || emit(2,7))return 11;
        base=calls;
        if(u_text_sink_detach() || calls!=base)return 12;
        if(u_text_sink_attach(7))return 13;
        used=0;
        for(i=0;i<7;++i)if(u_putc(7,letter(i,0)))return 14;
        if(u_text_sink_detach() || check(7,0))return 15;
        base=calls;
        if(u_write_words_all(-1,result,1)!=-1 || u_write_words_all(7,0,1)!=-1 ||
            u_write_words_all(7,0,0) || calls!=base)return 16;
        return bad!=0;
}
