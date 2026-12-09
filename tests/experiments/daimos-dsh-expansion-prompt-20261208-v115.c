#include "dsh.h"

struct dsh_s6 dsh_var_scratch;

static int
dsh_name_char(int ch, int first)
{
        return (ch >= 'A' && ch <= 'Z') || ch == '_' ||
            (!first && ch >= '0' && ch <= '9');
}

/* Startup and nested arguments share one counted representation. */
static int
dsh_append_arg(struct dsh_s6 *out, const struct dsh_state *st,
    unsigned int index)
{
        return dsh_s6_append_record(out, st->counted_args[index]);
}

/* Use the common unsigned decimal formatter. Partial overflow still
 * appends the fitting prefix, through the existing record primitive. */
extern void u_uint_s6(kword_t *, kword_t);
static int
dsh_append_uint(struct dsh_s6 *out, unsigned int value)
{
        kword_t record[3];
        u_uint_s6(record, (kword_t)value);
        return dsh_s6_append_record(out, record);
}

/* Native range lookup uses the existing ephemeral variable scratch. */
extern const struct dsh_s6 *dsh_var_get_range(const struct dsh_state *,
    const kword_t *, int, int);

static int
dsh_expand(const struct dsh_state *st, const kword_t *in,
    struct dsh_s6 *out, struct dsh_mask *out_quote_mask, int prompt)
{
        const struct dsh_s6 *value;
        struct dsh_mask masks[2];
        int len, begin, first, i, last;
        unsigned int n;
        int ch;
        int quoted;

        len = (int)DSH_RECORD_LEN(in);
        dsh_record_masks(in, masks);
        dsh_s6_clear(out);
        if (out_quote_mask != 0)
                dsh_mask_clear(out_quote_mask);
        for (i = 0U; i < len;) {
                ch = dsh_record_get(in, i++);
                /* Stored prompt templates have no lexer quote masks. */
                if (prompt && ch == '\\' && i < len &&
                    (dsh_record_get(in, i) == '$' ||
                     dsh_record_get(in, i) == '\\')) {
                        if (dsh_s6_append(out, dsh_record_get(in, i++)) != 0)
                                return -1;
                        continue;
                }
                quoted = out_quote_mask != 0 && dsh_mask_test(&masks[1], i - 1U);
                if (ch != '$' || dsh_mask_test(&masks[0], i - 1U) ||
                    i >= len) {
                        begin = out->len;
                        if (dsh_s6_append(out, ch) != 0)
                                return -1;
                        goto mark_quotes;
                }
                begin = out->len;
                ch = dsh_record_get(in, i);
                if (ch >= '0' && ch <= '9') {
                        ++i;
                        n = (unsigned int)(ch - '0');
                        if (n == 0U) {
                                if (dsh_s6_append_s6(out, &st->identity) != 0)
                                        return -1;
                        } else if (n <= st->argc &&
                            dsh_append_arg(out, st, n - 1U) != 0)
                                return -1;
                        goto mark_quotes;
                }
                if (ch == '?' || ch == '#') {
                        ++i;
                        if (dsh_append_uint(out, ch == '?' ? st->status : st->argc) != 0)
                                return -1;
                        goto mark_quotes;
                }
                if (ch == '$') {
                        int pid;

                        ++i;
                        pid = dsys_getpid();
                        if (pid < 0 ||
                            dsh_append_uint(out, (unsigned int)pid) != 0)
                                return -1;
                        goto mark_quotes;
                }
                if (ch == '@') {
                        unsigned int a;

                        ++i;
                        for (a = 0U; a < st->argc; ++a) {
                                if (a != 0U &&
                                    dsh_s6_append(out, ' ') != 0)
                                        return -1;
                                if (dsh_append_arg(out, st, a) != 0)
                                        return -1;
                        }
                        goto mark_quotes;
                }
                if (ch == '[') {
                        ++i;
                        first = i;
                        while (i < len && dsh_record_get(in, i) != ']') {
                                if (!dsh_name_char(dsh_record_get(in, i),
                                    i == first))
                                        return -1;
                                ++i;
                        }
                        /* An empty or unterminated bracketed variable is
                         * invalid.  Never silently use the truncated name. */
                        if (i == first || i >= len)
                                return -1;
                        last = i;
                        ++i;
                } else {
                        first = i;
                        while (i < len) {
                                ch = dsh_record_get(in, i);
                                if (!dsh_name_char(ch, i == first))
                                        break;
                                ++i;
                        }
                        last = i;
                }
                /* PWD is virtual only in a prompt, never a shell-table
                 * entry. Query the kernel after CD (or directory rename). */
                if (prompt && last - first == 3 &&
                    dsh_record_get(in, first) == 'P' &&
                    dsh_record_get(in, first + 1U) == 'W' &&
                    dsh_record_get(in, first + 2U) == 'D') {
                        kword_t cwd[U_PATH_WORDS];

                        if (dsys_getcwd(cwd, U_PATH_WORDS) != 0 ||
                            DSH_RECORD_LEN(cwd) > DSH_S6_MAX_CHARS ||
                            dsh_s6_append_record(out, cwd) != 0)
                                return -1;
                        goto mark_quotes;
                }
                value = dsh_var_get_range(st, in, first, last);
                if (value != 0 && dsh_s6_append_s6(out, value) != 0)
                        return -1;
mark_quotes:
                if (quoted)
                        for (first = begin; first < (int)out->len; ++first)
                                dsh_mask_set(out_quote_mask, first);
        }
        return 0;
}

int
dsh_expand_record(const struct dsh_state *st, const kword_t *in,
    struct dsh_s6 *out, struct dsh_mask *out_quote_mask)
{
        return dsh_expand(st, in, out, out_quote_mask, 0);
}

/* Snapshot the variable scratch before the first expansion lookup.
 * One pass, no lexing, globbing, command execution or heap allocation. */
int
dsh_expand_prompt(const struct dsh_state *st, const struct dsh_s6 *pattern,
    struct dsh_s6 *out)
{
        kword_t record[1U + DSH_S6_MAX_WORDS];

        if (dsh_s6_pack(pattern, record, 1U + DSH_S6_MAX_WORDS) != 0)
                return -1;
        return dsh_expand(st, record, out, 0, 1);
}
