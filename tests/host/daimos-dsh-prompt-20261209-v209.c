/* Exercise the actual prompt and shared expansion. Variable lookups use
 * one ephemeral scratch record, just like the native variable table. */
#define DSH_ENABLE_EDITOR 0
#define DSH_ENABLE_HISTORY 0
#define DSH_ENABLE_COMPLETION 0
#include "dsh_interactive.c"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static struct dsh_state state;
static struct dsh_s6 scratch;
static const char *ps1, *ps2, *user, *cwd;
static unsigned int cwd_calls, pid_calls, pos;
static char screen[80];
static int pid = 123;

static void pack(struct dsh_s6 *s, const char *p)
{
        dsh_s6_clear(s);
        while (*p)
                if (dsh_s6_append(s, *p++) != 0)
                        abort();
}

const kword_t *dsh_var_view_v209(const struct dsh_state *st,
    const struct dsh_s6 *name,unsigned int *len)
{
        const char *p = 0;
        (void)st;
        if (dsh_s6_eq_text(name, "PS1")) p = ps1;
        else if (dsh_s6_eq_text(name, "PS2")) p = ps2;
        else if (dsh_s6_eq_text(name, "USER")) p = user;
        else if (dsh_s6_eq_text(name, "PWD")) p = "ORDINARY";
        /* Invalidate the previous lookup result even on a miss. */
        pack(&scratch, p ? p : "");
        *len=scratch.len; return p ? scratch.words : 0;
}
int dsys_getpid(void) { ++pid_calls; return pid; }
int dsys_getcwd(kword_t *p, unsigned int n)
{
        unsigned int i, len;
        ++cwd_calls;
        if (!cwd) return -1;
        len = (unsigned int)strlen(cwd);
        if (len > (n - 1U) * 6U) return -1;
        for (i = 0; i < n; ++i) p[i] = 0;
        p[0] = len;
        for (i = 0; i < len; ++i)
                p[1U + i/6U] |= (kword_t)(cwd[i]-040) << (30U-6U*(i%6U));
        return 0;
}
int u_putc(int fd, int ch)
{
        if (fd != 1 || pos + 1U >= sizeof(screen)) abort();
        screen[pos++] = (char)ch;
        screen[pos] = 0;
        return 0;
}
int u_puts(int fd, const char *p)
{
        while (*p) (void)u_putc(fd, *p++);
        return 0;
}

static void check(unsigned int more, const char *expect, unsigned int n_cwd,
    unsigned int n_pid)
{
        struct dsh_state before = state;
        pos = cwd_calls = pid_calls = 0;
        screen[0] = 0;
        dsh_put_prompt(&state, more);
        if (strcmp(screen, expect) || cwd_calls != n_cwd || pid_calls != n_pid ||
            memcmp(&before, &state, sizeof(state))) {
                fprintf(stderr, "prompt FAIL: '%s' != '%s' cwd=%u pid=%u\n",
                    screen, expect, cwd_calls, pid_calls);
                exit(1);
        }
}

int main(void)
{
        struct dsh_s6 in, out;
        kword_t rec[1U + DSH_S6_MAX_WORDS];
        char longvalue[66];
        state.status = 127;
        user = "ROOT";
        cwd = "/HOME/ROOT";
        check(0, "# ", 0, 0);
        check(1, "> ", 0, 0);
        ps1 = "CUSTOM> "; check(0, "CUSTOM> ", 0, 0);
        ps1 = ""; check(0, "", 0, 0);
        ps2 = ""; check(1, "", 0, 0);
        ps1 = "$USER:$PWD:$?:$$> ";
        check(0, "ROOT:/HOME/ROOT:127:123> ", 1, 1);
        cwd = "/CONFIG"; state.status = 1; pid = 7;
        check(0, "ROOT:/CONFIG:1:7> ", 1, 1);
        ps2 = "$[PWD]:$[USER]> "; check(1, "/CONFIG:ROOT> ", 1, 0);
        ps1 = "\\$USER:\\\\:$MISSING:*?"; check(0, "$USER:\\::*?", 0, 0);
        ps1 = "$USER"; user = "$PWD"; check(0, "$PWD", 0, 0);
        ps1 = "$MISSING"; check(0, "", 0, 0);
        ps1 = "$["; check(0, "# ", 0, 0);
        ps2 = "$[]"; check(1, "> ", 0, 0);
        ps1 = "PREFIX:$PWD"; cwd = 0; check(0, "# ", 1, 0);
        memset(longvalue, 'X', 64); longvalue[64] = 0;
        cwd = longvalue; ps1 = "$PWD"; check(0, longvalue, 1, 0);
        ps1 = "$PWD!"; check(0, "# ", 1, 0);
        longvalue[64] = 'X'; longvalue[65] = 0;
        ps1 = "$PWD"; check(0, "# ", 1, 0);
        ps1 = "$$"; pid = -1; check(0, "# ", 0, 1);
        /* PWD remains an ordinary variable outside the prompt. */
        pack(&in, "$PWD");
        if (dsh_s6_pack(&in, rec, 1U + DSH_S6_MAX_WORDS) ||
            dsh_expand_record(&state, rec, &out, 0) ||
            !dsh_s6_eq_text(&out, "ORDINARY") || cwd_calls) return 2;
        puts("PASS: 18 prompt checks plus ordinary PWD semantics");
        return 0;
}

/* New write/diagnostic paths are not part of this read-only fixture. */
int dsh_assign_var(struct dsh_state *st, const struct dsh_s6 *name, const struct dsh_s6 *value, int exported)
{ (void)st; (void)name; (void)value; (void)exported; abort(); }
int u_crlf(int fd) { (void)fd; abort(); }
