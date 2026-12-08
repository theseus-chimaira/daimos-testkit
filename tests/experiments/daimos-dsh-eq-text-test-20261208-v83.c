/* Native SIXBIT-to-C comparison: all lengths, every significant
 * character, dirty padding, all nonzero nine-bit input characters. */
#include "dsh.h"
kword_t __test_exit;
static struct dsh_s6 s;
static unsigned char text[69];
static void pack(unsigned int n)
{
        unsigned int i;
        dsh_s6_clear(&s);
        for(i=0;i<n;++i) {
                int ch=040+(int)((i*13U+n)&077U);
                dsh_s6_append(&s,ch);
                text[i]=(unsigned char)((ch>='A'&&ch<='Z'&&(i&1U))?ch+040:ch);
        }
        text[n]=0;
        /* Only unused bits may be changed. */
        if(n%6U)s.words[n/6U]|=(1UL<<(36U-6U*(n%6U)))-1UL;
        for(i=(n+5U)/6U;i<11U;++i)s.words[i]=0777777777777UL;
}
int main(void)
{
        unsigned int n,i,j;
        unsigned char old;
        if(dsh_s6_eq_text(0,"A") || dsh_s6_eq_text(&s,0))return 1;
        for(n=0U;n<=64U;++n) {
                pack(n);
                if(!dsh_s6_eq_text(&s,(const char *)text))return 2;
                text[n]='X';text[n+1U]=0;
                if(dsh_s6_eq_text(&s,(const char *)text))return 3;
                text[n]=0;
                for(i=0U;i<n;++i) {
                        old=text[i];text[i]=0;
                        if(dsh_s6_eq_text(&s,(const char *)text))return 4;
                        text[i]=old=='A'?'B':'A';
                        if(text[i]=='A' && old=='a')text[i]='B';
                        if(dsh_s6_eq_text(&s,(const char *)text))return 5;
                        text[i]=old;
                }
        }
        for(i=0U;i<64U;++i) {
                dsh_s6_clear(&s);dsh_s6_append(&s,040+(int)i);
                text[1]=0;
                for(j=0U;j<512U;++j) {
                        int upper=(j>=0141U && j<=0172U)?(int)j-040:(int)j;
                        text[0]=(unsigned char)j;
                        if(dsh_s6_eq_text(&s,(const char *)text)!=(upper==(int)i+040))return 6;
                }
        }
        pack(64U);s.len=65U;
        if(dsh_s6_eq_text(&s,(const char *)text))return 7;
        s.len=~0U;if(dsh_s6_eq_text(&s,(const char *)text))return 8;
        return 0;
}
