/* Exercise the actual minimal input loop and extracted startup planner.
 * The parser and executor are deliberately not linked into this host test.
 */
#define DSH_ENABLE_EDITOR 0
#define DSH_ENABLE_HISTORY 0
#define DSH_ENABLE_COMPLETION 0
#define main dsh_application_main
#include "dsh.c"
#include "dsh_interactive.c"
#undef main

#include <stdio.h>
#include <string.h>

static const char *input;
static unsigned int beeps, raw_calls, env_calls;
static int tty, refuse_raw;
static kword_t records[4][DSH_LINE_MAX_WORDS + 1U];
static kword_t *argv_test[5];
static struct dsh_start_plan plan;

int
dsys_readchar(int fd)
{
        (void)fd;
        if (*input == 0)
                return -1;
        return (unsigned char)*input++;
}

int
u_putc(int fd, int ch)
{
        (void)fd;
        if (ch == 007)
                ++beeps;
        return 0;
}

int
u_puts(int fd, const char *s)
{
        while (*s != 0)
                (void)u_putc(fd, *s++);
        return 0;
}

int
u_crlf(int fd)
{
        (void)fd;
        return 0;
}

int
dsys_procctl(unsigned int op, unsigned int arg)
{
        switch (op) {
        case SYS_PROCCTL_GETPGRP:
                return 42;
        case SYS_PROCCTL_GETTTY:
                return tty ? SYS_TTY_ATTACHED(0) : SYS_TTY_NO_TTY;
        case SYS_PROCCTL_ISATTY:
                return tty ? 0 : -1;
        case SYS_PROCCTL_TTY_SETMODE:
                if (arg == SYS_TTY_MODE_RAW) {
                        ++raw_calls;
                        return refuse_raw ? -1 : (int)arg;
                }
                break;
        }
        return -1;
}

int
dsh_var_set(struct dsh_state *st, const struct dsh_s6 *name,
    const struct dsh_s6 *value, int exported)
{
        (void)st;
        if (exported && dsh_s6_eq_text(name, "HOME") &&
            dsh_s6_eq_text(value, "/HOME/ROOT"))
                ++env_calls;
        return 0;
}

static void
record(unsigned int slot, const char *s)
{
        unsigned int i, n;

        memset(records[slot], 0, sizeof(records[slot]));
        n = (unsigned int)strlen(s);
        records[slot][0] = n;
        for (i = 0; i < n; ++i)
                records[slot][1U + i / 6U] |=
                    (kword_t)(s[i] - 040) << (30U - 6U * (i % 6U));
        argv_test[slot] = records[slot];
}

/* Model the packed-reader contract, including exact destination and
 * capacity, EOF/error propagation and the maximum legal line. */
static int packed_result;
static unsigned int packed_calls, shared_calls;
static int
packed_model(kword_t *buf, unsigned int words)
{
        unsigned int i;
        if (buf != dsh_input_line.words || words != DSH_LINE_MAX_WORDS)
                return U_TEXT_ERROR;
        if (packed_result >= 0) {
                for (i = 0U; i < words; ++i)
                        buf[i] = 0;
                for (i = 0U; i < (unsigned int)packed_result; ++i)
                        buf[i / 6U] |= (kword_t)041 << (30U - 6U * (i % 6U));
        }
        return packed_result;
}

int
u_text_getpacked(struct u_text_reader *r, kword_t *buf, unsigned int words)
{
        if (!r || r->fd != 7) return U_TEXT_ERROR;
        ++packed_calls;
        return packed_model(buf, words);
}

int
u_text_getpacked_fd(int fd, kword_t *buf, unsigned int words)
{
        if (fd != 0) return U_TEXT_ERROR;
        ++shared_calls;
        return packed_model(buf, words);
}

static int
line_equals(const char *s)
{
        unsigned int i;

        if (dsh_input_line.len != strlen(s))
                return 0;
        for (i = 0U; i < dsh_input_line.len; ++i)
                if (dsh_line_get(&dsh_input_line, i) != s[i])
                        return 0;
        return 1;
}

int
main(void)
{
        char full[DSH_LINE_MAX_CHARS + 4U];
        kword_t *env[2];
        unsigned int i;

        input = "echo abc\177d\tX\r";
        if (dsh_getline_tty(&dsh_main_state) != 0 ||
            !line_equals("ECHO ABD X"))
                return 1;
        input = "CANCEL\003";
        if (dsh_getline_tty(&dsh_main_state) != 1 || dsh_input_line.len)
                return 2;
        input = "\004";
        if (dsh_getline_tty(&dsh_main_state) != -1)
                return 3;
        for (i = 0U; i <= DSH_LINE_MAX_CHARS; ++i)
                full[i] = 'A';
        full[i++] = '\010';
        full[i++] = '\r';
        full[i] = 0;
        input = full;
        if (dsh_getline_tty(&dsh_main_state) != 0 || beeps != 1U ||
            dsh_input_line.len != DSH_LINE_MAX_CHARS - 1U ||
            dsh_line_get(&dsh_input_line, DSH_LINE_MAX_CHARS - 2U) != 'A')
                return 4;

        record(0, "DSH");
        record(1, "-L");
        record(3, "HOME=/HOME/ROOT");
        env[0] = records[3];
        env[1] = 0;
        tty = 1;
        if (dsh_start_prepare(&dsh_main_state, &dsh_input_line, &plan,
            2, argv_test, env) != 0 || plan.mode != DSH_START_LOOP ||
            !plan.login || !plan.interactive || raw_calls != 0U ||
            env_calls != 1U || dsh_main_state.shell_pgrp != 42U ||
            !dsh_main_state.tty_attached)
                return 5;
        if (dsh_interactive_enter_tty() != 0 || raw_calls != 1U)
                return 13;
        if (dsh_start_prepare(&dsh_main_state, &dsh_input_line, &plan,
            3, argv_test, 0) != DSH_ERROR)
                return 6;
        record(1, "-C");
        record(2, "ECHO HELLO");
        record(3, "ARG1");
        if (dsh_start_prepare(&dsh_main_state, &dsh_input_line, &plan,
            4, argv_test, 0) != 0 || plan.mode != DSH_START_COMMAND ||
            !line_equals("ECHO HELLO") || dsh_main_state.argc != 1U ||
            dsh_main_state.args != 0 || dsh_main_state.counted_args != argv_test + 3 ||
            raw_calls != 1U || dsh_main_state.interactive)
                return 7;
        record(1, "-S");
        if (dsh_start_prepare(&dsh_main_state, &dsh_input_line, &plan,
            3, argv_test, 0) != 0 || plan.mode != DSH_START_CAPTURE)
                return 8;
        if (dsh_start_prepare(&dsh_main_state, &dsh_input_line, &plan,
            2, argv_test, 0) != DSH_ERROR)
                return 9;
        record(1, "/HOME/SCRIPT");
        record(2, "ARG2");
        if (dsh_start_prepare(&dsh_main_state, &dsh_input_line, &plan,
            3, argv_test, 0) != 0 || plan.mode != DSH_START_FILE ||
            !dsh_s6_eq_text(&plan.path, "/HOME/SCRIPT") ||
            !dsh_s6_eq_text(dsh_main_state.arg0, "/HOME/SCRIPT") ||
            dsh_main_state.args != 0 || dsh_main_state.counted_args != argv_test + 2)
                return 10;
        tty = 0;
        if (dsh_start_prepare(&dsh_main_state, &dsh_input_line, &plan,
            1, argv_test, 0) != 0 || plan.mode != DSH_START_LOOP ||
            plan.interactive || plan.login || raw_calls != 1U)
                return 11;
        tty = refuse_raw = 1;
        if (dsh_start_prepare(&dsh_main_state, &dsh_input_line, &plan,
            1, argv_test, 0) != 0 || raw_calls != 1U ||
            dsh_interactive_enter_tty() != 1 || raw_calls != 2U)
                return 12;
        /* Classify only: neither import ENV nor enter RAW, even when
         * the caller requested an interactive login. */
        refuse_raw = 0;
        record(3,"HOME=/HOME/ROOT");
        record(1,"-L");
        dsh_main_state.status = 77U;
        if (dsh_start_classify(&dsh_input_line,&plan,2,argv_test) ||
            !plan.login || !plan.interactive || env_calls != 1U ||
            raw_calls != 2U || dsh_main_state.status != 77U) return 14;
        dsh_start_apply(&dsh_main_state,&plan,2,argv_test,env);
        if (env_calls != 2U || raw_calls != 2U ||
            !dsh_main_state.interactive || dsh_main_state.status) return 15;
        record(1,"-C"); record(2,"ECHO TEST");
        if (dsh_start_classify(&dsh_input_line,&plan,3,argv_test) ||
            plan.interactive || plan.login || plan.mode != DSH_START_COMMAND ||
            env_calls != 2U || raw_calls != 2U) return 16;
        if (dsh_start_prepare(&dsh_main_state,&dsh_input_line,&plan,2,argv_test,env) != DSH_ERROR ||
            env_calls != 2U || raw_calls != 2U) return 17;
        {
                struct u_text_reader reader;
                reader.fd = 7;
                packed_result = DSH_LINE_MAX_CHARS;
                if (dsh_read_line(&reader) || packed_calls != 1U ||
                    dsh_input_line.len != DSH_LINE_MAX_CHARS ||
                    dsh_line_get(&dsh_input_line, DSH_LINE_MAX_CHARS-1U) != 'A')
                        return 18;
                packed_result = 1;
                if (dsh_read_line(&reader) || !line_equals("A") ||
                    dsh_input_line.words[DSH_LINE_MAX_WORDS-1U]) return 19;
                packed_result = 0;
                if (dsh_read_line(&reader) || dsh_input_line.len) return 20;
                packed_result = U_TEXT_EOF;
                if (dsh_read_line(&reader) != U_TEXT_EOF) return 21;
                packed_result = U_TEXT_ERROR;
                if (dsh_read_line(&reader) != U_TEXT_ERROR || packed_calls != 5U)
                        return 22;
        }
        packed_result = 1;
        if (dsh_read_line(0) || !line_equals("A") || shared_calls != 1U ||
            packed_calls != 5U) return 23;
        packed_result = U_TEXT_EOF;
        if (dsh_read_line(0) != U_TEXT_EOF || shared_calls != 2U) return 24;
        packed_result = U_TEXT_ERROR;
        if (dsh_read_line(0) != U_TEXT_ERROR || shared_calls != 3U ||
            packed_calls != 5U) return 25;
        puts("DSH minimal input and startup: 25 cases PASS");
        return 0;
}
