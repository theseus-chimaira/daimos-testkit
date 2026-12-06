/* Boundary oracle with deliberately nonzero unused storage and canaries.
 * Kept small enough for instruction-stepped native backends.
 */
#include "edcore.h"

#define CAP 18U
#define GUARD 0123456701234UL
#define ALL 0777777777777UL

static kword_t actual[6], expected[6];
static unsigned int len;

static unsigned int
pattern(unsigned int i, unsigned int bits)
{
        return (i * 13U + 7U) & ((1U << bits) - 1U);
}

static void
put(kword_t *words, unsigned int pos, unsigned int code, unsigned int bits)
{
        unsigned int slots, shift, index;
        kword_t mask;

        slots = 36U / bits;
        index = 1U + pos / slots;
        shift = 36U - (pos % slots + 1U) * bits;
        mask = ((1UL << bits) - 1UL) << shift;
        words[index] = (words[index] & ~mask) | ((kword_t)code << shift);
}

static void
prepare(unsigned int n, unsigned int bits)
{
        unsigned int i, words;

        words = (CAP + 36U / bits - 1U) / (36U / bits);
        for (i = 0U; i < 6U; ++i)
                actual[i] = i == 0U || i > words ? GUARD : ALL;
        for (i = 0U; i < n; ++i)
                put(actual, i, pattern(i, bits), bits);
        for (i = 0U; i < 6U; ++i)
                expected[i] = actual[i];
        len = n;
}

static int
edit(unsigned int pos, int code, unsigned int cap, unsigned int bits)
{
        if (bits == EDCORE_SIXBIT)
                return edcore_s6_edit(actual + 1, &len, cap, pos, code);
        return edcore_a7_edit(actual + 1, &len, cap, pos, code);
}

static int
same(void)
{
        unsigned int i;

        for (i = 0U; i < 6U; ++i)
                if (actual[i] != expected[i])
                        return 0;
        return 1;
}

static int
valid(unsigned int n, unsigned int pos, int code, unsigned int bits)
{
        unsigned int slots, first, last, i, newlen;

        prepare(n, bits);
        slots = 36U / bits;
        first = pos / slots;
        newlen = code == EDCORE_ERASE ? n - 1U : n + 1U;
        last = ((newlen > n ? newlen : n) - 1U) / slots;
        /* Rebuild only affected words, independently of the shift algorithm.
         * Preserve dirty padding in untouched words, clear it in edited ones.
         */
        for (i = first; i <= last; ++i)
                expected[i + 1U] = 0;
        for (i = first * slots; i < newlen; ++i) {
                if (code == EDCORE_ERASE)
                        put(expected, i, pattern(i < pos ? i : i + 1U, bits),
                            bits);
                else if (i == pos)
                        put(expected, i, (unsigned int)code, bits);
                else
                        put(expected, i, pattern(i < pos ? i : i - 1U, bits),
                            bits);
        }
        return edit(pos, code, CAP, bits) == 0 && len == newlen && same();
}

int
main(void)
{
        unsigned int bits, slots;

        for (bits = 6U; bits <= 7U; ++bits) {
                slots = 36U / bits;
                if (!valid(0U, 0U, 0, bits) ||
                    !valid(1U, 0U, EDCORE_ERASE, bits) ||
                    !valid(slots, slots, 1, bits) ||
                    !valid(slots + 1U, slots, EDCORE_ERASE, bits) ||
                    !valid(2U * slots, slots - 1U, 2, bits) ||
                    !valid(2U * slots + 1U, slots - 1U, EDCORE_ERASE, bits) ||
                    !valid(CAP - 1U, 0U, 0, bits) ||
                    !valid(CAP, 0U, EDCORE_ERASE, bits) ||
                    !valid(CAP - 1U, CAP - 1U, 3, bits) ||
                    !valid(CAP, CAP - 1U, EDCORE_ERASE, bits))
                        return (int)bits;
                prepare(7U, bits);
                if (edit(8U, 0, CAP, bits) != -1 ||
                    edit(0U, -2, CAP, bits) != -1 ||
                    edit(0U, (int)(1U << bits), CAP, bits) != -1 ||
                    edit(01000000U, 0, CAP, bits) != -1 ||
                    edit(0U, 0, 01000000U, bits) != -1 ||
                    edit(0U, 0, 6U, bits) != -1 ||
                    len != 7U || !same())
                        return 20 + (int)bits;
                len = 01000000U;
                if (edit(0U, 0, CAP, bits) != -1 ||
                    len != 01000000U || !same())
                        return 30 + (int)bits;
        }
        return 0;
}
