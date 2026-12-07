/* Test the actual native comparison and portable fallback. A counted
 * record may contain dirty padding and has no fixed-size tail. */
#include "dsh.h"

kword_t __test_exit;
static struct dsh_s6 a, b;
static kword_t record[DSH_S6_MAX_WORDS+1U];

int main(void)
{
        unsigned int n, i, words, shift, j;
        kword_t bit;

        for (n = 0U; n <= DSH_S6_MAX_CHARS; ++n) {
                dsh_s6_clear(&a);
                for (i = 0U; i < n; ++i)
                        if (dsh_s6_append(&a, 040+(int)(i&077U))) return 1;
                words = 1U+(n+5U)/6U;
                if (dsh_s6_pack(&a,record,words) || dsh_s6_copy(&b,&a)) return 2;
                if (!dsh_s6_equal_record(&a,record) || !dsh_s6_equal(&a,&b)) return 3;
                /* Mutate every significant bit, including boundaries. */
                for (i = 0U; i < n; ++i) {
                        shift = 30U-6U*(i%6U);
                        for (j = 0U; j < 6U; ++j) {
                                bit = 1UL<<(shift+j);
                                record[1U+i/6U] ^= bit;
                                b.words[i/6U] ^= bit;
                                if (dsh_s6_equal_record(&a,record) || dsh_s6_equal(&a,&b)) return 4;
                                record[1U+i/6U] ^= bit;
                                b.words[i/6U] ^= bit;
                        }
                }
                /* Poison unused tail bits and all absent words. */
                if (n%6U) {
                        shift = 36U-6U*(n%6U);
                        bit = (1UL<<shift)-1UL;
                        record[words-1U] |= bit;
                        b.words[words-2U] |= bit;
                }
                for (i = words; i <= DSH_S6_MAX_WORDS; ++i) {
                        record[i] = 0777777777777UL;
                        b.words[i-1U] = 0777777777777UL;
                }
                if (!dsh_s6_equal_record(&a,record) || !dsh_s6_equal(&a,&b)) return 5;
                record[0] = n+1U;
                b.len = n+1U;
                if (dsh_s6_equal_record(&a,record) || dsh_s6_equal(&a,&b)) return 6;
                if (dsh_s6_equal_record(&a,0) || dsh_s6_equal(0,&a) ||
                    dsh_s6_equal(&a,0) || dsh_s6_equal_record(0,record)) return 7;
        }
        a.len = b.len = record[0] = 65U;
        if (dsh_s6_equal_record(&a,record) || dsh_s6_equal(&a,&b)) return 8;
        return 0;
}
