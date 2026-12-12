#include "dsys.h"
#include "../test_sixbit.h"

#define S6REC_TYPE_SHIFT 30U
#define S6REC_LEN_MASK   077777777UL
#define S6REC_TEXT       1U

static kword_t buf[22];

static int
mark(int ch)
{
        return dsys_writechar(1, ch);
}

static void
phase(int ch)
{
        (void)mark('<');
        (void)mark(ch);
}

static void
fail(int ch, int rc)
{
        (void)mark('!');
        (void)mark(ch);
        (void)dsys_exit(rc);
}

static int
record_is(unsigned int len, kword_t first)
{
        return (unsigned int)((buf[0] >> S6REC_TYPE_SHIFT) & 077UL) ==
            S6REC_TEXT && (buf[0] & S6REC_LEN_MASK) == (kword_t)len &&
            (len == 0U || buf[1] == first);
}

#ifdef DAIMOS_TTY_DRAIN_V20261210_6
/* Exercise the relocated MonitorFS overlay and parent gateways in the
 * same real minimal D6FS guest, without a separate userland build. */
static kword_t root_v20261210_16[] = {
        1UL, TEST_SIX6('/',' ',' ',' ',' ',' ')
};
static kword_t system_v20261210_16[] = {
        7UL, TEST_SIX6('/','S','Y','S','T','E'),
        TEST_SIX6('M',' ',' ',' ',' ',' ')
};
static kword_t monitor_v20261210_16[] = {
        8UL, TEST_SIX6('/','M','O','N','I','T'),
        TEST_SIX6('O','R',' ',' ',' ',' ')
};
static kword_t devices_v20261210_16[] = {
        16UL, TEST_SIX6('/','M','O','N','I','T'),
        TEST_SIX6('O','R','/','D','E','V'),
        TEST_SIX6('I','C','E','S',' ',' ')
};
static kword_t cty_v20261210_16[] = {
        21UL, TEST_SIX6('/','M','O','N','I','T'),
        TEST_SIX6('O','R','/','D','E','V'),
        TEST_SIX6('I','C','E','S','/','C'),
        TEST_SIX6('T','Y','0',' ',' ',' ')
};
static kword_t processes_v20261210_16[] = {
        18UL, TEST_SIX6('/','M','O','N','I','T'),
        TEST_SIX6('O','R','/','P','R','O'),
        TEST_SIX6('C','E','S','S','E','S')
};
static kword_t proc_v20261210_16[] = {
        20UL, TEST_SIX6('/','M','O','N','I','T'),
        TEST_SIX6('O','R','/','P','R','O'),
        TEST_SIX6('C','E','S','S','E','S'),
        TEST_SIX6('/','1',' ',' ',' ',' ')
};
static kword_t up_v20261210_16[] = {
        2UL, TEST_SIX6('.','.',' ',' ',' ',' ')
};
static int
cwd_is_v20261210_16(kword_t *path)
{
        unsigned int i, words;
        if (dsys_getcwd(buf, 22U) != 0 || buf[0] != path[0])
                return 0;
        words = ((unsigned int)path[0] + 5U) / 6U;
        for (i = 1U; i <= words; ++i)
                if (buf[i] != path[i])
                        return 0;
        return 1;
}
static void
monitor_paths_v20261210_16(void)
{
        struct vfs_dirent ent;
        unsigned int count, seen;
        int fd, rc;
        if (dsys_chdir(system_v20261210_16) != 0 ||
            !cwd_is_v20261210_16(system_v20261210_16))
                fail('J', 030);
        if (dsys_chdir(cty_v20261210_16) != 0 ||
            !cwd_is_v20261210_16(cty_v20261210_16) ||
            dsys_chdir(up_v20261210_16) != 0 ||
            !cwd_is_v20261210_16(devices_v20261210_16))
                fail('K', 031);
        if (dsys_chdir(proc_v20261210_16) != 0 ||
            !cwd_is_v20261210_16(proc_v20261210_16) ||
            dsys_chdir(up_v20261210_16) != 0 ||
            !cwd_is_v20261210_16(processes_v20261210_16))
                fail('L', 032);
        fd = dsys_open(monitor_v20261210_16, SYS_O_RDONLY);
        if (fd < 3)
                fail('M', 033);
        seen = 0U;
        for (count = 0U; count < 4U; ++count) {
                rc = dsys_dirread(fd, &ent);
                if (rc <= 0)
                        break;
                if (ent.name.chars == 9U && ent.name.words[0] ==
                    TEST_SIX6('P','R','O','C','E','S')) seen |= 1U;
                if (ent.name.chars == 7U && ent.name.words[0] ==
                    TEST_SIX6('D','O','M','A','I','N')) seen |= 2U;
                if (ent.name.chars == 7U && ent.name.words[0] ==
                    TEST_SIX6('D','E','V','I','C','E')) seen |= 4U;
        }
        if (count != 3U || rc != 0 || seen != 7U || dsys_close(fd) != 0)
                fail('N', 034);
        fd = dsys_open(root_v20261210_16, SYS_O_RDONLY);
        if (fd < 3)
                fail('O', 035);
        seen = 0U;
        for (count = 0U; count < 8U; ++count) {
                rc = dsys_dirread(fd, &ent);
                if (rc <= 0)
                        break;
                if (ent.name.chars == 3U && ent.name.words[0] ==
                    TEST_SIX6('D','E','V',' ',' ',' ')) seen |= 1U;
                if (ent.name.chars == 7U && ent.name.words[0] ==
                    TEST_SIX6('M','O','N','I','T','O')) seen |= 2U;
                if (ent.name.chars == 4U && ent.name.words[0] ==
                    TEST_SIX6('P','R','O','C',' ',' ')) seen |= 4U;
                if (ent.name.chars == 6U && ent.name.words[0] ==
                    TEST_SIX6('S','Y','S','T','E','M')) seen |= 8U;
        }
        if (rc != 0 || seen != 15U || dsys_close(fd) != 0 ||
            dsys_chdir(root_v20261210_16) != 0 ||
            !cwd_is_v20261210_16(root_v20261210_16))
                fail('Q', 036);
        /* Disk-only profile has no DTFS syscall service. Root D6FS is
         * writable, so raw read must fail without using this small buf. */
        if (dsys_dtfs_mount(0, root_v20261210_16, 0) != -1 ||
            dsys_d6fs_read_block(0, buf) != -1 ||
            dsys_d6fs_mount(0, system_v20261210_16, 0) != -1)
                fail('R', 037);
}
#endif

int
main(void)
{
        int rc;

        if (dsys_procctl(SYS_PROCCTL_TTY_ATTACH, 0U) != 0 ||
            dsys_procctl(SYS_PROCCTL_TTY_SETMODE,
            SYS_TTY_MODE_COOKED) != (int)SYS_TTY_MODE_COOKED)
                fail('0', 010);

#ifdef DAIMOS_TTY_DRAIN_V20261210_6
        monitor_paths_v20261210_16();
        if (dsys_procctl(041U, (unsigned int)dsys_getpid()) != 0 ||
            dsys_procctl(041U, 0U) != -1)
                fail('T', 040);
        {
                struct sys_procinfo pi;
                struct sys_meminfo mi;
                unsigned int pid = (unsigned int)dsys_getpid();
                if (dsys_procinfo(pid, &pi) != 0 || pi.pid != pid ||
                    pi.words == 0 || pi.comm == 0 ||
                    dsys_procinfo(0777777U, &pi) != -1)
                        fail('P', 041);
                if (dsys_meminfo(&mi) != 0 || mi.total_words < 0100000UL ||
                    mi.resident_words == 0 || mi.file_slots_total != 020U)
                        fail('M', 042);
        }
#endif
        phase('A');
        rc = dsys_read_words(0, buf, 22U);
        if (rc != 2 || !record_is(3U,
            TEST_SIX6('A', 'B', 'C', ' ', ' ', ' ')))
                fail('1', 011);

        /* The small-buffer failure must leave the READY canonical line intact. */
        phase('B');
        rc = dsys_read_words(0, buf, 1U);
        if (rc != -1)
                fail('2', 012);
        rc = dsys_read_words(0, buf, 22U);
        if (rc != 2 || !record_is(5U,
            TEST_SIX6('H', 'E', 'L', 'L', 'O', ' ')))
                fail('3', 013);

        phase('C');
        rc = dsys_read_words(0, buf, 22U);
        if (rc != 1 || !record_is(0U, 0UL))
                fail('4', 014);

        phase('D');
        rc = dsys_read_words(0, buf, 22U);
        if (rc != 0)
                fail('5', 015);

        phase('E');
        rc = dsys_read_words(0, buf, 22U);
        if (rc != 2 || !record_is(1U,
            TEST_SIX6('Z', ' ', ' ', ' ', ' ', ' ')))
                fail('6', 016);

#ifdef DAIMOS_TTY_DRAIN_V20261210_6
        /* The installed MRES gateway must return cooked bytes in order,
         * then a newline or the single EOF after a partial line. */
        phase('F');
        if (dsys_readchar(0) != 'A' || dsys_readchar(0) != 'B' ||
            dsys_readchar(0) != 'C' || dsys_readchar(0) != 012)
                fail('8', 020);
        phase('G');
        if (dsys_readchar(0) != 'Z' || dsys_readchar(0) != -2)
                fail('9', 021);
        phase('H');
        if (dsys_readchar(0) != -2)
                fail('A', 022);
#endif
        if (dsys_procctl(SYS_PROCCTL_TTY_SETMODE, SYS_TTY_MODE_RAW) !=
            (int)SYS_TTY_MODE_RAW || dsys_read_words(0, buf, 22U) != -1)
                fail('7', 017);
        phase('P');
        (void)dsys_exit(0);
        return 0;
}
