/* Build one fixed-address, immutable overlay with the ordinary compiler.
 * The resident link uses neither of these implementation objects. */
#if DSH_OVERLAY_STAGE == 0
#define DSH_OVERLAY_INIT_ONLY 1
#elif DSH_OVERLAY_STAGE == 1
#define pf63_lex dsh_ovl_lex_v63
#define pf63_parse dsh_ovl_parse_v63
#endif
#include "dsh_overlay_v8.h"

#if DSH_OVERLAY_STAGE == 0
#include "dsh_init.c"
int
dsh_init_entry_v8(void *arg)
{
        struct dsh_overlay_start *r = arg;
        if (r->operation == DSH_OVERLAY_CLASSIFY)
                return dsh_start_classify(r->line, r->plan, r->argc, r->argv);
        if (r->operation == DSH_OVERLAY_APPLY) {
                dsh_start_apply(r->state, r->plan, r->argc, r->argv, r->envp);
                return DSH_OK;
        }
        return DSH_E_ARG;
}
#elif DSH_OVERLAY_STAGE == 1
/* The combined parser is loaded once, not independently for each phase. */
#include "lexer-v63.c"
/* Shared diagnostic clear is part of the old parser's public API.
 * Retain only that small helper, not the old grammar. */
void dsh_parse_diag_clear(struct dsh_parse_diag *d)
{
        if(d) {
                d->code=DSH_OK; d->token=0U; d->expect=DSH_PE_NONE;
        }
}
#include "parser-v63.c"
int
dsh_parse_entry_v8(void *arg)
{
        struct dsh_overlay_parse *r = arg;

        if (r == 0)
                return DSH_OK;       /* Pin the verified final image. */
        if (r->operation == DSH_OVERLAY_LEX)
                return pf63_lex(r->request.lex.line,
                    r->request.lex.capacity,
                    r->request.lex.used, r->request.lex.errpos,
                    r->request.lex.payload, r->request.lex.words);
        if (r->operation == DSH_OVERLAY_PARSE)
                return pf63_parse(r->request.parse.tokens,
                    r->request.parse.count,r->request.parse.body,
                    r->request.parse.words,r->request.parse.capacity,
                    r->request.parse.root,r->request.parse.used,
                    r->request.parse.arg_used,r->request.parse.size,0,
                    r->request.parse.scratch);
        return DSH_E_ARG;
}
#else
#error Select DSH_OVERLAY_STAGE 0 or 1
#endif
