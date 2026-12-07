#include "dsh.h"

/* Historical v25 implementation, no longer linked into DSH. */
/* Portable reference for the native overlapping BLT implementation. */
kword_t **
dsh_s6_compact_argv_v25(struct dsh_s6 *argv, unsigned int count)
{
        struct dsh_s6 scratch;
        kword_t *dst, *start;
        kword_t **index;
        unsigned int i, n, words;

        if (argv == 0 || count == 0U || count > DSH_MAX_ARGS)
                return 0;
        words = 0U;
        for (i = 0U; i < count; ++i) {
                if (argv[i].len > DSH_S6_MAX_CHARS)
                        return 0;
                words += 1U + (argv[i].len + 5U) / 6U;
        }
        if (words + count + 2U >= count * (sizeof(*argv)/sizeof(kword_t)))
                return 0;
        start = dst = (kword_t *)argv;
        for (i = 0U; i < count; ++i) {
                (void)dsh_s6_copy(&scratch, &argv[i]);
                n = 1U + (scratch.len + 5U) / 6U;
                (void)dsh_s6_pack(&scratch, dst, n);
                dst += n;
        }
        index = (kword_t **)dst;
        dst = start;
        for (i = 0U; i < count; ++i) {
                index[i] = dst;
                dst += 1U + ((unsigned int)dst[0] + 5U) / 6U;
        }
        return index;
}
