/* Offline extraction by absolute path from a stopped, checked D6FS image.
 * Reuse the production host checker's disk decoding. Never select files
 * by basename: recovery disks may contain an independent reference copy.
 */
#define main d6fsck_main
#include "d6fsck.c"
#undef main

static unsigned int lookup_component(const struct super_info *s,
    const uint64_t *fcbs, unsigned int dir, const char *name, size_t len)
{
    struct fcb_info fi;
    uint64_t off, entry[DIRENT_WORDS];
    unsigned int j, child, found = ~0U;
    char decoded[25];

    if (!len || len > 24U || fcb_decode(fcbs + dir * FCB_WORDS,
            s->total, s->fcb_count, &fi) || fi.type != D6FS_TYPE_DIR ||
            fi.size % DIRENT_WORDS)
        die("invalid path component or directory");
    for (off = 0; off < fi.size; off += DIRENT_WORDS) {
        for (j = 0; j < DIRENT_WORDS; ++j)
            if (read_file_word(s, fcbs, dir, off + j, &entry[j]))
                die("cannot read directory");
        if (!entry[5])
            continue;
        for (j = 0; j < 24U; ++j)
            decoded[j] = (char)(040 + ((entry[j / 6U] >>
                (30U - 6U * (j % 6U))) & 077U));
        while (j && decoded[j - 1U] == ' ')
            --j;
        if (j != len || memcmp(name, decoded, len))
            continue;
        child = (unsigned int)(entry[5] >> 18);
        if (found != ~0U || child >= s->fcb_count ||
                (entry[5] & HALF_MASK))
            die("ambiguous or invalid directory entry");
        found = child;
    }
    if (found == ~0U)
        die("path not found");
    return found;
}

int main(int argc, char **argv)
{
    unsigned int sa, sb, b, j, child;
    uint64_t ba[BLOCK_WORDS], bb[BLOCK_WORDS], block[BLOCK_WORDS], *fcbs;
    uint64_t off, value;
    struct super_info ai, bi, *s;
    struct fcb_info fi;
    const char *p, *end;
    FILE *out;
    size_t total;
    unsigned char raw[8];

    if (argc != 4 || argv[2][0] != '/')
        die("usage: d6fs-extract-path-v1 diskdir /PATH output");
    open_members(argv[1], 4, &sa, &sb);
    if (read_logical(sa, ba) || read_logical(sb, bb) ||
        super_decode(ba, total_blocks(), &ai) ||
        super_decode(bb, total_blocks(), &bi))
        die("cannot decode superblocks");
    s = sequence_newer(bi.sequence, ai.sequence) ? &bi : &ai;
    total = (size_t)s->fcb_count * FCB_WORDS;
    fcbs = calloc(total, sizeof(*fcbs));
    if (!fcbs)
        die("cannot allocate FCB table");
    for (b = 0; (size_t)b * BLOCK_WORDS < total; ++b) {
        if (read_logical(s->fcb_start + b, block))
            die("cannot read FCB table");
        for (j = 0; j < BLOCK_WORDS && (size_t)b * BLOCK_WORDS + j < total; ++j)
            fcbs[(size_t)b * BLOCK_WORDS + j] = block[j];
    }
    child = s->root;
    for (p = argv[2] + 1; *p; p = end + 1) {
        end = strchr(p, '/');
        if (!end)
            end = p + strlen(p);
        child = lookup_component(s, fcbs, child, p, (size_t)(end - p));
        if (!*end)
            break;
    }
    if (fcb_decode(fcbs + child * FCB_WORDS, s->total, s->fcb_count, &fi) ||
        fi.type != D6FS_TYPE_REG)
        die("not a regular file");
    out = fopen(argv[3], "wb");
    if (!out)
        die("cannot open extraction output");
    for (off = 0; off < fi.size; ++off) {
        if (read_file_word(s, fcbs, child, off, &value))
            die("cannot read file");
        put64le(raw, value);
        if (fwrite(raw, 8, 1, out) != 1)
            die("cannot write extraction output");
    }
    if (fclose(out))
        die("cannot close extraction output");
    fprintf(stderr, "%s: FCB %u, %llu words\n", argv[2], child,
        (unsigned long long)fi.size);
    free(fcbs);
    return 0;
}
