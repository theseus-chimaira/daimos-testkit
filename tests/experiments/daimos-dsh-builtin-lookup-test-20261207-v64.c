/* Compare the actual generated lookup against the old text oracle.
 * Exercise every significant digit mutation, all legal lengths, and
 * dirty unused bits. The compiler must not access absent operands.
 */
#include "dsh.h"
#if !defined(__PDP10__) && !defined(__COMPILER_KCC__)
#include <stdio.h>
#endif
#include "lookup-v64.inc"
kword_t __test_exit;
static const char *const names[]={
        "EXIT","CD","SET","UNSET","EXPORT","UMASK","SHIFT","READ",
        "SOURCE",".","RETURN","JOBS","WAIT","FG","BG","ALIAS","UNALIAS"
};
static unsigned long cases;
#ifdef DSH_BUILTIN_CURATED
/* AAP single-step budget: keep all lengths, use representative
 * significant and unused digits and all two-digit names. */
#define DIGIT_STEP 7U
#define PAD_STEP 63U
#else
#define DIGIT_STEP 1U
#define PAD_STEP 1U
#endif

static int oracle(const struct dsh_s6 *name)
{
        unsigned int i;
        for(i=0;i<sizeof(names)/sizeof(names[0]);++i)
                if(dsh_s6_eq_text(name,names[i]))return (int)i;
        return -1;
}

static int check(const struct dsh_s6 *name)
{
        ++cases;
        return dsh_builtin_id(name)==oracle(name);
}

int main(void)
{
        struct dsh_s6 n,t;
        unsigned int i,j,k,len,shift,word;
        kword_t mask;
        for(i=0;i<sizeof(names)/sizeof(names[0]);++i) {
                dsh_s6_clear(&n);
                for(j=0;names[i][j];++j)
                        if(dsh_s6_append(&n,names[i][j]))return 1;
                if(dsh_builtin_id(&n)!=(int)i)return 2;
                for(len=0;len<=DSH_S6_MAX_CHARS;++len) {
                        t=n;t.len=len;
                        if(!check(&t))return 3;
                }
                /* Every possible single SIXBIT digit substitution,
                 * including leading and trailing spaces. */
                for(j=0;j<n.len;++j) {
                        word=j/6U;shift=30U-6U*(j%6U);
                        mask=077UL<<shift;
                        for(k=0;k<64U;k+=DIGIT_STEP) {
                                t=n;
                                t.words[word]=(t.words[word]&~mask)|
                                    ((kword_t)k<<shift);
                                if(!check(&t))return 4;
                        }
                }
                /* A legal name may have arbitrary padding and absent
                 * words; compare only significant characters. */
                for(j=n.len;j<66U;++j) {
                        word=j/6U;shift=30U-6U*(j%6U);
                        for(k=0;k<64U;k+=PAD_STEP) {
                                t=n;
                                t.words[word]|=(kword_t)k<<shift;
                                if(!check(&t))return 5;
                        }
                }
        }
        /* Exhaust all two-digit names and leading-space
         * ambiguity with longer right-justified keys. */
        for(i=0;i<64U;++i)for(j=0;j<64U;++j) {
                dsh_s6_clear(&t);t.len=2U;
                t.words[0]=((kword_t)i<<30U)|((kword_t)j<<24U);
                if(!check(&t))return 6;
        }
#if !defined(__PDP10__) && !defined(__COMPILER_KCC__)
        printf("PASS %lu exact builtin classifications\n",cases);
#endif
        return 0;
}
