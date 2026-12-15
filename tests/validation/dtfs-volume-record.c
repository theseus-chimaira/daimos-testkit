/* Native source-linked tests of the real RBN0 validator and transactions.
 * Only raw Type-551 I/O and cache/poison callbacks are simulated here.
 */
typedef unsigned long word;
#define MASK 0777777777777UL
#define MAGIC 0446466575400UL
#define DIRTY 0552255225522UL
#define SALT 0246134572610UL
#define ID 0123456701234UL
#define N 128U

word __test_exit;
static word media[N], scratch[N];
static unsigned int reads, writes, poison, evicts, mode, bad;

int dtfs_intent_validate(word *p);
int dtfs_intent_arm(unsigned int unit, word id, word *p);
int dtfs_intent_verify(unsigned int unit, word id, word *p);
int dtfs_intent_clean(unsigned int unit, word id, word *p);

static void copy(word *out, const word *in)
{
        unsigned int i;
        for (i = 0; i < N; ++i)
                out[i] = in[i];
}

static void record(word *p, word id, word state)
{
        unsigned int i;
        for (i = 0; i < N; ++i)
                p[i] = 0;
        p[0] = MAGIC;
        p[1] = id;
        p[2] = MASK ^ MAGIC ^ id;
        p[3] = state;
        p[4] = MASK ^ MAGIC ^ id ^ state ^ SALT;
}

static void reset(word state, unsigned int fault)
{
        record(media, ID, state);
        copy(scratch, media);          /* deliberately stale valid buffer */
        reads = writes = poison = evicts = bad = 0;
        mode = fault;
}

int dtfs_dtc_read_jump(unsigned int unit, unsigned int block, word *p)
{
        ++reads;
        if (unit != 3U || block != 0U || p != scratch) {
                ++bad;
                return -1;
        }
        if ((mode == 1U && reads == 1U) || (mode == 5U && reads == 2U))
                return -1;
        if ((mode == 2U && reads == 1U) || (mode == 6U && reads == 2U))
                return 0;
        if (mode == 7U && reads == 2U)
                record(media, ID ^ 1UL, media[3]);
        copy(p, media);
        return 0;
}

int dtfs_dtc_write_jump(unsigned int unit, unsigned int block, word *p)
{
        ++writes;
        if (unit != 3U || block != 0U || p != scratch || !evicts) {
                ++bad;
                return -1;
        }
        if (mode == 3U) {
                media[3] = p[3];       /* torn state, old seal */
                return -1;
        }
        if (mode != 4U)
                copy(media, p);
        return 0;
}

int dtfs_mark_unit_suspect(unsigned int unit, unsigned int flags)
{
        if (unit != 3U || flags != 0400000U)
                ++bad;
        ++poison;
        return 0;
}

int bcache_invalidate_all(void)
{
        ++evicts;
        return 0;
}

static int validator(void)
{
        unsigned int i;
        reset(0, 0);
        if (dtfs_intent_validate(media) != 0 || dtfs_intent_validate((word *)0) != -1)
                return 1;
        record(media, ID, DIRTY);
        if (dtfs_intent_validate(media) != 1)
                return 2;
        for (i = 0; i < N; ++i) {
                record(media, ID, 0);
                media[i] ^= 1UL;
                if (dtfs_intent_validate(media) != -1)
                        return 3;
        }
        record(media, 0, 0);
        if (dtfs_intent_validate(media) != -1)
                return 4;
        record(media, ID, 1);
        if (dtfs_intent_validate(media) != -1)
                return 5;
        for (i = 0; i < N; ++i)
                media[i] = 0;
        if (dtfs_intent_validate(media) != -1)
                return 6;
        media[0] = 0446451440000UL;      /* former DTID */
        media[1] = ID;
        media[2] = 0765432107654UL;
        media[3] = MASK ^ media[0] ^ media[1] ^ media[2];
        if (dtfs_intent_validate(media) != -1)
                return 7;
        media[0] = MAGIC;              /* former six-word DTVOL */
        media[3] = MASK ^ media[0] ^ media[1] ^ media[2];
        media[4] = 0;
        media[5] = media[3] ^ SALT;
        if (dtfs_intent_validate(media) != -1)
                return 8;
        return 0;
}

static int transaction(int (*fn)(unsigned int, word, word *),
    word initial, word final)
{
        unsigned int i;
        reset(initial, 0);
        if (fn(3U, ID, scratch) || reads != 2U || writes != 1U || poison ||
            bad || media[1] != ID || media[3] != final ||
            dtfs_intent_validate(media) != (final == DIRTY))
                return 1;
        for (i = 1U; i <= 7U; ++i) {
                reset(initial, i);
                if (fn(3U, ID, scratch) != -1 || bad ||
                    writes != (i >= 3U) ||
                    (i >= 3U && poison != 1U))
                        return 2;
        }
        reset(initial, 0);
        if (fn(3U, ID ^ 1UL, scratch) != -1 || writes || bad)
                return 3;
        reset(initial, 0);
        if (fn(3U, 0, scratch) != -1 || reads || writes || bad)
                return 4;
        reset(initial, 0);
        if (fn(3U, ID, (word *)0) != -1 || reads || writes || bad)
                return 5;
        reset(final, 0);
        if (fn(3U, ID, scratch) != -1 || writes || bad)
                return 6;
        return 0;
}

int main(void)
{
        int rc;
        unsigned int i;
        rc = validator();
        if (rc) return rc;
        rc = transaction(dtfs_intent_arm, 0, DIRTY);
        if (rc) return 10 + rc;
        rc = transaction(dtfs_intent_clean, DIRTY, 0);
        if (rc) return 20 + rc;
        reset(DIRTY, 0);
        if (dtfs_intent_verify(3U, ID, scratch) || reads != 1U || writes || poison || bad)
                return 31;
        for (i = 1U; i <= 2U; ++i) {
                reset(DIRTY, i);
                if (dtfs_intent_verify(3U, ID, scratch) != -1 ||
                    writes || poison != 1U || bad)
                        return 32;
        }
        reset(DIRTY, 0);
        if (dtfs_intent_verify(3U, ID ^ 1UL, scratch) != -1 || writes || poison != 1U)
                return 33;
        reset(0, 0);
        if (dtfs_intent_verify(3U, ID, scratch) != -1 || writes || poison != 1U)
                return 34;
        return 0;
}
