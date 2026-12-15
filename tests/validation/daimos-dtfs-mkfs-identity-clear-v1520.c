/* Execute production MKFS.DTFS C through its actual command entry.
 * The test supplies only syscall and counted-name dependencies. */
#include "cmd.h"
#include "dtfs_media.h"
#include "dtfs_intent.h"
#include "volume_id.h"
#include <stdio.h>
#include <string.h>

static kword_t opt_o[2];
static kword_t opt_native[2];
static kword_t device[2];
static unsigned int writes;
static unsigned int bad_write;
static int fail_identity_write;
static kword_t utc;
static kword_t expected_id;

kword_t dsys_gettime(void) { return utc; }

int
u_s6_eq(const kword_t *record, const char *name)
{
        if (record == opt_o && strcmp(name, "-S") == 0)
                return 1;
        if (record == device && strcmp(name, "/DEV/DTC3") == 0)
                return 1;
        return 0;
}

int
u_puts(int fd, const char *string)
{
        (void)fd;
        (void)string;
        return 0;
}

int
u_put_s6(int fd, const kword_t *name)
{
        (void)fd;
        (void)name;
        return 0;
}

int
u_crlf(int fd)
{
        (void)fd;
        return 0;
}

int
dsys_dtc_write_block(unsigned int unit, unsigned int block, kword_t *data)
{
        unsigned int i;

        if (unit != 3U)
                ++bad_write;
        if (writes == 0U) {
                if (block != DTFS_ID_BLOCK)
                        ++bad_write;
                for (i = 0U; i < DTFS_BLOCK_WORDS; ++i)
                        if (data[i] != 0UL)
                                ++bad_write;
        } else if (writes == 1U) {
                if (block != DTFS_DIR_BLOCK ||
                    data[DTFS_MAGIC_WORD] != DTFS_NATIVE_MAGIC ||
                    data[0] != ((kword_t)DTFS_OWNER_RESERVED << 31U))
                        ++bad_write;
        } else if (writes == 2U) {
                if (block != DTFS_ID_BLOCK || data[0] != 0446466575400UL ||
                    data[1] != expected_id ||
                    data[2] != (0777777777777UL ^ data[0] ^ data[1]) ||
                    data[3] != 0UL || data[4] != (data[2] ^ 0246134572610UL))
                        ++bad_write;
                for (i = 5U; i < DTFS_BLOCK_WORDS; ++i)
                        if (data[i] != 0UL) ++bad_write;
        } else {
                ++bad_write;
        }
        ++writes;
        if (writes == (unsigned int)fail_identity_write)
                return -1;
        return 0;
}

static void
pack_sixbit(kword_t *record, const char *value)
{
        unsigned int i;
        unsigned int len;

        len = (unsigned int)strlen(value);
        record[0] = (kword_t)len;
        record[1] = 0UL;
        for (i = 0U; i < len; ++i)
                record[1] |= (kword_t)((unsigned int)value[i] - 040U) <<
                    (30U - i * 6U);
}

int
main(void)
{
        struct u_io io;
        kword_t *args[4];
        int result, fault;
        unsigned long slot;

        memset(&io, 0, sizeof(io));
        pack_sixbit(opt_native, "17");
        args[0] = opt_o;
        args[1] = opt_o;
        args[2] = opt_native;
        args[3] = device;
        utc = (0x30UL << 26U) | (1UL << 22U) | (1UL << 17U) | 7UL;
        if (volume_id_time(2030, 1, 1, 0, 0, 7, &slot) != 0 ||
            volume_id_generate(slot, 17U, &expected_id) != 0) return 1;
        for (fault = 1; fault <= 3; ++fault) {
                writes = bad_write = 0U;
                fail_identity_write = fault;
                result = cmd_program_MKFS_DTFS(4, args, &io);
                if (result != 1 || writes != (unsigned int)fault || bad_write)
                        return 2;
        }
        writes = bad_write = 0U;
        fail_identity_write = 0;
        if (cmd_program_MKFS_DTFS(4, args, &io) != 0 || writes != 3U || bad_write)
                return 3;
        writes = 0U;
        pack_sixbit(opt_native, "64");
        if (cmd_program_MKFS_DTFS(4, args, &io) != 1 || writes) return 4;
        pack_sixbit(opt_native, "X");
        if (cmd_program_MKFS_DTFS(4, args, &io) != 1 || writes) return 5;
        pack_sixbit(opt_native, "17");
        utc = 0;
        if (cmd_program_MKFS_DTFS(4, args, &io) != 1 || writes) return 6;
        puts("PASS: MKFS three-write order, each failure, invalid site/time");
        return 0;
}
