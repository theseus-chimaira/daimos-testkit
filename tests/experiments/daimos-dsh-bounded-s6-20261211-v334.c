/* All admitted values; expected quotients use a separate countdown.
 * Compile this same source with GCC and KCC on both PDP-6 emulators. */
#include "dsh_bounded_s6_v334.h"

int main(void)
{
    volatile unsigned int n;
    unsigned int q=0U,r=0U,p=0U;
    for(n=0U;n<512U;++n) {
        if(dsh_q6_v334(n)!=q || dsh_mul6_v334(n)!=p)
            return 1;
        p+=6U;
        if(++r==6U) {
            r=0U;
            ++q;
        }
    }
    return 0;
}
