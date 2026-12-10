/* Exercise every tail position in capacities 0..11, including empty
 * and full records. Check exact retained characters and both guards. */
#include "u.h"
kword_t __test_exit;
#define GUARD 012345670123UL
static kword_t words[14];
int main(void)
{
        unsigned int cap, len, i, j;
        kword_t expect;
        for (cap = 0; cap <= 11; ++cap) {
                for (len = 0; len <= 6U * cap; ++len) {
                        for (i = 0; i < 14; ++i) words[i] = GUARD;
                        words[1] = 6U * cap;
                        for (i = 0; i < cap; ++i) words[i+2] = 0777777777777UL;
                        u_s6_truncate_v297(words+1,len,cap);
                        if (words[0] != GUARD || words[1] != len) return 1;
                        for (i = 0; i < cap; ++i) {
                                expect = 0;
                                for (j = 0; j < 6; ++j)
                                        if (6U*i+j < len)
                                                expect |= 077UL << (30U-6U*j);
                                if (words[i+2] != expect) return 2;
                        }
                        for (i = cap+2; i < 14; ++i)
                                if (words[i] != GUARD) return 3;
                }
        }
        return 0;
}
