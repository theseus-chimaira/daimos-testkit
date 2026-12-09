#include <stdlib.h>
/* Host-level bounded DSH expansion tests. */
#include <stdio.h>
#include "dsh.h"

static struct dsh_s6 variable;
static struct dsh_s6 value;
static int failures;

const struct dsh_s6 *dsh_var_get(const struct dsh_state *st,
    const struct dsh_s6 *name)
{
    (void)st;
    return dsh_s6_eq_text(name, "NAME") ? &value : 0;
}
int dsys_getpid(void) { return 12; }
int dsys_getcwd(kword_t *p, unsigned int n) { (void)p; (void)n; return -1; }

static int make_s6(struct dsh_s6 *s, const char *str)
{
    dsh_s6_clear(s);
    while (*str) {
        if (dsh_s6_append(s, *str++) != 0)
            return -1;
    }
    return 0;
}
static void check(const char *input, const char *expected, int good)
{
    struct dsh_s6 in, out;
        kword_t record[DSH_S6_MAX_WORDS+1U];
    int rc;
    if (make_s6(&in, input)) { ++failures; return; }
    if (dsh_s6_pack(&in, record, DSH_S6_MAX_WORDS+1U)) { ++failures; return; }
    rc = dsh_expand_record(0, record, &out, 0);
    if ((rc == 0) != good ||
        (good && !dsh_s6_eq_text(&out, expected))) {
        fprintf(stderr, "FAIL: %s\n", input);
        ++failures;
    }
}
int main(void)
{
    make_s6(&variable, "NAME");
    make_s6(&value, "VALUE");
    check("$[NAME]", "VALUE", 1);
    check("PRE$[NAME]POST", "PREVALUEPOST", 1);
    check("$[MISSING]", "", 1);
    check("$[]", "", 0);
    check("$[NAME", "", 0);
    check("$[1NAME]", "", 0);
    check("$[NAME:-X]", "VALUE", 1);
    check("$NAME", "VALUE", 1);
    if (failures) return 1;
    puts("DSH bracketed expansion PASS");
    return 0;
}

/* New write/diagnostic paths are not part of this read-only fixture. */
int dsh_assign_var(struct dsh_state *st, const struct dsh_s6 *name, const struct dsh_s6 *value, int exported)
{ (void)st; (void)name; (void)value; (void)exported; abort(); }
int u_putc(int fd, int ch) { (void)fd; (void)ch; abort(); }
int u_puts(int fd, const char *s) { (void)fd; (void)s; abort(); }
int u_crlf(int fd) { (void)fd; abort(); }
