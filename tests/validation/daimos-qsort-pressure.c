/* Exercise generic byte-width heapsort, including unaligned bases. */
extern void qsort(void *, unsigned int, unsigned int,
    int (*)(const void *, const void *));

#define COUNT 37U
#ifdef QSORT_COUNT
#if QSORT_COUNT > COUNT
#error QSORT_COUNT exceeds fixture storage
#endif
static const unsigned int counts[] = { QSORT_COUNT };
#else
static const unsigned int counts[] = { 2U, 3U, 36U, COUNT };
#endif
#if defined(__PDP10__) || defined(__COMPILER_KCC__)
#define VALUE_MASK 0777U
#else
#define VALUE_MASK 0377U
#endif
#define ROOM  (COUNT * 9U + 8U)
static unsigned char data[ROOM];
static unsigned int histogram[64];
static unsigned int reverse, nested;
static unsigned char secondary[4] = { 3, 0, 2, 1 };

static int
compare(const void *a, const void *b)
{
        int d = (int)*(const unsigned char *)a -
            (int)*(const unsigned char *)b;
        if (nested == 1) {
                nested = 2;
                qsort(secondary, 4U, 1U, compare);
                nested = 0;
        }
        return reverse ? -d : d;
}

/* Word-aligned records exercise conversion between byte and word pointers,
 * including a comparator that dereferences a native structure. */
struct record {
        long key;
        long tag;
};

static int
compare_record(const void *av, const void *bv)
{
        const struct record *a = (const struct record *)av;
        const struct record *b = (const struct record *)bv;
        return a->key < b->key ? -1 : a->key > b->key;
}

int
main(void)
{
        unsigned int i, j, width, off, pattern, val, key, n, before, run;
        struct record records[9];
        unsigned char *p;
        for (run = 0; run < sizeof(counts)/sizeof(counts[0]); ++run) {
                n = counts[run];
                for (width = 1U; width <= 9U; ++width) {
                        for (off = 0U; off < 4U; ++off) {
                                pattern = (width + off) % 4U;
                                reverse = off & 1U;
                                p = data;
                                for (i = 0; i < ROOM; ++i)
                                        *p++ = VALUE_MASK;
                                before = 0U;
                                for (i = 0; i < 64U; ++i)
                                        histogram[i] = 0U;
                                p = data + off;
                                for (i = 0; i < n; ++i) {
                                        if (pattern == 0) key = i;
                                        else if (pattern == 1) key = n - i;
                                        else if (pattern == 2) key = i % 3U;
                                        else key = (i * 13U + 11U) % n;
                                        ++histogram[key];
                                        for (j = 0; j < width; ++j) {
                                                val = (key + 73U * j) & VALUE_MASK;
                                                *p++ = val;
                                                before += val;
                                        }
                                }
                                qsort(data + off, n, width, compare);
                                p = data + off;
                                for (i = 0; i < n; ++i) {
                                        key = *p;
                                        if (key >= 64U || !histogram[key]) return 6;
                                        --histogram[key];
                                        if (i && compare(p - width, p) > 0)
                                                return 1;
                                        for (j = 0; j < width; ++j) {
                                                val = *p++;
                                                if (val != ((key + 73U*j) & VALUE_MASK))
                                                        return 2;
                                                before -= val;
                                        }
                                }
                                if (before) return 3;
                                for (i = 0; i < 64U; ++i)
                                        if (histogram[i]) return 6;
                                for (i = off + n*width; i < ROOM; ++i)
                                        if (*p++ != VALUE_MASK) return 5;
                                p = data;
                                for (i = 0; i < off; ++i)
                                        if (*p++ != VALUE_MASK) return 4;
                        }
                }
        }
        /* Check early returns, followed by a recursive callback. */
        data[0] = 3; data[1] = 2; data[2] = 1; data[3] = 0;
        qsort(0, 2, 1, compare);
        qsort(data, 2, 1, 0);
        qsort(data, 0, 1, compare);
        qsort(data, 1, 1, compare);
        qsort(data, 2, 0, compare);
        if (data[0] != 3 || data[1] != 2 || data[2] != 1 || data[3] != 0)
                return 7;
        nested = 1;
        reverse = 0;
        qsort(data, 4, 1, compare);
        for (i = 0; i < 4U; ++i)
                if (data[i] != i || secondary[i] != i)
                        return 8;
        if (nested != 0) return 9;
        for (i = 0; i < 9U; ++i) {
                records[i].key = (long)((i * 7U) % 9U) - 4L;
                records[i].tag = records[i].key ^ 012345L;
        }
        qsort(records, 9U, sizeof(records[0]), compare_record);
        for (i = 0; i < 9U; ++i)
                if (records[i].key != (long)i - 4L ||
                    records[i].tag != (records[i].key ^ 012345L))
                        return 10;
        return 0;
}
