#define DAS_OVL_STREAM_V2
#define DAS_OVL_CHAIN_V32
/* Exercise the real load path with bounded mock monitor I/O. Target
 * invocation and actual return addresses are tested separately in SIMH. */
#include "das_overlay_v1.c"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define CAP 8U
#define TOTAL 26U
#define FIRST 14U
#define CHECK(e) do { if (!(e)) { printf("FAIL line %d\n", __LINE__); return 1; } } while (0)

static kword_t arena[32768U + CAP];
static kword_t manifest[8], tail[8];
static kword_t disk[TOTAL];
static kword_t path[1];
static unsigned int file_size, position, reads, closes, opens, seeks;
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
    ++seeks;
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

static void fixture(kword_t *win, kword_t *second)
{
    unsigned int i;
    manifest[0] = tail[0] = DAS_OVL_MAGIC_V1;
    manifest[1] = 0123456UL; tail[1] = 0765432UL;
    manifest[2] = (((kword_t)win & DAS_OVL_HALF_V1) << 18U) | CAP;
    tail[2] = (((kword_t)second & DAS_OVL_HALF_V1) << 18U) | CAP;
    manifest[3] = (1UL << 18U) | FIRST;
    tail[3] = (1UL << 18U) | (TOTAL-FIRST);
    manifest[4] = tail[4] = 8UL;
    manifest[5] = 6UL; tail[5] = 4UL;
    manifest[6] = tail[6] = 0UL;
    for (i=8U;i<FIRST;++i) disk[i]=i+0100U;
    for (i=FIRST+8U;i<TOTAL;++i) disk[i]=i+0200U;
    manifest[7]=overlay_checksum_v1(disk+8U,6U);
    tail[7]=overlay_checksum_v1(disk+FIRST+8U,4U);
    memcpy(disk,manifest,sizeof(manifest));
    memcpy(disk+FIRST,tail,sizeof(tail));
    file_size=TOTAL; fail_at=zero_at=over_at=100U;
}

int main(void)
{
    struct das_overlay_v1 s = DAS_OVERLAY_INIT_V1;
    kword_t *win=arena+((020UL-(kword_t)arena)&DAS_OVL_HALF_V1)/sizeof(kword_t);
    kword_t *second=win+CAP;
    unsigned int n;
    CHECK(((kword_t)win & DAS_OVL_HALF_V1)==020UL);
    fixture(win,second);
    CHECK(das_overlay_open_chain_v32(&s,path,manifest,win,CAP,TOTAL-FIRST)==0);
    CHECK(das_overlay_next_v32(&s,tail,second,CAP)!=0);
    CHECK(overlay_load_v1(&s,0U)==0 && position==FIRST && seeks==2U);
    CHECK(das_overlay_close_v1(&s)==0 && position==FIRST && opens==1U && closes==1U);
    CHECK(das_overlay_open_chain_v32(&s,path,manifest,win,CAP,TOTAL-FIRST)==0);
    CHECK(overlay_load_v1(&s,0U)==0); n=seeks;
    s.busy=1U; CHECK(das_overlay_next_v32(&s,tail,second,CAP)!=0); s.busy=0U;
    CHECK(das_overlay_next_v32(&s,tail,second,CAP-1U)!=0);
    CHECK(das_overlay_next_v32(&s,tail,second,CAP)==0);
    CHECK(overlay_load_v1(&s,0U)==0 && position==TOTAL && seeks==n);
    CHECK(memcmp(win,disk+8U,6U*sizeof(kword_t))==0);
    CHECK(memcmp(second,disk+FIRST+8U,4U*sizeof(kword_t))==0);
    CHECK(das_overlay_next_v32(&s,tail,second,CAP)!=0);
    /* A seek within the second segment uses an absolute file offset. */
    s.active=0U; CHECK(overlay_load_v1(&s,0U)==0 && seeks==n+1U);
    CHECK(das_overlay_close_v1(&s)==0);
    file_size=TOTAL-1U;
    CHECK(das_overlay_open_chain_v32(&s,path,manifest,win,CAP,TOTAL-FIRST)!=0);
    file_size=TOTAL;
    CHECK(das_overlay_open_chain_v32(&s,path,manifest,win,CAP,TOTAL-FIRST)==0);
    CHECK(overlay_load_v1(&s,0U)==0); disk[FIRST]^=1UL;
    CHECK(das_overlay_next_v32(&s,tail,second,CAP)!=0 && s.active==1U);
    CHECK(das_overlay_close_v1(&s)==0); disk[FIRST]^=1UL;
    CHECK(das_overlay_open_chain_v32(&s,path,manifest,win,CAP,TOTAL-FIRST)==0);
    CHECK(overlay_load_v1(&s,0U)==0 && das_overlay_next_v32(&s,tail,second,CAP)==0);
    disk[TOTAL-1U]^=1UL;
    CHECK(overlay_load_v1(&s,0U)!=0 && s.active==0U);
    CHECK(memcmp(win,disk+8U,6U*sizeof(kword_t))==0);
    CHECK(das_overlay_close_v1(&s)==0);
    puts("PASS chained DOVL02: script skip, sequential transition, seeks, negative controls");
    return 0;
}
