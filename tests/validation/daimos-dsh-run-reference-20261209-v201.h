/* Append a plain counted record. Both ordinary commands and private
 * DSH workers use the same argument representation. */
static int
ref_append_record(kword_t *block, unsigned int limit, unsigned int *used,
    const kword_t *record)
{
        unsigned int n;

        /* Records are already validated, plain counted SIXBIT values;
         * the shared native copy uses BLT rather than a C word loop. */
        n = dsh_record_words(record);
        if (*used + n > DSH_RUN_WORDS)
                return -1;
        if (*used + n <= limit)
                (void)dsh_record_copy(record, block + *used);
        *used += n;
        return 0;
}

/* A normal pathname is already a bounded SIXBIT value. Pack it directly
 * into RUN, avoiding a second pathname buffer on the caller's stack. */
static int
ref_append_path(kword_t *block, unsigned int limit, unsigned int *used,
    const struct dsh_s6 *path)
{
        unsigned int n;

        n = 1U + (unsigned int)(((int)path->len + 5) / 6);
        if (*used + n > DSH_RUN_WORDS)
                return -1;
        if (*used + n <= limit && dsh_s6_pack(path, block + *used, n) != 0)
                return -1;
        *used += n;
        return 0;
}

/* Append NAME=VALUE directly from the compact variable payload. The
 * packed value is shifted into the name's final word; zero padding is
 * canonical in dsh_var_pdp6.s. Do not shift by a full machine word. */
static int
ref_append_env_record(kword_t *block, unsigned int limit, unsigned int *used,
    const struct dsh_var *var)
{
        unsigned int nl, vl, nw, vw, words, i, pos, shift;
        kword_t *dst;
        const kword_t *src;

        nl = (unsigned int)((var->meta >> DSH_VAR_NAME_SHIFT) &
            DSH_VAR_LENGTH_MASK);
        vl = (unsigned int)((var->meta >> DSH_VAR_VALUE_SHIFT) &
            DSH_VAR_LENGTH_MASK);
        if (nl > DSH_S6_MAX_CHARS || vl > DSH_S6_MAX_CHARS ||
            nl + 1U + vl > SYS_RUN_ARG_MAX_CHARS ||
            nl + 1U + vl > (U_ARG_WORDS - 1U) * 6U || DSH_VAR_PAYLOAD(var) == 0)
                return -1;
        /* The validated lengths fit signed int; no full-word unsigned
         * division is needed for these nonnegative word counts. */
        words = (unsigned int)(((int)nl + (int)vl + 6) / 6);
        if (*used + 1U + words > DSH_RUN_WORDS)
                return -1;
        if (*used + 1U + words > limit) {
                *used += 1U + words;
                return 0;
        }
        dst = block + *used + 1U;
        src = DSH_VAR_PAYLOAD(var);
        nw = (unsigned int)(((int)nl + 5) / 6);
        vw = (unsigned int)(((int)vl + 5) / 6);
        for (i = 0U; i < nw; ++i)
                dst[i] = src[i];
        for (; i < words; ++i)
                dst[i] = 0;
        dst[nl / 6U] |= (kword_t)('=' - 040) << (30U - 6U * (nl % 6U));
        src += nw;
        pos = (unsigned int)(((int)nl + 1) / 6);
        shift = 6U * (unsigned int)(((int)nl + 1) % 6);
        for (i = 0U; i < vw; ++i) {
                dst[pos] |= src[i] >> shift;
                ++pos;
                if (shift != 0U && pos < words)
                        dst[pos] |= (src[i] << (36U - shift)) & 0777777777777UL;
        }
        block[*used] = nl + 1U + vl;
        *used += 1U + words;
        return 0;
}

static int
ref_build_run(kword_t *block, unsigned int limit, struct dsh_state *st, const struct dsh_s6 *path,
    unsigned int argc, kword_t **counted, int infd, int outfd,
    unsigned int fdmask, unsigned int pgrp_mode, unsigned int pgrp)
{
        struct sys_run_v2 *run;
        unsigned int used;
        unsigned int envc;
        unsigned int i;

        used = pgrp_mode == DSH_REPLACE ? SYS_EXEC_V1_FIXED_WORDS :
            SYS_RUN_V2_FIXED_WORDS;
        if (ref_append_path(block, limit, &used, path) != 0)
                return -1;
        for (i = 0U; i < argc; ++i)
                if (ref_append_record(block, limit, &used, counted[i]) != 0)
                        return -1;
        envc = 0U;
        for (i = 0U; i < DSH_MAX_VARS; ++i) {
                if ((st->vars[i].meta & DSH_VAR_EXPORTED) == 0UL)
                        continue;
                if (ref_append_env_record(block, limit, &used,
                    &st->vars[i]) != 0)
                        return -1;
                ++envc;
        }
        /* Both launch ABIs use the same counted path/argv/env stream.
         * EXEC needs neither a process-group request nor fd mappings. */
        if (pgrp_mode == DSH_REPLACE) {
                if (used <= limit) {
                        block[0] = SYS_RUN_HEADER(SYS_EXEC_VERSION_2, used);
                        block[1] = SYS_EXEC_V2_ARGC(argc, dsh_owned_fds & SYS_EXEC_V2_FD_MASK);
                        block[2] = envc;
                }
                return (int)used;
        }
        /* Count and fill from one presence snapshot. Omitted maps leave
         * the corresponding child standard descriptor absent. */
        i = (fdmask & 1U) + ((fdmask >> 1U) & 1U) + (fdmask >> 2U);
        if (used + (unsigned int)i > DSH_RUN_WORDS)
                return -1;
        if (used + (unsigned int)i > limit)
                return (int)(used + (unsigned int)i);
        if (fdmask & 1U)
                block[used++] = SYS_RUN_FD_MAP(0U, (unsigned int)infd);
        if (fdmask & 2U)
                block[used++] = SYS_RUN_FD_MAP(1U, (unsigned int)outfd);
        if (fdmask & 4U)
                block[used++] = SYS_RUN_FD_MAP(2U, 2U);
        run = (struct sys_run_v2 *)block;
        run->version_words = SYS_RUN_HEADER(SYS_RUN_VERSION_2, used);
        run->flags = pgrp_mode;
        run->pgrp = (kword_t)pgrp;
        run->fdmap_count = (unsigned int)i;
        run->argc = argc;
        run->envc = envc;
        return (int)used;
}


