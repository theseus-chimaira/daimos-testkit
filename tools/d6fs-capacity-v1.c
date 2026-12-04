/* Read-only on-disk FCB and block inventory. Reuse checker decoding so
 * capacity tests observe the actual metadata rather than formatter logs.
 * For definitive counts use a stopped, structurally checked diskset. */
#define main d6fsck_main
#include "d6fsck.c"
#undef main

int main(int argc, char **argv)
{
    unsigned sa, sb, b, i, j, free_fcbs = 0, free_blocks = 0, members;
    uint64_t ba[BLOCK_WORDS], bb[BLOCK_WORDS], block[BLOCK_WORDS];
    struct super_info ai, bi, *s;
    char *end;
    unsigned long count;

    if (argc != 3)
        die("usage: d6fs-capacity-v1 diskdir members");
    count = strtoul(argv[2], &end, 10);
    if (*end || !count || count > MAX_MEMBERS)
        die("invalid member count");
    members = (unsigned)count;
    open_members(argv[1], members, &sa, &sb);
    if (read_logical(sa, ba) || read_logical(sb, bb) ||
            super_decode(ba, total_blocks(), &ai) ||
            super_decode(bb, total_blocks(), &bi))
        die("cannot decode superblocks");
    s = sequence_newer(bi.sequence, ai.sequence) ? &bi : &ai;
    for (b = 0; b < (s->fcb_count * FCB_WORDS + BLOCK_WORDS - 1) /
            BLOCK_WORDS; ++b) {
        if (read_logical(s->fcb_start + b, block))
            die("cannot read FCB table");
        for (j = 0; j < BLOCK_WORDS / FCB_WORDS; ++j) {
            i = b * (BLOCK_WORDS / FCB_WORDS) + j;
            if (i < s->fcb_count && block[j * FCB_WORDS] == 0)
                ++free_fcbs;
        }
    }
    for (b = 0; b < s->freemap_blocks; ++b) {
        if (read_logical(s->freemap_start + b, block))
            die("cannot read free map");
        for (j = 0; j < BITS_PER_MAP_BLOCK; ++j) {
            i = b * BITS_PER_MAP_BLOCK + j;
            if (i < s->total && !get_bit(block, j))
                ++free_blocks;
        }
    }
    printf("FCBs total=%u free=%u used=%u; blocks total=%u free=%u\n",
        s->fcb_count, free_fcbs, s->fcb_count - free_fcbs,
        s->total, free_blocks);
    return 0;
}
