/* v1555: strict C89 host test for the current one-word DTFS native probe.
 * Raw physical directory and RBN0 I/O are deterministic test callbacks.
 * Probe success never authorizes a writable mount: KCORE rechecks RBN0.
 */
#include "dtfs_media.h"
#include "dtfs_intent.h"
#include "dtfs_probe.h"
#include "dsys.h"
#include <stdio.h>
#include <string.h>

static kword_t dir_words[DTFS_BLOCK_WORDS];
static kword_t id_words[DTFS_BLOCK_WORDS];
static unsigned int raw_reads;
static int fail_id_read;

int
dsys_dtc_read_block(unsigned int unit, unsigned int block, kword_t *out)
{
        const kword_t *input;

        if (unit != 3U)
                return -1;
        ++raw_reads;
        if (block == DTFS_DIR_BLOCK)
                input = dir_words;
        else if (block == DTFS_ID_BLOCK && !fail_id_read)
                input = id_words;
        else
                return -1;
        memcpy(out, input, sizeof(id_words));
        return 0;
}

static void
make_valid_dir(void)
{
        memset(dir_words, 0, sizeof(dir_words));
        dir_words[0] = (kword_t)DTFS_OWNER_RESERVED << 31U;
        dir_words[14] = (kword_t)DTFS_OWNER_RESERVED << 21U;
        dir_words[82] = ((kword_t)DTFS_OWNER_NATIVE_TAG << 11U) |
            ((kword_t)DTFS_OWNER_NATIVE_TAG << 6U) |
            ((kword_t)DTFS_OWNER_NATIVE_TAG << 1U);
        dir_words[DTFS_MAGIC_WORD] = DTFS_NATIVE_MAGIC;
}

static void
seal(void)
{
        id_words[2] = 0777777777777UL ^ id_words[0] ^ id_words[1];
        id_words[4] = id_words[2] ^ id_words[3] ^ 0246134572610UL;
}

static void
stamp(void)
{
        memset(id_words, 0, sizeof(id_words));
        id_words[0] = 0446466575400UL;
        id_words[1] = 0123456701234UL;
        seal();
}

static int
check(const char *name, int expected)
{
        int actual;

        raw_reads = 0U;
        actual = dtfs_probe_unit(3U);
        if (actual != expected || raw_reads != 2U) {
                fprintf(stderr, "FAIL v1555 %s: got %d reads %u, expected %d\n",
                    name, actual, raw_reads, expected);
                return 1;
        }
        printf("PASS v1555: %s\n", name);
        return 0;
}

int
main(void)
{
        make_valid_dir();
        stamp();
        if (check("DTVOL CLEAN format probed", SYS_DTFS_TYPE_NATIVE)) return 1;
        id_words[3] = 0552255225522UL;
        seal();
        if (check("DTVOL DIRTY refused", -1)) return 1;
        stamp(); id_words[4] ^= 1UL;
        if (check("torn DTVOL seal refused", -1)) return 1;
        stamp(); id_words[2] ^= 1UL;
        if (check("bad identity check refused", -1)) return 1;
        stamp(); id_words[64] = 1UL;
        if (check("DTVOL reserved padding refused", -1)) return 1;
        stamp(); id_words[3] = 1UL; seal();
        if (check("unknown checked state refused", -1)) return 1;
        stamp(); id_words[1] = 0UL; seal();
        if (check("zero identity refused", -1)) return 1;
        stamp(); id_words[0] = 0446451440000UL;
        id_words[2] = 0654321076543UL;
        id_words[3] = 0777777777777UL ^ id_words[0] ^ id_words[1] ^ id_words[2];
        id_words[4] = 0UL;
        if (check("former DTID refused", -1)) return 1;
        id_words[0] = 0446466575400UL;
        id_words[3] = 0777777777777UL ^ id_words[0] ^ id_words[1] ^ id_words[2];
        id_words[5] = id_words[3] ^ 0246134572610UL;
        if (check("former 72-bit DTVOL refused", -1)) return 1;
        stamp(); id_words[0] = 0446466575421UL; seal();
        if (check("retired identity magic refused", -1)) return 1;
        stamp(); id_words[0] = 0446466575422UL; seal();
        if (check("retired durable magic refused", -1)) return 1;
        memset(id_words, 0, sizeof(id_words));
        if (check("zero legacy refused", -1)) return 1;
        id_words[2] = 1UL;
        if (check("partial record refused", -1)) return 1;
        stamp(); fail_id_read = 1;
        if (check("unreadable header refused", -1)) return 1;
        if (dtfs_probe_unit(8U) != -1) return 1;
        puts("PASS: outside physical unit range refused");
        fail_id_read = 0;
        make_valid_dir();
        dir_words[DTFS_MAGIC_WORD] = 0446446632021UL;
        raw_reads = 0;
        if (dtfs_probe_unit(3U) != -1 || raw_reads != 1U) return 1;
        puts("PASS: former directory magic refused");
        fail_id_read = 0;
        memset(dir_words, 0, sizeof(dir_words));
        dir_words[0] = 01736UL << 26U;
        dir_words[14] = 036UL << 26U;
        dir_words[0122] = 07777776UL;
        raw_reads = 0U;
        if (dtfs_probe_unit(3U) != -1 || raw_reads != 1U)
                return 1;
        memset(dir_words, 0, sizeof(dir_words));
        dir_words[056] = 0757367573674UL;
        dir_words[067] = 0660000000000UL;
        dir_words[0177] = 0777777777776UL;
        raw_reads = 0U;
        if (dtfs_probe_unit(3U) != -1 || raw_reads != 1U)
                return 1;
        puts("PASS: TENEX and ITS media refused without foreign reads");

        return 0;
}
