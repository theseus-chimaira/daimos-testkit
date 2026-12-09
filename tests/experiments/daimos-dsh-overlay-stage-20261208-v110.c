/* Build one fixed-address, immutable overlay with the ordinary compiler.
 * The resident link uses neither of these implementation objects. */
#if DSH_OVERLAY_STAGE == 0
#define DSH_OVERLAY_INIT_ONLY 1
#elif DSH_OVERLAY_STAGE == 1
#define pf63_lex dsh_ovl_lex_v63
#define pf63_parse dsh_ovl_parse_v63
#endif
#include "dsh_overlay_v8.h"
#include "daimos-dsh-parser-entries-20261208-v110.h"

#if DSH_OVERLAY_STAGE == 0
#include "dsh_init.c"
#ifdef DSH_DYNAMIC_INTERACTIVE
extern const kword_t dsh_interactive_manifest_v31[];
static int
dsh_interactive_reserve_v31(void)
{
        kword_t base, capacity;

        base = dsh_interactive_manifest_v31[2] >> 18U;
        capacity = dsh_interactive_manifest_v31[2] & 0777777UL;
        if (base < 020U || base >= 040000U || !capacity ||
            capacity > 040000U - base || (base & 01777UL) ||
            dsys_brk(0UL) != base)
                return -1;
        return dsys_brk(base + capacity) == base + capacity ? 0 : -1;
}

#endif
int
dsh_init_entry_v8(void *arg)
{
        struct dsh_overlay_start *r = arg;
        if (r->operation == DSH_OVERLAY_CLASSIFY)
                return dsh_start_classify(r->line, r->plan, r->argc, r->argv);
        if (r->operation == DSH_OVERLAY_APPLY) {
#ifdef DSH_DYNAMIC_INTERACTIVE
                /* Reserve before environment import, as in V108.
                 * This one-shot code is overwritten by the parser. */
                if ((r->plan->login || r->plan->interactive) &&
                    dsh_interactive_reserve_v31() != 0)
                        return DSH_ERROR;
#endif
                dsh_start_apply(r->state, r->plan, r->argc, r->argv, r->envp);
                return DSH_OK;
        }
        return DSH_E_ARG;
}
#elif DSH_OVERLAY_STAGE == 1
/* The combined parser is loaded once, not independently for each phase. */
#include "lexer-v63.c"
#include "parser-v63.c"
int
dsh_parse_entry_v8(void *arg)
{
        struct dsh_parser_entries_v110 *entries = arg;
        if (!entries)
                return DSH_E_ARG;
        /* Loader has verified this image and will not replace it.
         * The caller publishes these typed entries after close. */
        entries->lex = pf63_lex;
        entries->parse = pf63_parse;
        return DSH_OK;
}
#else
#error Select DSH_OVERLAY_STAGE 0 or 1
#endif
