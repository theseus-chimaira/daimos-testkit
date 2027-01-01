#include "u.h"

/* Host reference implementations of the shared native SIXBIT leaves.
 * The native guest test uses the real assembler implementations. */
static unsigned int
s6_digit(const kword_t *p, unsigned int i)
{
        return (unsigned int)((p[i/6U] >> (30U-6U*(i%6U))) & 077UL);
}

int
u_s6_find(const kword_t *p, unsigned int len, unsigned int first,
    unsigned int digit)
{
        while (first < len) {
                if (s6_digit(p, first) == digit)
                        return (int)first;
                ++first;
        }
        return -1;
}

int
u_s6_match(const kword_t *src, unsigned int last, const kword_t *pattern,
    unsigned int first, unsigned int count)
{
        unsigned int i, j;

        for (i = 0U; i <= last; ++i) {
                for (j = 0U; j < count; ++j)
                        if (s6_digit(src, i+j) != s6_digit(pattern, first+j))
                                break;
                if (j == count)
                        return 1;
        }
        return 0;
}

void
u_s6_slice(kword_t *dst, const kword_t *src, unsigned int first,
    unsigned int count)
{
        unsigned int i;
        for (i = 0U; i < (count+5U)/6U; ++i)
                dst[i] = 0UL;
        for (i = 0U; i < count; ++i)
                dst[i/6U] |= (kword_t)s6_digit(src, first+i) <<
                    (30U-6U*(i%6U));
}

int
u_s6_uint(const kword_t *p, unsigned int len, unsigned int first,
    unsigned int radix, unsigned int max)
{
        unsigned int v = 0U, d;
        if (first >= len)
                return -1;
        while (first < len) {
                d = s6_digit(p, first++);
                if (d < 020U || d >= 020U + radix)
                        return -1;
                v = v*radix + d-020U;
                if (v > max)
                        return -1;
        }
        return (int)v;
}

