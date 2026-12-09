#include <stdlib.h>
/* Compare borrowed expanded and counted startup argument views. */
#include <stdio.h>
#include <string.h>
#include "dsh.h"

const struct dsh_s6 *dsh_var_get(const struct dsh_state *st,
    const struct dsh_s6 *name)
{
        (void)st;
        (void)name;
        return 0;
}
int dsys_getpid(void) { return 12; }
int dsys_getcwd(kword_t *p, unsigned int n) { (void)p; (void)n; return -1; }

static struct dsh_state state;
static struct dsh_s6 expanded[DSH_MAX_ARGS];
static kword_t records[DSH_MAX_ARGS][DSH_S6_MAX_WORDS + 1U];
static kword_t *counted[DSH_MAX_ARGS];

static int
make_s6(struct dsh_s6 *s, const char *text)
{
        dsh_s6_clear(s);
        while (*text)
                if (dsh_s6_append(s, *text++) != 0)
                        return -1;
        return 0;
}

static int
check(const char *text, const char *expected, int success)
{
        struct dsh_s6 in, out;
        kword_t record[DSH_S6_MAX_WORDS+1U];
        unsigned int mode;
        int rc;

        if (make_s6(&in, text) != 0)
                return -1;
        for (mode = 0; mode < 2; ++mode) {
                state.args = mode ? expanded : 0;
                state.counted_args = mode ? 0 : counted;
                if (dsh_s6_pack(&in, record, DSH_S6_MAX_WORDS+1U)) return -1;
                rc = dsh_expand_record(&state, record, &out, 0);
                if ((rc == 0) != success ||
                    (success && !dsh_s6_eq_text(&out, expected))) {
                        fprintf(stderr, "FAIL mode=%u input=%s\n", mode, text);
                        return -1;
                }
        }
        return 0;
}

int
main(void)
{
        char all[2 * DSH_MAX_ARGS];
        char full[DSH_S6_MAX_CHARS + 1U];
        char one[2] = { 'A', 0 };
        unsigned int i;

        if (make_s6(&state.identity, "DSH") != 0)
                return 1;
        state.arg0 = &state.identity;
        state.argc = DSH_MAX_ARGS;
        for (i = 0; i < DSH_MAX_ARGS; ++i) {
                one[0] = (char)('A' + i);
                if (make_s6(&expanded[i], one) != 0 ||
                    dsh_s6_pack(&expanded[i], records[i],
                        DSH_S6_MAX_WORDS + 1U) != 0)
                        return 2;
                counted[i] = records[i];
                all[2*i] = one[0];
                all[2*i+1] = ' ';
        }
        all[sizeof(all)-1] = 0;
        if (check("$@", all, 1) || check("$#", "24", 1) ||
            check("$0:$1:$9", "DSH:A:I", 1))
                return 3;
        memset(full, 'Z', sizeof(full)-1);
        full[sizeof(full)-1] = 0;
        if (make_s6(&expanded[0], full) != 0 ||
            dsh_s6_pack(&expanded[0], records[0],
                DSH_S6_MAX_WORDS + 1U) != 0)
                return 4;
        state.argc = 2;
        if (check("$1", full, 1) || check("X$1", "", 0) ||
            check("$@", "", 0) || check("$3", "", 1))
                return 5;
        dsh_s6_clear(&expanded[0]);
        records[0][0] = 0;
        if (check("$1:$2", ":B", 1) || check("$@", " B", 1))
                return 6;
        state.argc = 0;
        if (check("$0:$1:$@:$#", "DSH:::0", 1))
                return 7;
        puts("DSH positional expansion: both views PASS");
        return 0;
}

/* New write/diagnostic paths are not part of this read-only fixture. */
int dsh_assign_var(struct dsh_state *st, const struct dsh_s6 *name, const struct dsh_s6 *value, int exported)
{ (void)st; (void)name; (void)value; (void)exported; abort(); }
int u_putc(int fd, int ch) { (void)fd; (void)ch; abort(); }
int u_puts(int fd, const char *s) { (void)fd; (void)s; abort(); }
int u_crlf(int fd) { (void)fd; abort(); }
