/* Independent, character-at-a-time oracle for the production packed editor. */
#include "edcore.h"

#define CAPACITY 180U
#define GUARD 0123456701234UL

static kword_t actual[38], expected[38];
static unsigned int len;

static unsigned int
pattern(unsigned int i, unsigned int bits)
{
        return (i * 37U + 17U) & ((1U << bits) - 1U);
}

static void
put(kword_t *words, unsigned int pos, unsigned int code, unsigned int bits)
{
        unsigned int slots, shift;

        slots = 36U / bits;
        shift = 36U - (pos % slots + 1U) * bits;
        words[1U + pos / slots] |= (kword_t)code << shift;
}

static void
reset(unsigned int n, unsigned int bits)
{
        unsigned int i;

        for (i = 0U; i < 38U; ++i)
                actual[i] = expected[i] = 0;
        actual[0] = expected[0] = GUARD;
        actual[37] = expected[37] = GUARD;
        if (bits == EDCORE_SIXBIT)
                actual[31] = expected[31] = GUARD;
        for (i = 0U; i < n; ++i)
                put(actual, i, pattern(i, bits), bits);
        len = n;
}

static int
same(void)
{
        unsigned int i;

        for (i = 0U; i < 38U; ++i)
                if (actual[i] != expected[i])
                        return 0;
        return 1;
}

/* Select the link-time specialization in the test oracle only. */
static int
insert(kword_t *words, unsigned int *length, unsigned int capacity,
    unsigned int pos, unsigned int code, unsigned int bits)
{
        if (bits == EDCORE_SIXBIT)
                return edcore_s6_edit(words, length, capacity, pos, (int)code);
        return edcore_a7_edit(words, length, capacity, pos, (int)code);
}

static int
erase(kword_t *words, unsigned int *length, unsigned int pos,
    unsigned int bits)
{
        if (bits == EDCORE_SIXBIT)
                return edcore_s6_edit(words, length, CAPACITY, pos, EDCORE_ERASE);
        return edcore_a7_edit(words, length, CAPACITY, pos, EDCORE_ERASE);
}

static int
check(unsigned int n, unsigned int pos, unsigned int bits)
{
        unsigned int i, code;

        reset(n, bits);
        code = (1U << bits) - 1U;
        if (n < CAPACITY) {
                for (i = 0U; i < n; ++i)
                        put(expected, i < pos ? i : i + 1U,
                            pattern(i, bits), bits);
                put(expected, pos, code, bits);
                if (insert(actual + 1, &len, CAPACITY, pos,
                    code, bits) != 0 || len != n + 1U || !same())
                        return 1;
                /* Insertion followed by deletion must restore the exact
                 * packed representation, including unused fields. */
                reset(n, bits);
                for (i = 0U; i < n; ++i)
                        put(expected, i, pattern(i, bits), bits);
                if (insert(actual + 1, &len, CAPACITY, pos,
                    code, bits) != 0 ||
                    erase(actual + 1, &len, pos, bits) != 0 ||
                    len != n || !same())
                        return 2;
        }
        if (pos < n) {
                reset(n, bits);
                for (i = 0U; i < n; ++i)
                        if (i != pos)
                                put(expected, i < pos ? i : i - 1U,
                                    pattern(i, bits), bits);
                if (erase(actual + 1, &len, pos, bits) != 0 ||
                    len != n - 1U || !same())
                        return 3;
        }
        return 0;
}

static int
reject(unsigned int bits)
{
        unsigned int i;

        reset(CAPACITY, bits);
        for (i = 0U; i < CAPACITY; ++i)
                put(expected, i, pattern(i, bits), bits);
        if (insert(actual + 1, &len, CAPACITY, 0U, 0U, bits) != -1 ||
            insert(actual + 1, &len, CAPACITY + 1U, len + 1U,
                0U, bits) != -1 ||
            insert(actual + 1, &len, CAPACITY + 1U, 0U,
                1U << bits, bits) != -1 ||
            erase(actual + 1, &len, len, bits) != -1 ||
            len != CAPACITY || !same())
                return 4;
        return 0;
}

int
main(void)
{
        unsigned int bits, n, pos;
        int rc;

        for (bits = 6U; bits <= 7U; ++bits) {
                for (n = 0U; n <= CAPACITY; ++n) {
#ifdef EDCORE_NATIVE_SMALL
                        if (n > 12U && n < 174U)
                                continue;
#endif
                        for (pos = 0U; pos <= n; ++pos) {
#ifdef EDCORE_NATIVE_SMALL
                                if (n > 12U && pos > 7U && pos + 7U < n)
                                        continue;
#endif
                                rc = check(n, pos, bits);
                                if (rc != 0)
                                        return rc + (int)(bits - 6U) * 10;
                        }
                }
                rc = reject(bits);
                if (rc != 0)
                        return rc;
        }
        return 0;
}
