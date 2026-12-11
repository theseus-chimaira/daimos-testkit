#include "u.h"
#include "proc.h"
#include "../test_sixbit.h"

#define READER_MODE          0121U
#define PRESSURE_MODE        0122U
#define RUN_PATH_WORDS       4U
#define RUN_ARG_WORDS        2U
#define RUN_PATH_OFF         SYS_RUN_V2_FIXED_WORDS
#define RUN_ARG0_OFF         (RUN_PATH_OFF + RUN_PATH_WORDS)
#define RUN_ARG1_OFF         (RUN_ARG0_OFF + RUN_PATH_WORDS)
#define RUN_ENV_OFF          (RUN_ARG1_OFF + RUN_ARG_WORDS)
#define RUN_ENV_WORDS        3U
#define RUN_MAP_OFF          (RUN_ENV_OFF + RUN_ENV_WORDS)
#define RUN_BLOCK_WORDS      (RUN_MAP_OFF + 3U)
#define WAIT_SPINS           020000U

/* V358 reuses V562 RUN/pipe pressure and MonitorFS record semantics.
 * Fixed bounded child images avoid the requester's fatal BRK OOM path. */
#define PRESSURE_WORDS_V358   030000U
#define MAX_CHILDREN_V358    5U
static kword_t init_path[] = {
        16UL,
        TEST_SIX6('/', 'C', 'O', 'N', 'F', 'I'),
        TEST_SIX6('G', '/', 'V', '3', '5', '8'),
        TEST_SIX6('S', 'W', 'A', 'P', ' ', ' ')
};
static volatile kword_t pressure_area[PRESSURE_WORDS_V358];
static volatile kword_t burn_word;

static int
mark(int ch)
{
        return dsys_writechar(1, ch);
}

static void
touch_image(unsigned int mode)
{
        pressure_area[0] = (kword_t)mode;
        pressure_area[PRESSURE_WORDS_V358 - 1U] = (kword_t)mode ^ 0123456701234UL;
}

static void
burn(void)
{
        unsigned int i;

        for (i = 0U; i < 0400U; ++i)
                burn_word = (burn_word + (kword_t)i + 1UL) & 0777777777777UL;
}

static int
new_pipe(int *read_fd, int *write_fd)
{
        kword_t pair;

        pair = dsys_pipe();
        if (pair == ~0UL)
                return -1;
        *read_fd = (int)((pair >> 18U) & 0777777UL);
        *write_fd = (int)(pair & 0777777UL);
        return *read_fd >= 0 && *read_fd < 16 && *write_fd >= 0 &&
            *write_fd < 16 && *read_fd != *write_fd ? 0 : -1;
}

static int
spawn_child(unsigned int mode, int read_fd)
{
        kword_t block[RUN_BLOCK_WORDS];
        struct sys_run_v2 *run;
        unsigned int i;
        int mode_ch;

        for (i = 0U; i < RUN_BLOCK_WORDS; ++i)
                block[i] = 0UL;
        run = (struct sys_run_v2 *)block;
        run->flags = SYS_RUN_PGRP_INHERIT;
        run->pgrp = 0UL;
        run->fdmap_count = 3UL;
        run->argc = 2UL;
        run->envc = 1UL;
        for (i = 0U; i < RUN_PATH_WORDS; ++i) {
                block[RUN_PATH_OFF + i] = init_path[i];
                block[RUN_ARG0_OFF + i] = init_path[i];
        }
        mode_ch = mode == READER_MODE ? 'R' : 'P';
        block[RUN_ARG1_OFF] = 1UL;
        block[RUN_ARG1_OFF + 1U] =
            TEST_SIX6(mode_ch, ' ', ' ', ' ', ' ', ' ');
        block[RUN_ENV_OFF] = 7UL;
        block[RUN_ENV_OFF + 1U] = TEST_SIX6('S','N','A','P','=','O');
        block[RUN_ENV_OFF + 2U] = TEST_SIX6('K',' ',' ',' ',' ',' ');
        block[RUN_MAP_OFF] = SYS_RUN_FD_MAP(0U, (unsigned int)read_fd);
        block[RUN_MAP_OFF + 1U] = SYS_RUN_FD_MAP(1U, 1U);
        block[RUN_MAP_OFF + 2U] = SYS_RUN_FD_MAP(2U, 2U);
        run->version_words = SYS_RUN_HEADER(SYS_RUN_VERSION_2,
            RUN_BLOCK_WORDS);
        return dsys_run(run);
}

static unsigned int
startup_mode(int argc, kword_t **argv)
{
        unsigned int ch;

        if (argc == 1)
                return 1U;
        if (argc != 2 || argv == 0 || argv[1] == 0 ||
            (argv[1][0] & 0777777UL) != 1UL)
                return 0U;
        ch = (unsigned int)(((argv[1][1] >> 30U) & 077UL) + 040U);
        if (ch == 'R') return READER_MODE;
        if (ch == 'P') return PRESSURE_MODE;
        return 0U;
}

static int
wait_state(unsigned int pid, unsigned int state)
{
        struct sys_procinfo info;
        unsigned int i;

        for (i = 0U; i < WAIT_SPINS; ++i) {
                if (dsys_procinfo(pid, &info) == 0 && info.state == state)
                        return 0;
                burn();
        }
        return -1;
}

/** Create a counted SIXBIT absolute path without depending on any libc heap. */
static int
process_leaf_path_v74(unsigned int pid, const char *leaf, kword_t path[8])
{
        static const char prefix[] = "/MONITOR/PROCESSES/";
        char ascii[42];
        unsigned int i;
        unsigned int j;
        unsigned int n;
        unsigned int digits[3];

        for (i = 0U; i < 8U; ++i)
                path[i] = 0UL;
        n = 0U;
        for (i = 0U; prefix[i] != 0; ++i)
                ascii[n++] = prefix[i];
        if (pid >= 1000U)
                return -1;
        digits[0] = pid / 100U;
        digits[1] = (pid / 10U) % 10U;
        digits[2] = pid % 10U;
        if (digits[0] != 0U)
                ascii[n++] = (char)('0' + digits[0]);
        if (digits[0] != 0U || digits[1] != 0U)
                ascii[n++] = (char)('0' + digits[1]);
        ascii[n++] = (char)('0' + digits[2]);
        ascii[n++] = '/';
        for (i = 0U; leaf[i] != 0; ++i) {
                if (n >= 42U)
                        return -1;
                ascii[n++] = leaf[i];
        }
        path[0] = (kword_t)n;
        for (j = 0U; j < n; ++j)
                path[1U + j / 6U] |=
                    ((kword_t)(((unsigned int)ascii[j] - 040U) & 077U)) <<
                    (30U - (j % 6U) * 6U);
        return 0;
}

/* Inspect the same typed STATE record used by V562. */
static int observe_parent_v358(unsigned int pid)
{
        kword_t path[8], got[2];
        int fd, n, eof, rc;
        if (process_leaf_path_v74(pid, "STATE", path) != 0)
                return -1;
        fd = dsys_open(path, SYS_O_RDONLY);
        if (fd < 3) return -1;
        n = dsys_read_words(fd, got, 2U);
        rc = n == 2 && got[0] == 010000000004UL &&
            got[1] == TEST_SIX6('S','W','A','P',' ',' ');
        eof = dsys_read_words(fd, got, 1U);
        if (dsys_close(fd) != 0 || n != 2 || eof != 0)
                return -1;
        return rc;
}

int main(int argc, kword_t **argv)
{
        struct sys_procinfo p;
        unsigned int mode, parent, count, i;
        int kids[MAX_CHILDREN_V358];
        int gate_r, gate_w, seen, failed, child;
        kword_t status, word;

        mode = startup_mode(argc, argv);
        touch_image(mode);
        if (mode == PRESSURE_MODE) {
                if (dsys_read_words(0, &word, 1U) != 0 ||
                    pressure_area[0] != (kword_t)mode ||
                    pressure_area[PRESSURE_WORDS_V358 - 1U] !=
                    ((kword_t)mode ^ 0123456701234UL))
                        return 2;
                return 0;
        }
        if (mode != 1U || dsys_procinfo((unsigned int)dsys_getpid(), &p) != 0 ||
            p.ppid == 0UL) return 3;
        parent = (unsigned int)p.ppid;
        if (dsys_procinfo(parent, &p) != 0 || p.words != 12288U)
                return 4;
        if (new_pipe(&gate_r, &gate_w) != 0) return 5;
        count = 0U;
        failed = 0;
        seen = observe_parent_v358(parent);
        /* Age DSH's WAIT_CHILD before adding younger pressure sleepers. */
        if (dsys_sleep(0200U) != 0) failed = 1;
        while (!failed && seen == 0 && count < MAX_CHILDREN_V358) {
                child = spawn_child(PRESSURE_MODE, gate_r);
                if (child <= 0) { failed = 1; break; }
                kids[count++] = child;
                if (wait_state((unsigned int)child, 3U) != 0) {
                        failed = 1; break;
                }
                seen = observe_parent_v358(parent);
        }
        if (dsys_close(gate_r) != 0) failed = 1;
        if (dsys_close(gate_w) != 0) failed = 1;
        for (i = 0U; i < count; ++i) {
                status = 0UL;
                if (dsys_wait((unsigned int)kids[i], &status, 0U) != kids[i] ||
                    SYS_WAIT_STATUS_KIND(status) != SYS_WAIT_EXITED ||
                    SYS_WAIT_STATUS_VALUE(status) != 0U) failed = 1;
        }
        (void)u_puts(1, "PRESSURE CHILDREN ");
        (void)u_put_uint(1, (kword_t)count);
        (void)u_crlf(1);
        if (failed || seen != 1) return 6;
        (void)u_puts(1, "DSH SWAPPED PID ");
        (void)u_put_uint(1, (kword_t)parent);
        (void)u_crlf(1);
        return 0;
}
