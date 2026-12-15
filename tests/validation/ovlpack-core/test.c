/* Exercise the production shared packer and real DAIMOS word I/O.
 * MAPSEED is a test-only byte stream in native words. It supplies
 * exactly the host map bytes, isolating the common core from the
 * future native DOBJ symbol-object frontend. */
#include "u.h"
#include "ovlpack-core.h"
#include "layout.h"

static word manifest[MANIFEST];
static const unsigned int order[2] = {1U, 0U};
static const word limits[2] = {224UL, 256UL};

static int open_path(const char *name, unsigned int flags)
{
    kword_t path[U_PATH_WORDS];
    if (u_s6_pack(path, U_PATH_WORDS, name) != 0)
        return -1;
    return dsys_open(path, flags);
}

static int check(const char *err)
{
    if (err == 0)
        return 0;
    (void)u_puts(2, err);
    (void)u_crlf(2);
    return 1;
}

static int resident(const char *path, struct layout *l)
{
    int fd = open_path(path, SYS_O_RDONLY);
    if (fd < 0)
        return 1;
    if (check(ovl_dxr_layout(fd, 1, l, 0)) ||
        check(ovl_resident_layout(l, ORIGIN, TEST_MARK,
            TEST_BASE, 256UL, 2U, 0)))
        return 1;
    return dsys_close(fd) != 0;
}

static int measure(const char *path, unsigned int id)
{
    struct layout l;
    word *r = manifest + HEADER + id * RECORD;
    int fd = open_path(path, SYS_O_RDONLY);
    if (fd < 0)
        return 1;
    if (check(ovl_dxr_layout(fd, 0, &l, &r[3])) || l.image > limits[id])
        return 1;
    r[1] = l.image;
    r[2] = l.entry;
    return dsys_close(fd) != 0;
}

static int emit(const char *path, unsigned int id, int out,
    struct ovlhash *sha)
{
    int fd = open_path(path, SYS_O_RDONLY);
    if (fd < 0)
        return 1;
    if (check(ovl_emit_payload(fd, out, manifest + HEADER + id * RECORD, sha)))
        return 1;
    return dsys_close(fd) != 0;
}

static int seed_hash(struct ovlhash *sha)
{
    word buf[OVL_IO_WORDS];
    unsigned int i;
    int n, fd;
    fd = open_path("/CONFIG/MAPSEED", SYS_O_RDONLY);
    if (fd < 0)
        return 1;
    ovlhash_init(sha);
    while ((n = dsys_read_words(fd, buf, OVL_IO_WORDS)) > 0) {
        for (i = 0U; i < (unsigned int)n; ++i) {
            if (buf[i] > 255UL)
                return 1;
            ovlhash_byte(sha, (unsigned int)buf[i]);
        }
    }
    return n != 0 || dsys_close(fd) != 0;
}

int main(int argc, kword_t **argv)
{
    struct layout l, m;
    struct ovlhash sha;
    word zeros[HEADER] = {0UL, 0UL, 0UL, 0UL};
    unsigned int i;
    int fd, a, b;
    (void)argc;
    (void)argv;

    if (resident("/CONFIG/PRE.DXR", &l) ||
        measure("/CONFIG/FIRST.DXR", 0U) ||
        measure("/CONFIG/SECOND.DXR", 1U))
        return 1;
    if (check(ovl_directory(manifest, order, 2U, l.base, 256UL)) ||
        seed_hash(&sha))
        return 2;
    for (i = HEADER; i < HEADER + 2U * RECORD; ++i)
        ovl_hash_word(&sha, manifest[i]);
    fd = open_path("/CONFIG/CORE.DOVL", SYS_O_WRONLY | SYS_O_CREAT | SYS_O_TRUNC);
    if (fd < 0 || ovl_write(fd, zeros, HEADER) != 0 ||
        emit("/CONFIG/SECOND.DXR", 1U, fd, &sha) ||
        emit("/CONFIG/FIRST.DXR", 0U, fd, &sha))
        return 3;
    manifest[1] = ovlhash_identity(&sha);
    if (ovl_seek(fd, 0UL) || ovl_write(fd, manifest, HEADER) || dsys_close(fd))
        return 4;
    fd = open_path("/CONFIG/CORE.DOVL", SYS_O_RDONLY);
    if (fd < 0 || check(ovl_bundle_header(fd, manifest)) ||
        check(ovl_verify_payloads(fd, manifest, order, limits)) || dsys_close(fd))
        return 5;
    if (resident("/CONFIG/FINAL.DXR", &m) || l.base != m.base ||
        l.manifest != m.manifest || l.extent != m.extent || l.words != m.words)
        return 6;
    a = open_path("/CONFIG/PRE.DXR", SYS_O_RDONLY);
    b = open_path("/CONFIG/FINAL.DXR", SYS_O_RDONLY);
    if (a < 0 || b < 0 || check(ovl_verify_relink(a, b, &l, manifest)) ||
        dsys_close(a) || dsys_close(b))
        return 7;
    /* Existing checksum failure path using an independently changed payload. */
    fd = open_path("/CONFIG/BAD.DOVL", SYS_O_RDONLY);
    if (fd < 0 || check(ovl_bundle_header(fd, manifest)) ||
        ovl_verify_payloads(fd, manifest, order, limits) == 0 || dsys_close(fd))
        return 8;
    (void)u_puts(1, "OVLPACK CORE PASS");
    (void)u_crlf(1);
    return 0;
}
