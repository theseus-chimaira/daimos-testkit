/* Exercise the real load path with bounded mock monitor I/O. Target
 * invocation and actual return addresses are tested separately in SIMH. */
#include "das_overlay.c"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define CAP 8U
#define TOTAL 25U
#define CHECK(e) do { if (!(e)) { printf("FAIL line %d\n", __LINE__); return 1; } } while (0)

static kword_t arena[32768U + CAP];
static kword_t manifest[12];
static kword_t disk[TOTAL];
static kword_t path[1];
static unsigned int file_size, position, reads, closes, opens;
static unsigned int fail_at, zero_at, over_at;

int dsys_open(kword_t *p, unsigned int f)
{
    if (p != path || f != SYS_O_RDONLY)
        return -1;
    ++opens;
    position = 0U;
    return 3;
}

int dsys_close(int fd)
{
    if (fd != 3)
        return -1;
    ++closes;
    return 0;
}

kword_t dsys_seek(int fd, kword_t off, unsigned int whence)
{
    if (fd != 3 || (whence != SYS_SEEK_SET && whence != SYS_SEEK_END))
        return (kword_t)-1;
    if (whence == SYS_SEEK_END)
        off += file_size;
    if (off > file_size)
        return (kword_t)-1;
    position = (unsigned int)off;
    return off;
}

int dsys_read_words(int fd, kword_t *dst, unsigned int n)
{
    unsigned int i;
    ++reads;
    if (fd != 3 || position == fail_at)
        return -1;
    if (position == zero_at)
        return 0;
    if (position == over_at)
        return (int)n + 1;
    if (n > file_size - position)
        n = file_size - position;
    if (n > 3U)
        n = 3U;
    for (i = 0U; i < n; ++i)
        dst[i] = disk[position++];
    return (int)n;
}

int dsys_writechar(int fd, int ch)
{
    (void)fd;
    return ch;
}

int dsys_exit(int rc)
{
    /* An unexpected fatal restore must fail the legacy host test. */
    exit(rc ? rc : 1);
    return -1;
}

int main(void)
{
    struct das_overlay s = DAS_OVERLAY_INIT;
    kword_t *win;
    unsigned int i, before;
    /* Host pointer is not a target word address. Choose a fixture
     * pointer whose low 18 bits model a legal logical base. */
    win = arena + ((020UL - (kword_t)arena) & DAS_OVL_HALF)
        / sizeof(kword_t);
    CHECK(((kword_t)win & DAS_OVL_HALF) == 020UL);
    manifest[0] = DAS_OVL_MAGIC;
    manifest[1] = 0123456UL;
    manifest[2] = (020UL << 18U) | CAP;
    manifest[3] = (2UL << 18U) | TOTAL;
    manifest[4] = 8UL; manifest[5] = 8UL; manifest[6] = 1UL;
    manifest[8] = 20UL; manifest[9] = 5UL; manifest[10] = 0UL;
    for (i = 8U; i < TOTAL; ++i)
        disk[i] = 0123456700000UL + i;
    manifest[7] = overlay_checksum(disk + 8U, 8U);
    manifest[11] = overlay_checksum(disk + 20U, 5U);
    memcpy(disk, manifest, 4U * sizeof(kword_t));
    memcpy(disk + 4U, manifest + 4U, 4U * sizeof(kword_t));
    memcpy(disk + 16U, manifest + 8U, 4U * sizeof(kword_t));
    file_size = TOTAL;
    fail_at = zero_at = over_at = 100U;
    CHECK(overlay_load(&s, 0U) != 0);
    CHECK(das_overlay_open(&s, path, manifest, win, CAP - 1U) != 0);
    CHECK(opens == 0U);
    disk[0] ^= 1UL;
    CHECK(das_overlay_open(&s, path, manifest, win, CAP) != 0);
    CHECK(closes == 1U);
    disk[0] ^= 1UL;
    disk[1] ^= 1UL;
    CHECK(das_overlay_open(&s, path, manifest, win, CAP) != 0);
    disk[1] ^= 1UL;
    file_size = TOTAL - 1U;
    CHECK(das_overlay_open(&s, path, manifest, win, CAP) != 0);
    file_size = TOTAL;
    CHECK(das_overlay_open(&s, path, manifest, win, CAP) == 0);
    CHECK(das_overlay_open(&s, path, manifest, win, CAP) != 0);
    CHECK(overlay_load(&s, 2U) != 0 && s.active == 0U);
    CHECK(overlay_load(&s, 0U) == 0 && s.active == 1U);
    CHECK(memcmp(win, disk + 8U, CAP * sizeof(kword_t)) == 0);
    before = reads;
    CHECK(overlay_load(&s, 0U) == 0 && reads == before);
    s.busy = 1U;
    CHECK(overlay_load(&s, 1U) != 0 && s.active == 1U);
    CHECK(das_overlay_close(&s) != 0);
    CHECK(das_overlay_open(&s, path, manifest, win, CAP) != 0);
    s.busy = 0U;
    disk[17] ^= 1UL;
    CHECK(overlay_load(&s, 1U) != 0 && s.active == 1U);
    disk[17] ^= 1UL;
    /* Fail after one partial payload transfer; the old image must
     * no longer be dispatchable. */
    fail_at = 23U;
    CHECK(overlay_load(&s, 1U) != 0 && s.active == 0U);
    fail_at = 100U;
    CHECK(overlay_load(&s, 0U) == 0 && s.active == 1U);
    zero_at = 23U;
    CHECK(overlay_load(&s, 1U) != 0 && s.active == 0U);
    zero_at = 100U;
    over_at = 20U;
    CHECK(overlay_load(&s, 1U) != 0 && s.active == 0U);
    over_at = 100U;
    disk[24] ^= 1UL;
    CHECK(overlay_load(&s, 1U) != 0 && s.active == 0U);
    disk[24] ^= 1UL;
    CHECK(overlay_load(&s, 1U) == 0 && s.active == 2U);
    CHECK(memcmp(win, disk + 20U, 5U * sizeof(kword_t)) == 0);
    CHECK(overlay_load(&s, 0U) == 0 && s.active == 1U);
    CHECK(das_overlay_close(&s) == 0);
    CHECK(overlay_load(&s, 0U) != 0 && s.active == 0U);
    CHECK(das_overlay_close(&s) != 0 && opens == closes);
    puts("PASS: overlay loader short reads, cache, busy state, integrity, bounds and failure publication");
    return 0;
}
