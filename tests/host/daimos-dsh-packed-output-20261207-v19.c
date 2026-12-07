/* Direct SIXBIT output, including every length and write-failure boundary. */
#include <stdio.h>
#include "dsh.h"

static char output[66];
static unsigned int used, fail_at;
int u_putc(int fd,int ch)
{
        if(fd!=7 || used>=fail_at || used>=sizeof(output)) return 1;
        output[used++]=(char)ch;
        return 0;
}
int main(void)
{
        struct dsh_s6 s;
        unsigned int n,i,j;
        for(n=0U;n<=DSH_S6_MAX_CHARS;++n) {
                dsh_s6_clear(&s);
                for(i=0U;i<n;++i)
                        if(dsh_s6_append(&s,040+(int)(i%64U))) return 1;
                for(j=0U;j<=n;++j) {
                        used=0U; fail_at=j;
                        if(dsh_s6_put(7,&s)!=(j<n ? 1:0) || used!=j) return 2;
                        for(i=0U;i<j;++i)
                                if(output[i]!=(char)(040U+i%64U)) return 3;
                }
        }
        if(dsh_s6_put(7,0)!=-1) return 4;
        s.len=DSH_S6_MAX_WORDS*6U+1U;
        if(dsh_s6_put(7,&s)!=-1) return 5;
        puts("DSH direct packed output: 2145 length/failure cases PASS");
        return 0;
}
