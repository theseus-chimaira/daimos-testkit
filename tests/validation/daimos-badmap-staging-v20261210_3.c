/* Exercise production KINIT staging leaves with a controlled disk sector.
 * These tests cover the in-place shared scratch contract, not boot timing. */
#include <stdio.h>
#include <string.h>
#include "badmap.h"
#include "blockset_boot.h"

static struct blockset blockset_boot_state;
static kword_t blockset_boot_badmap_start = 1UL;
static kword_t blockset_boot_badmap_blocks = 1UL;
kword_t kinit_block_scratch_v20261210_1[BLOCKSET_BLOCK_WORDS];
static kword_t sector[BLOCKSET_BLOCK_WORDS];
static unsigned int reads;
static unsigned int fail_read;

static kword_t
blockset_boot_unit_limit(void)
{
        return 010000UL;
}

int
blockset_boot_read(kword_t blockno, kword_t block[BLOCKSET_BLOCK_WORDS])
{
        ++reads;
        if (blockno != 1UL || reads == fail_read)
                return -1;
        memcpy(block, sector, sizeof(sector));
        return 0;
}

#include "actual-badmap-v20261210_3.c"

static void
setup(void)
{
        memset(sector, 0, sizeof(sector));
        memset(kinit_block_scratch_v20261210_1, 0,
            sizeof(kinit_block_scratch_v20261210_1));
        blockset_boot_state.members = 1U;
        blockset_boot_badmap_blocks = 1UL;
        sector[0] = BADMAP_MAGIC;
        sector[2] = 2UL;
        sector[4] = (1UL << 18) | 010UL;
        sector[5] = (2UL << 18) | 011UL;
        reads = fail_read = 0U;
}

static int
stage(void)
{
        unsigned int count = blockset_boot_badmap_count();
        if (count == 0U)
                return -1;
        return blockset_boot_badmap_load(blockset_boot_badmap_staged(), count);
}

int
main(void)
{
        kword_t *staged;
        setup();
        if (stage() != 0 || reads != 3U)
                return 1;
        staged = blockset_boot_badmap_staged();
        if (staged != kinit_block_scratch_v20261210_1 + BADMAP_HEADER_WORDS ||
            staged[0] != sector[4] || staged[1] != sector[5])
                return 2;
        setup(); sector[5] = sector[4];
        if (stage() == 0) return 3;
        setup(); sector[5] = (3UL << 18) | 3UL;
        if (stage() == 0) return 4;
        setup(); sector[5] = (3UL << 18) | 010000UL;
        if (stage() == 0) return 5;
        setup(); sector[5] = (3UL << 18) | 0200000UL;
        if (stage() == 0) return 6;
        setup(); sector[2] = BLOCKSET_BLOCK_WORDS;
        if (stage() == 0) return 7;
        setup(); blockset_boot_badmap_blocks = 2UL;
        if (stage() == 0 || reads != 0U) return 8;
        setup(); sector[0] = 0UL;
        if (stage() == 0) return 9;
        setup(); fail_read = 3U;
        if (stage() == 0) return 10;
        puts("BADMAP KINIT shared staging: valid alias and eight refusal cases PASS");
        return 0;
}
