typedef unsigned long kword_t;

#define BLOCK_WORDS 0200U
#define DATA_WORDS 0177U

kword_t fs_block_workspace[BLOCK_WORDS];
static kword_t b5[BLOCK_WORDS];
static kword_t b6[BLOCK_WORDS];
static int writes;
int __test_exit;
unsigned int dtfs_media[4];
kword_t dtfs_media_base;

int dtfs_chain_walk(unsigned int, unsigned int, unsigned int, kword_t *,
    unsigned int, int);
unsigned int dtfs_block_info(kword_t, unsigned int, unsigned int *);

static void copy(kword_t *d, const kword_t *s)
{
        unsigned int i;
        for (i = 0; i < BLOCK_WORDS; ++i)
                d[i] = s[i];
}

unsigned int dtfs_owner(unsigned int base, unsigned int index)
{
        if (base == 0U && (index == 5U || index == 6U))
                return 3U;
        return 0U;
}

int dtfs_dtc_read(unsigned int unit, unsigned int block, kword_t *buf)
{
        (void)unit;
        if (block == 5U) copy(buf, b5);
        else if (block == 6U) copy(buf, b6);
        else return -1;
        return 0;
}

int dtfs_dtc_write(unsigned int unit, unsigned int block, kword_t *buf)
{
        (void)unit;
        if (block == 5U) copy(b5, buf);
        else if (block == 6U) copy(b6, buf);
        else return -1;
        ++writes;
        return 0;
}

void fs_copy_words(const kword_t *src, kword_t *dst, unsigned int n)
{
        unsigned int i;
        for (i = 0; i < n; ++i)
                dst[i] = src[i];
}

static void init_native(void)
{
        unsigned int i;
        for (i = 0; i < BLOCK_WORDS; ++i) { b5[i] = 0; b6[i] = 0; }
        b5[0] = ((kword_t)6U << 18) | ((kword_t)5U << 8) | DATA_WORDS;
        b6[0] = ((kword_t)5U << 8) | 3U;
        for (i = 1; i < BLOCK_WORDS; ++i) b5[i] = 01000U + i;
        b6[1] = 02001U; b6[2] = 02002U; b6[3] = 02003U;
}

static int test_native(void)
{
        kword_t out[8];
        int n;
        init_native();
        n = dtfs_chain_walk(0U, 2U, 0U, (kword_t *)0, 0U, 0);
        if (n != 130) return 1;
        n = dtfs_chain_walk(0U, 2U, 126U, out, 4U, 0);
        if (n != 4 || out[0] != b5[127] || out[1] != b6[1] ||
            out[2] != b6[2] || out[3] != b6[3]) return 2;
        out[0] = 012345UL; out[1] = 067543UL;
        writes = 0;
        n = dtfs_chain_walk(0U, 2U, 126U, out, 2U, 1);
        if (n != 2 || writes != 2 || b5[127] != out[0] ||
            b6[1] != out[1]) return 3;
        return 0;
}

static int test_block_info(void)
{
        kword_t node;
        unsigned int first;
        unsigned int n;
        node = (kword_t)0102U << 18;
        init_native();
        dtfs_media[0] = 0U;
        first = 0777U;
        n = dtfs_block_info(node, 2U, &first);
        if (n != 2U || first != 5U) return 8;
        dtfs_media[0] = 012345100003UL;
        first = 0777U;
        n = dtfs_block_info(node, 2U, &first);
        if (n != 2U || first != 5U) return 9;
        return 0;
}

static int test_corrupt(void)
{
        kword_t out[1];
        int n;
        init_native();
        b5[0] = ((kword_t)6U << 18) | ((kword_t)5U << 8) | 0200U;
        n = dtfs_chain_walk(0U, 2U, 0U, out, 1U, 0);
        if (n != -1) return 11;
        init_native();
        b5[0] = ((kword_t)7U << 18) | ((kword_t)5U << 8) | DATA_WORDS;
        n = dtfs_chain_walk(0U, 2U, 0U, out, 1U, 0);
        if (n != 1) return 12;
        n = dtfs_chain_walk(0U, 2U, DATA_WORDS, out, 1U, 0);
        if (n != -1) return 13;
        return 0;
}

int main(void)
{
        int r;
        dtfs_media_base = (kword_t)(unsigned long)dtfs_media;
        r = test_native(); if (r) return r;
        r = test_block_info(); if (r) return r;
        r = test_corrupt(); if (r) return r;
        return 0;
}
