/* Exact V79/V81 lexer differential, including error offsets and guards. */
#include "dsh_lex.h"
#ifdef HOST_TEST
#include <stdio.h>
#endif
extern int old_lex(const struct dsh_line *,unsigned int,unsigned int *,int *,kword_t *,unsigned int *);
extern int pf63_lex(const struct dsh_line *,unsigned int,unsigned int *,int *,kword_t *,unsigned int *);
kword_t __test_exit;
static struct dsh_line line;
static kword_t a[DSH_SCRIPT_MAX_TOKENS*16U+2U], b[DSH_SCRIPT_MAX_TOKENS*16U+2U];
static unsigned int seed=81U, cases;
static unsigned int next(unsigned int n)
{
        seed=(seed*25173U+13849U)&0177777U;
        return (seed>>5U)%n;
}
static void pack(const char *s)
{
        unsigned int i;
        dsh_line_clear(&line);
        for(i=0U;s[i];++i)
                line.words[i/6U]|=(kword_t)(s[i]-040)<<(30U-6U*(i%6U));
        line.len=i;
}
static int compare(unsigned int limit)
{
        unsigned int n,m,w,z,i;
        int rc,sc,e,f;
        a[0]=b[0]=012345UL;
        a[sizeof(a)/sizeof(a[0])-1U]=b[sizeof(b)/sizeof(b[0])-1U]=076543UL;
        for(i=1U;i<sizeof(a)/sizeof(a[0])-1U;++i)a[i]=b[i]=01234567UL;
        rc=old_lex(&line,limit,&n,&e,a+1,&w);
        sc=pf63_lex(&line,limit,&m,&f,b+1,&z);
        if(rc!=sc || n!=m || w!=z || e!=f)return 1;
        for(i=0U;i<sizeof(a)/sizeof(a[0]);++i)if(a[i]!=b[i])return 2;
        if(a[0]!=012345UL || a[sizeof(a)/sizeof(a[0])-1U]!=076543UL)return 3;
        sc=pf63_lex(&line,limit,&m,&f,0,&z);
        if(rc!=sc || n!=m || w!=z || e!=f)return 4;
        ++cases;
        return 0;
}
int main(void)
{
        static const char *const fixed[]={"", "#", "  #", "A>>B", "A $(B)", "A # C", "A#B",
            "''", "\"\"", "A''B", "'A\\B'", "\"A\\B\"", "\"A\\$\"", "\"A\\\"B\"", "\"A\\\\B\"",
            "\\ ", "\\", "\"", "'", "\"\\", "A\\", "A 'B", "A \"B", "A; B & C ! D", "A < B > C >> D"};
#ifdef HOST_TEST
        static const char alphabet[]="A ;&!<>()$'\"\\#";
#endif
        char input[181];
        unsigned int i,j,n,k,m,limit;
#ifdef HOST_TEST
        unsigned int v;
#endif
        for(i=0U;i<sizeof(fixed)/sizeof(fixed[0]);++i) {
                pack(fixed[i]);
                for(limit=0U;limit<=DSH_SCRIPT_MAX_TOKENS;++limit)if(compare(limit))return 1;
        }
        /* Every near-limit word length and quote/escape boundary. */
        for(n=60U;n<=68U;++n)for(k=0U;k<4U;++k) {
                input[0]=k==0U?'A':k==1U?'\'':'"';
                for(j=1U;j<n;++j)input[j]=(k==3U && j%3U==1U)?'\\':'A';
                input[n]=k==0U?'A':input[0];input[n+1U]=0;
                pack(input);if(compare(32U))return 2;
        }
#ifdef HOST_TEST
        for(n=0U,m=1U;n<=4U;++n,m*=sizeof(alphabet)-1U)
                for(i=0U;i<m;++i) {
                        v=i;
                        for(j=0U;j<n;++j){input[j]=alphabet[v%(sizeof(alphabet)-1U)];v/=sizeof(alphabet)-1U;}
                        input[n]=0;pack(input);
                        if(compare(32U)||compare(i%5U))return 3;
                }
        m=20000U;
#else
        m=128U;
#endif
        for(i=0U;i<m;++i) {
                n=next(181U);
                for(j=0U;j<n;++j)input[j]=(char)(040+next(64U));
                input[n]=0;pack(input);if(compare(next(33U)))return 4;
        }
#ifdef HOST_TEST
        printf("PASS %u exact lexer comparisons\n",cases);
#endif
        return 0;
}
