/* Exercise the exact production supervisor with scripted syscall results.
 * Host-only: native scheduling and resource pressure need guest tests. */
#include <assert.h>
#include <setjmp.h>
#include <stdio.h>

#define main init_main_v20261211_1
#include "init.c"
#undef main

enum operation { RUN, WAIT, SLEEP, DONE };

struct step {
        enum operation op;
        unsigned int arg;
        int rc;
        kword_t status;
};

static const struct step *steps;
static unsigned int cursor;
static unsigned int length;
static jmp_buf finish;

static const struct step *
next(enum operation op, unsigned int arg)
{
        const struct step *s;

        assert(cursor < length);
        s = &steps[cursor++];
        if (s->op == DONE) {
                assert(op == WAIT && arg == s->arg);
                longjmp(finish, 1);
        }
        assert(s->op == op && s->arg == arg);
        return s;
}

int dsys_run(struct sys_run_v2 *run)
{
        kword_t *block = (kword_t *)run;
        unsigned int p = SYS_RUN_V2_FIXED_WORDS;
        unsigned int pathwords = 1U + (unsigned int)(block[p] + 5U) / 6U;
        unsigned int i;

        assert(run->argc == 2U && run->fdmap_count == 3U);
        assert(run->envc == 0U && run->flags == SYS_RUN_PGRP_INHERIT);
        for (i = 0U; i < pathwords; ++i)
                assert(block[p+i] == block[p+pathwords+i]);
        p += 2U * pathwords;
        assert(block[p] == 1U);
        assert(block[p+1U] == S6W('0',' ',' ',' ',' ',' ') ||
            block[p+1U] == S6W('1',' ',' ',' ',' ',' '));
        assert(block[p+2U] == SYS_RUN_FD_MAP(0,0));
        assert(block[p+3U] == SYS_RUN_FD_MAP(1,1));
        assert(block[p+4U] == SYS_RUN_FD_MAP(2,2));
        assert(run->version_words == SYS_RUN_HEADER(SYS_RUN_VERSION_2,p+5U));
        return next(RUN, 0U)->rc;
}

int dsys_wait(unsigned int selector, kword_t *status, unsigned int flags)
{
        const struct step *s;

        assert(selector == 0U);
        s = next(WAIT, flags);
        *status = s->status;
        return s->rc;
}

int dsys_sleep(unsigned int ticks)
{
        return next(SLEEP, ticks)->rc;
}

int dsys_ttyctl(unsigned int op, unsigned int tty, unsigned int sink)
{
        (void)op;
        (void)tty;
        (void)sink;
        assert(0);
        return -1;
}

int dsys_writechar(int fd, int ch)
{
        (void)fd;
        (void)ch;
        return 0;
}

int dsys_write_words(int fd, kword_t *buf, unsigned int words)
{
        (void)fd;
        (void)buf;
        (void)words;
        assert(0);
        return -1;
}

#ifndef minimal
int ulog_event(unsigned int severity, unsigned int source,
    kword_t code, kword_t value)
{
        (void)severity;
        (void)source;
        (void)code;
        (void)value;
        return 0;
}
#endif


/* Host reference for the existing native decimal SIXBIT primitive. */
void
u_uint_s6(kword_t *dst, kword_t value)
{
        char buf[16];
        unsigned int i, n;

        n = (unsigned int)snprintf(buf, sizeof(buf), "%lu",
            (unsigned long)value);
        assert(n <= 12U);
        dst[0] = n;
        dst[1] = dst[2] = 0UL;
        for (i = 0; i < n; ++i)
                dst[1U + i / 6U] |=
                    (kword_t)(buf[i] - 040) << (30U - 6U * (i % 6U));
}

int
u_put_s6(int fd, const kword_t *s)
{
        (void)fd;
        assert(s != 0);
        return 0;
}


/* Host reference implementations of the shared native SIXBIT leaves.
 * The native guest test uses the real assembler implementations. */
static unsigned int
s6_digit(const kword_t *p, unsigned int i)
{
        return (unsigned int)((p[i/6U] >> (30U-6U*(i%6U))) & 077UL);
}

int
u_s6_find(const kword_t *p, unsigned int len, unsigned int first,
    unsigned int digit)
{
        while (first < len) {
                if (s6_digit(p, first) == digit)
                        return (int)first;
                ++first;
        }
        return -1;
}

void
u_s6_slice(kword_t *dst, const kword_t *src, unsigned int first,
    unsigned int count)
{
        unsigned int i;
        for (i = 0U; i < (count+5U)/6U; ++i)
                dst[i] = 0UL;
        for (i = 0U; i < count; ++i)
                dst[i/6U] |= (kword_t)s6_digit(src, first+i) <<
                    (30U-6U*(i%6U));
}

int
u_s6_uint(const kword_t *p, unsigned int len, unsigned int first,
    unsigned int radix, unsigned int max)
{
        unsigned int v = 0U, d;
        if (first >= len)
                return -1;
        while (first < len) {
                d = s6_digit(p, first++);
                if (d < 020U || d >= 020U + radix)
                        return -1;
                v = v*radix + d-020U;
                if (v > max)
                        return -1;
        }
        return (int)v;
}

#ifndef minimal
static int
parse_text_v3(const char *text, struct init_entry *entry)
{
        kword_t line[INIT_LINE_WORDS+1U];
        assert(u_s6_pack(line, INIT_LINE_WORDS+1U, text) == 0);
        return parse_entry(line+1U, (unsigned int)line[0], entry);
}

static void
test_parse_v3(void)
{
        struct init_entry e;
        kword_t expected[U_PATH_WORDS];
        assert(parse_text_v3("  # COMMENT", &e) == 1);
        assert(parse_text_v3("   ", &e) == 1);
        assert(parse_text_v3("20 : RESPWN : /SYSTEM/EXEC/LOGIN : DPY", &e) == 0);
        assert(e.tty == 20U && e.action == INIT_RESPWN &&
            e.output_sink == SYS_TTY_SINK_DPY && e.pid == 0U);
        assert(u_s6_pack(expected, U_PATH_WORDS, "/SYSTEM/EXEC/LOGIN") == 0);
        assert(e.path[0] == expected[0]);
        for (unsigned int i = 0U; i < (expected[0]+5U)/6U; ++i)
                assert(e.path[i+1U] == expected[i+1U]);
        assert(parse_text_v3("0:ONCE:/X:NATIVE", &e) == 0);
        assert(e.tty == 0U && e.action == INIT_ONCE &&
            e.output_sink == SYS_TTY_SINK_NATIVE);
        assert(parse_text_v3("1:RESPWN:/X", &e) == 0);
        assert(parse_text_v3("1:RESPAWN:/X", &e) < 0);
        assert(parse_text_v3("1:RESPWNX:/X", &e) < 0);
        assert(parse_text_v3("1:RESPWN:", &e) < 0);
        assert(parse_text_v3("21:RESPWN:/X", &e) < 0);
        assert(parse_text_v3("-1:RESPWN:/X", &e) < 0);
        assert(parse_text_v3("1:RESPWN:/X:DPY:X", &e) < 0);
        assert(parse_text_v3("1:RESPWN:/X:DPYX", &e) < 0);
        assert(parse_text_v3("1::/X", &e) < 0);
}

/* Drive the exact SYSTEM reader, using real S6REC decoding. */
static kword_t policy_words_v3[256];
static unsigned int policy_used_v3, policy_pos_v3, policy_mask_v3;
static unsigned int policy_calls_v3;
static int policy_missing_v3;
static int inittab_fixture_v20261212_18;

int
dsys_stat(kword_t *path, struct vfs_stat *st)
{
        if (inittab_fixture_v20261212_18) {
                if (path[0] == inittab_path_v2[0]) {
                        st->type = VFS_TYPE_REG;
                        return 0;
                }
                assert(path[0] == cty_path_v2[0] || path[0] == ge_path_v2[0]);
                st->type = VFS_TYPE_CHAR;
                return 0;
        }
        assert(path[0] == system_path_v2[0] &&
            path[1] == system_path_v2[1] && path[2] == system_path_v2[2] &&
            path[3] == system_path_v2[3]);
        if (policy_missing_v3)
                return -1;
        st->type = VFS_TYPE_REG;
        return 0;
}

int
dsys_open(kword_t *path, unsigned int flags)
{
        (void)path;
        assert(flags == SYS_O_RDONLY);
        policy_pos_v3 = 0;
        return 3;
}

int
dsys_close(int fd)
{
        assert(fd == 3);
        return 0;
}

int
dsys_read_words(int fd, kword_t *buf, unsigned int n)
{
        unsigned int i;
        assert(fd == 3);
        if (n > policy_used_v3-policy_pos_v3)
                n = policy_used_v3-policy_pos_v3;
        for (i = 0; i < n; ++i)
                buf[i] = policy_words_v3[policy_pos_v3++];
        return (int)n;
}

int
dsys_storagectl(unsigned int mask)
{
        ++policy_calls_v3;
        policy_mask_v3 = mask;
        return 0;
}

static void
add_policy_v3(const char *text)
{
        kword_t line[INIT_LINE_WORDS+1U];
        unsigned int i, words;
        assert(u_s6_pack(line, INIT_LINE_WORDS+1U, text) == 0);
        words = (unsigned int)(line[0]+5U)/6U;
        assert(policy_used_v3+words+1U <= sizeof(policy_words_v3)/sizeof(policy_words_v3[0]));
        policy_words_v3[policy_used_v3++] = (1UL<<30) | line[0];
        for (i = 1U; i <= words; ++i)
                policy_words_v3[policy_used_v3++] = line[i];
}

static void
test_policy_v3(void)
{
        policy_used_v3 = policy_calls_v3 = 0U;
        add_policy_v3(" # COMMENT");
        add_policy_v3("SWAP = OFF");
        add_policy_v3(" LOG = AUTO ");
        assert(load_system_policy() == 0);
        assert(policy_calls_v3 == 1U && policy_mask_v3 == SYS_STORAGECTL_LOGSTORE);
        policy_used_v3 = policy_calls_v3 = 0U;
        add_policy_v3("LOG=OFF");
        assert(load_system_policy() == 0);
        assert(policy_calls_v3 == 1U && policy_mask_v3 == SYS_STORAGECTL_SWAP);
        policy_used_v3 = policy_calls_v3 = 0U;
        add_policy_v3("LOGSTORE=OFF");
        assert(load_system_policy() < 0 && policy_calls_v3 == 0U);
        policy_used_v3 = 0U;
        add_policy_v3("LOG=OFF");
        add_policy_v3("LOG=AUTO");
        assert(load_system_policy() < 0 && policy_calls_v3 == 0U);
        policy_used_v3 = 0U;
        add_policy_v3("LOG=OFF AUTO");
        assert(load_system_policy() < 0 && policy_calls_v3 == 0U);
        policy_missing_v3 = 1;
        assert(load_system_policy() == 0 && policy_calls_v3 == 1U);
        assert(policy_mask_v3 == (SYS_STORAGECTL_SWAP|SYS_STORAGECTL_LOGSTORE));
}

/* Fill the entire eight-entry lifetime table, including maximum paths.
 * The ninth record must not extend the table; malformed records do not
 * occupy a service slot. */
static void
test_full_table_v20261212_18(void)
{
        char path[SYS_RUN_PATH_MAX_CHARS + 1U];
        char line[INIT_LINE_MAX + 1U];
        kword_t expected[U_PATH_WORDS];
        unsigned int i, j;

        path[0] = '/';
        for (i = 1U; i < SYS_RUN_PATH_MAX_CHARS; ++i)
                path[i] = 'X';
        path[i] = 0;
        assert(u_s6_pack(expected, U_PATH_WORDS, path) == 0);
        policy_used_v3 = 0;
        add_policy_v3("MALFORMED");
        for (i = 0; i < INIT_MAX_ENTRIES; ++i) {
                assert(snprintf(line, sizeof(line), "%u:RESPWN:%s:NATIVE", i, path)
                    < (int)sizeof(line));
                add_policy_v3(line);
        }
        add_policy_v3("0:ONCE:/X");
        inittab_fixture_v20261212_18 = 1;
        assert(load_inittab() == 0);
        inittab_fixture_v20261212_18 = 0;
        assert(init_count == INIT_MAX_ENTRIES);
        for (i = 0; i < INIT_MAX_ENTRIES; ++i) {
                assert(init_entries[i].tty == i && init_entries[i].pid == 0U);
                assert(init_entries[i].action == INIT_RESPWN);
                assert(init_entries[i].output_sink == SYS_TTY_SINK_NATIVE);
                for (j = 0; j < U_PATH_WORDS; ++j)
                        assert(init_entries[i].path[j] == expected[j]);
        }
}
#endif

#define EXIT_STATUS SYS_WAIT_STATUS(SYS_WAIT_EXITED, 1U)
#define STOP_STATUS SYS_WAIT_STATUS(SYS_WAIT_STOPPED, SYS_EVENT_TSTP)
#define RETRY { SLEEP, INIT_RETRY_TICKS_V2, 0, 0 }

/* A failed initial RUN must progress with a different live child.
 * STOP and adopted child EXIT must not retire an unrelated service.
 * Each failed or immediate-exit respawn passes through a sleep. */
static const struct step retry_steps[] = {
        { RUN, 0, -1, 0 }, { RUN, 0, 42, 0 },
        { WAIT, SYS_WAIT_NOHANG, 0, 0 }, RETRY, { RUN, 0, 11, 0 },
        { WAIT, 0, 42, EXIT_STATUS },
        { WAIT, 0, 11, STOP_STATUS },
        { WAIT, 0, 11, EXIT_STATUS },
        { WAIT, SYS_WAIT_NOHANG, -1, 0 }, RETRY, { RUN, 0, 12, 0 },
        { WAIT, 0, 99, EXIT_STATUS },
        { WAIT, 0, 12, EXIT_STATUS },
        { WAIT, SYS_WAIT_NOHANG, -1, 0 }, RETRY, { RUN, 0, -1, 0 },
        { WAIT, SYS_WAIT_NOHANG, -1, 0 }, RETRY, { RUN, 0, 13, 0 },
        { DONE, 0, 0, 0 }
};

/* A successfully launched ONCE service must not respawn. With no
 * children remaining, repeated WAIT errors must be separated by sleep. */
static const struct step once_steps[] = {
        { RUN, 0, -1, 0 },
        { WAIT, SYS_WAIT_NOHANG, -1, 0 }, RETRY, { RUN, 0, 21, 0 },
        { WAIT, 0, 21, EXIT_STATUS },
        { WAIT, 0, -1, 0 }, RETRY,
        { WAIT, 0, -1, 0 }, RETRY,
        { DONE, 0, 0, 0 }
};

#ifndef minimal
static void
entry(unsigned int i, unsigned int action)
{
        init_entries[i].tty = i;
        init_entries[i].output_sink = SYS_TTY_SINK_NATIVE;
        init_entries[i].action = action;
        init_entries[i].pid = 0;
        assert(u_s6_pack(init_entries[i].path, U_PATH_WORDS,
            "/SYSTEM/EXEC/LOGIN") == 0);
}

#endif

static void
run_steps(const struct step *script, unsigned int count)
{
        steps = script;
        length = count;
        cursor = 0;
        if (setjmp(finish) == 0) {
                init_start_pending_v2();
                init_supervise_v2();
                assert(0);
        }
        assert(cursor == length);
}

int
main(void)
{
#ifdef minimal
        assert(init_count == 2U);
        assert(init_config_v4[0].action == INIT_RESPWN);
        assert(init_config_v4[1].action == INIT_ONCE);
        assert(init_config_v4[0].path == init_config_v4[1].path);
        run_steps(retry_steps, sizeof(retry_steps) / sizeof(retry_steps[0]));
        assert(init_pids_v4[0] == 13 && init_pids_v4[1] == -1);
        init_pids_v4[0] = -1;
        init_pids_v4[1] = 0;
        run_steps(once_steps, sizeof(once_steps) / sizeof(once_steps[0]));
        assert(init_pids_v4[0] == -1 && init_pids_v4[1] == -1);
#else
        struct init_entry entries_v20261212_18[INIT_MAX_ENTRIES];
        init_entries = entries_v20261212_18;
        test_parse_v3();
        test_policy_v3();
        test_full_table_v20261212_18();
        init_count = 2;
        entry(0, INIT_RESPWN);
        entry(1, INIT_ONCE);
        run_steps(retry_steps, sizeof(retry_steps) / sizeof(retry_steps[0]));
        assert(init_entries[0].pid == 13 && init_entries[0].action == INIT_RESPWN);
        assert(init_entries[1].pid == 0 && init_entries[1].action == 0);
        init_count = 1;
        entry(0, INIT_ONCE);
        run_steps(once_steps, sizeof(once_steps) / sizeof(once_steps[0]));
        assert(init_entries[0].pid == 0 && init_entries[0].action == 0);
#endif
        puts("init-supervisor-v20261211-1: PASS");
        return 0;
}
