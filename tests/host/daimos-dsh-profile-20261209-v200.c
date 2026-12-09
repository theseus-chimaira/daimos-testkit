/* Exercise the actual profile gates and V140 snapshot encoder. */
#include <assert.h>
#include <stdio.h>
#include <string.h>
#include "dsh_exec.c"
#include "dsh_interactive.h"

static unsigned int lookups;
static char prompt_text[8];
int u_puts(int fd, const char *s)
{
        assert(fd == 1 && strlen(s) < sizeof(prompt_text));
        strcpy(prompt_text, s);
        return 0;
}
int dsh_var_at(const struct dsh_state *st, unsigned int slot,
    struct dsh_s6 *name, struct dsh_s6 *value)
{
        (void)st;
        ++lookups;
        if (slot != 0U) return 0;
        assert(!dsh_s6_from_text(name, "X"));
        assert(!dsh_s6_from_text(value, "VALUE"));
        return 2;
}
static unsigned int snapshot(struct dsh_state *st, int id,
    kword_t **argv, unsigned int sections)
{
        kword_t words[192];
        struct dsh_pipe_writer w;
        unsigned int count;
        assert(dsh_snapshot_sections_v195(id) == sections);
        lookups = 0;
        w.block = 0; w.base = 14U; w.count = 0U; w.limit = 192U;
        assert(!dsh_pipe_snapshot(&w, st, 1U, argv, sections, 0, 0U));
        count = w.count;
        assert(lookups == ((sections & DSH_SNAP_VAR) ? DSH_MAX_VARS : 0U));
        w.block = words; w.count = 0U;
        assert(!dsh_pipe_snapshot(&w, st, 1U, argv, sections, 0, 0U));
        assert(w.count == count && words[15] == DSH_PIPE_MAGIC);
        return count;
}
static int lex(const char *text)
{
        struct dsh_line line;
        kword_t data[DSH_LEX_MAX_TOKENS * 16U];
        unsigned int i, n, words;
        dsh_line_clear(&line);
        for (i = 0U; text[i]; ++i)
                line.words[i/6U] |= (kword_t)(text[i]-040) << (30U-6U*(i%6U));
        line.len = i;
        return dsh_lex_flat_v198(&line, DSH_LEX_MAX_TOKENS, &n, 0, data, &words);
}
int main(void)
{
        struct dsh_state st = {0};
        kword_t alias[DSH_ALIAS_PAIR_WORDS];
        struct dsh_s6 alias_name={0},alias_value={0};
        kword_t body[5];
        struct dsh_s6 pos, command, fname;
        kword_t *argv[1];
        unsigned int all, empty;
        assert(!dsh_s6_from_text(&st.identity, "DSH"));
        assert(!dsh_s6_from_text(&pos, "P"));
        assert(!dsh_s6_from_text(&command, "SET"));
        assert(!dsh_s6_from_text(&alias_name, "A"));
        assert(!dsh_s6_from_text(&alias_value, "B"));
        assert(!dsh_s6_from_text(&fname, "F"));
        dsh_alias_store_v200(alias,&alias_name,&alias_value);
        assert(alias[0]==1UL && dsh_alias_value_v200(alias)==alias+2U);
        assert(dsh_s6_equal_record(&alias_name,alias));
        assert(dsh_s6_equal_record(&alias_value,alias+2U));
        st.args = &pos; st.argc = 1U; st.aliases[0] = alias;
        argv[0] = (kword_t *)&command;
        assert(dsh_record_copy(argv[0], body) == 2U);
        body[0] |= (kword_t)DSH_T_WORD<<DSH_RECORD_TYPE_SHIFT;
        body[2] = DSH_N_SIMPLE | (3UL<<5U) | (1UL<<15U) | (1UL<<20U);
        assert(!pf62_validate(body, 3U));
        assert(dsh_record_copy((const kword_t *)&fname, body+3U) == 2U);
        dsh_functions[0].name = body+3U;
        all = snapshot(&st, DSH_BI_NONE, argv, DSH_SNAP_ALL);
        assert(snapshot(&st, DSH_BI_SOURCE, argv, DSH_SNAP_ALL) == all);
        assert(snapshot(&st, DSH_BI_TRAP, argv, DSH_SNAP_ALL) == all);
        assert(snapshot(&st, DSH_BI_EXEC, argv, DSH_SNAP_ALL) == all);
        assert(snapshot(&st, DSH_BI_WHENCE, argv, DSH_SNAP_ALL) == all);
#if DSH_MINIMAL_PROFILE
        empty = snapshot(&st, DSH_BI_CD, argv, 0U);
        assert(snapshot(&st, DSH_BI_UMASK, argv, 0U) == empty);
        assert(snapshot(&st, DSH_BI_EXIT, argv, 0U) == empty);
        assert(snapshot(&st, DSH_BI_SET, argv, DSH_SNAP_VAR) == empty+5U);
        assert(snapshot(&st, DSH_BI_READ, argv, DSH_SNAP_VAR) == empty+5U);
        assert(snapshot(&st, DSH_BI_UNSET, argv, DSH_SNAP_VAR) == empty+5U);
        assert(snapshot(&st, DSH_BI_EXPORT, argv, DSH_SNAP_VAR) == empty+5U);
        assert(snapshot(&st, DSH_BI_SHIFT, argv, DSH_SNAP_POS) == empty+2U);
        assert(snapshot(&st, DSH_BI_GETOPTS, argv, DSH_SNAP_VAR|DSH_SNAP_POS) == empty+7U);
        assert(snapshot(&st, DSH_BI_ALIAS, argv, DSH_SNAP_ALIAS) == empty+4U);
        assert(snapshot(&st, DSH_BI_UNALIAS, argv, DSH_SNAP_ALIAS) == empty+4U);
        assert(all == empty+17U);
        assert(lex("CAT << ENDH") == DSH_E_SYNTAX);
        dsh_put_prompt(&st, 0U); assert(!strcmp(prompt_text, "# "));
        dsh_put_prompt(&st, 1U); assert(!strcmp(prompt_text, "> "));
#else
        empty = all;
        assert(snapshot(&st, DSH_BI_CD, argv, DSH_SNAP_ALL) == empty);
        assert(snapshot(&st, DSH_BI_SET, argv, DSH_SNAP_ALL) == empty);
        assert(snapshot(&st, DSH_BI_GETOPTS, argv, DSH_SNAP_ALL) == empty);
        assert(!lex("CAT << ENDH"));
#endif
        assert(!lex("CAT < FILE ! SORT &"));
        assert(!lex("ECHO '<<'"));
        printf("DSH profile %d: snapshot %u/%u words PASS\n", DSH_MINIMAL_PROFILE, empty, all);
        return 0;
}
