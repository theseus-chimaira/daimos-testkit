/* DSH-specific dispatch on the shared, verified DOVL02 loader.
 * The last image is pinned for the lifetime of the shell. Closing its
 * descriptor before execution preserves the existing pipe/FD budget. */
#include "dsh_overlay_v8.h"
#include "daimos-dsh-parser-entries-20261208-v110.h"
#include "das_overlay_v1.h"
#include "pdp10-sixbit.h"
#ifdef DSH_DYNAMIC_INTERACTIVE
#include "dsh_interactive_overlay_v31.h"
#endif

#ifndef DSH_OVERLAY_WINDOW
#error Set the measured overlay window size
#endif

/* These names are the shared packer ABI, not DAS-specific state. */
kword_t das_overlay_window_v1[DSH_OVERLAY_WINDOW];
extern const kword_t das_overlay_manifest_v1[];
struct dsh_parser_entries_v110 dsh_parser_entries_v110;

static kword_t bundle_path[] = {
        16UL,
        PDP10_SIX6('/','S','Y','S','T','E'),
        PDP10_SIX6('M','/','D','S','H','O'),
        PDP10_SIX6('V','L','0','2',' ',' ')
};

/* OPEN can return an unused standard-stream slot. Move the descriptor
 * above those slots without changing the caller's original streams.
 * The temporary copies share the same open-file cursor. */
int
dsh_overlay_reserve_streams(struct das_overlay_v1 *s)
{
        int copies[3];
        unsigned int n;
        int fd;

        n = 0U;
        while (s->fd < 3) {
                fd = dsys_dup(s->fd);
                if (fd < 0)
                        break;
                copies[n++] = s->fd;
                s->fd = fd;
        }
        while (n != 0U)
                (void)dsys_close(copies[--n]);
        return s->fd >= 3 ? 0 : -1;
}

int
dsh_start_prepare(struct dsh_state *st, struct dsh_line *line,
    struct dsh_start_plan *plan, int argc, kword_t **argv, kword_t **envp)
{
        struct das_overlay_v1 loader = DAS_OVERLAY_INIT_V1;
        struct dsh_overlay_start request;
        struct dsh_parser_entries_v110 entries;
        int rc;

        request.operation = DSH_OVERLAY_CLASSIFY;
        request.state = st;
        request.line = line;
        request.plan = plan;
        request.argc = argc;
        request.argv = argv;
        request.envp = envp;
#ifdef DAS_OVL_CHAIN_V32
        if (das_overlay_open_chain_v32(&loader, bundle_path,
            das_overlay_manifest_v1, das_overlay_window_v1,
            DSH_OVERLAY_WINDOW,
            (unsigned int)(dsh_interactive_manifest_v31[3] & 0777777UL)) != 0)
                goto fail;
#else
        if (das_overlay_open_v1(&loader, bundle_path,
            das_overlay_manifest_v1, das_overlay_window_v1,
            DSH_OVERLAY_WINDOW) != 0)
                goto fail;
#endif
        if (dsh_overlay_reserve_streams(&loader) != 0 ||
            das_overlay_call_v1(&loader, 0U, &request, &rc) != 0)
                goto close_fail;
        if (rc != DSH_OK) {
                (void)das_overlay_close_v1(&loader);
                return rc;
        }
        request.operation = DSH_OVERLAY_APPLY;
        if (das_overlay_call_v1(&loader, 0U, &request, &rc) != 0 ||
            rc != DSH_OK)
                goto close_fail;
        if (das_overlay_call_v1(&loader, 1U, &entries, &rc) != 0 ||
            rc != DSH_OK)
                goto close_fail;
#ifdef DAS_OVL_CHAIN_V32
        if ((plan->login || plan->interactive) &&
            dsh_interactive_load_v31(&loader) != 0)
                goto close_fail;
#endif
        if (das_overlay_close_v1(&loader) != 0)
                goto fail;
        /* No later replacement is possible: the parser is now immutable
         * resident code, verified by the loader, with no open bundle fd. */
#if defined(DSH_DYNAMIC_INTERACTIVE) && !defined(DAS_OVL_CHAIN_V32)
        if ((plan->login || plan->interactive) &&
            dsh_interactive_load_v31() != 0)
                goto fail;
#endif
        dsh_parser_entries_v110 = entries;
        return DSH_OK;

close_fail:
        (void)das_overlay_close_v1(&loader);
fail:
        (void)u_puts(2, "DSH: OVERLAY");
        (void)u_crlf(2);
        return DSH_ERROR;
}
