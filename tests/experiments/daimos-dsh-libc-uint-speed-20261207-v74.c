#include "dsh.h"
kword_t __test_exit;
int dsh_parse_octal(const struct dsh_s6 *, unsigned int *);
int dsh_parse_uint(const struct dsh_s6 *, unsigned int, unsigned int *);
int main(void)
{
        struct dsh_s6 s;
        unsigned int i, j, v, n, k;
        for (i=0;i<32U;++i) {
                dsh_s6_clear(&s);
                k=i%3U+1U; n=0U;
                for(j=0;j<k;++j) {
                        v=(i+j)%8U;
                        if(dsh_s6_append(&s,'0'+v))return 1;
                        n=n*8U+v;
                }
                if(dsh_parse_octal(&s,&v)||v!=n)return 2;
                dsh_s6_clear(&s);
                if(i&1U)if(dsh_s6_append(&s,'%'))return 3;
                k=i%5U+1U; n=0U;
                for(j=0;j<k;++j) {
                        v=(i+j)%10U;
                        if(dsh_s6_append(&s,'0'+v))return 4;
                        n=n*10U+v;
                }
                if(dsh_parse_uint(&s,i&1U,&v)||v!=n)return 5;
                if(dsh_s6_append(&s,'X'))return 6;
                if(dsh_parse_uint(&s,i&1U,&v)!=-1)return 7;
        }
        return 0;
}
