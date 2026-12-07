/* Private transitional experiment, included in the existing executor.
 * Trusted, freshly lowered trees only. No public binary input.
 * Unsupported trees remain wholly on the old path in the experiment.
 * Never retain this dual representation as a production architecture. */
static int ir56_exec(struct dsh_state *st, const kword_t *body,
    unsigned int pc);

static int
ir56_simple(struct dsh_state *st, const kword_t *p)
{
        struct dsh_node n;
        dsh_record args[DSH_MAX_ARGS];
        unsigned int i, flags;
        kword_t h = *p++;

        n.type = DSH_N_SIMPLE;
        n.argc = IR55_ARGC(h);
        flags = IR55_FLAGS(h);
        n.child[DSH_NODE_FLAGS] = flags;
        n.args = args;
        for (i = 0U; i < n.argc; ++i) {
                args[i] = (kword_t *)p;
                p += dsh_record_words(p);
        }
        n.redir[0] = n.redir[1] = 0;
        for (i = 0U; i < 2U; ++i)
                if (flags & (1U << i)) {
                        n.redir[i] = (kword_t *)p;
                        p += dsh_record_words(p);
                }
        return dsh_exec_simple_node(st, &n, 0, 1, 0,
            SYS_RUN_PGRP_INHERIT, 0U, 0);
}

static int
ir56_for(struct dsh_state *st, const kword_t *body, unsigned int pc)
{
        struct dsh_s6 name, value;
        const kword_t *p;
        unsigned int argc, child, i;
        int status = 0;

        argc = IR55_ARGC(body[pc]);
        child = IR55_OFF(body[pc], 10U);
        p = body + pc + 1U;
        (void)dsh_s6_from_counted(&name, p);
        p += dsh_record_words(p);
        for (i = 1U; i < argc; ++i) {
                if (dsh_expand_record(st, p, &value, 0) != 0 ||
                    dsh_var_set(st, &name, &value, 0) != 0)
                        return DSH_ERROR;
                p += dsh_record_words(p);
                status = ir56_exec(st, body, child);
                if (st->exit_requested || st->return_requested)
                        return status;
        }
        return status;
}

/* Return a body offset (zero means no matching arm). The pattern
 * scratch is dead before executing the selected body, as in V54. */
static int
ir56_case(struct dsh_state *st, const kword_t *body, unsigned int pc)
{
        struct dsh_s6 value, pattern;
        struct dsh_mask quote;
        const kword_t *p;
        unsigned int arm, i, argc;

        if (dsh_expand_record(st, body + pc + 1U, &value, 0) != 0)
                return -1;
        arm = IR55_OFF(body[pc], 10U);
        while (arm != 0U) {
                if (IR55_TYPE(body[arm]) != DSH_N_CASE_ARM)
                        return -1;
                argc = IR55_ARGC(body[arm]);
                p = body + arm + 1U;
                for (i = 0U; i < argc; ++i) {
                        if (dsh_expand_record(st, p, &pattern, &quote) != 0)
                                return -1;
                        if (dsh_wild_match(&value, &pattern, &quote))
                                return (int)IR55_OFF(body[arm], 10U);
                        p += dsh_record_words(p);
                }
                arm = IR55_OFF(body[arm], 20U);
        }
        return 0;
}

static int
ir56_loop(struct dsh_state *st, const kword_t *body,
    unsigned int pc, int until)
{
        unsigned int left = IR55_OFF(body[pc], 10U);
        unsigned int right = IR55_OFF(body[pc], 20U);
        int cond, status = 0;

        for (;;) {
                cond = ir56_exec(st, body, left);
                if ((!until && cond != 0) || (until && cond == 0))
                        return status;
                status = ir56_exec(st, body, right);
                if (st->exit_requested || st->return_requested)
                        return status;
        }
}

static int
ir56_raw(struct dsh_state *st, const kword_t *body, unsigned int pc)
{
        unsigned int type;
        kword_t h;
        int status;

        for (;;) {
                h = body[pc];
                type = IR55_TYPE(h);
                switch (type) {
                case DSH_N_EMPTY: return 0;
                case DSH_N_SIMPLE: return ir56_simple(st, body + pc);
                case DSH_N_LIST: case DSH_N_AND: case DSH_N_OR: case DSH_N_IF:
                        status = ir56_exec(st, body,
                            IR55_OFF(h, type == DSH_N_IF ? 5U : 10U));
                        if (st->exit_requested || st->return_requested)
                                return status;
                        if ((type == DSH_N_AND && status != 0) ||
                            (type == DSH_N_OR && status == 0))
                                return status;
                        if (type == DSH_N_IF) {
                                pc = IR55_OFF(h, status == 0 ? 15U : 25U);
                                if (pc == 0U)
                                        return 0;
                        } else
                                pc = IR55_OFF(h, 20U);
                        break;
                case DSH_N_NOT:
                        return ir56_exec(st, body, IR55_OFF(h, 10U)) == 0 ? 1 : 0;
                case DSH_N_FOR: return ir56_for(st, body, pc);
                case DSH_N_WHILE: case DSH_N_UNTIL:
                        return ir56_loop(st, body, pc, type == DSH_N_UNTIL);
                case DSH_N_CASE:
                        status = ir56_case(st, body, pc);
                        if (status <= 0)
                                return status < 0 ? DSH_ERROR : 0;
                        pc = (unsigned int)status;
                        break;
                case DSH_N_GROUP:
                        pc = IR55_OFF(h, 10U);
                        break;
                default:
                        return DSH_ERROR;
                }
        }
}

static int
ir56_exec(struct dsh_state *st, const kword_t *body, unsigned int pc)
{
        int rc = ir56_raw(st, body, pc);
        st->status = (unsigned int)rc;
        return rc;
}

/* Deliberate experiment boundary. A tree containing any unimplemented
 * operation is not lowered. Calls to stored functions are supported
 * through the existing simple-command executor, using old storage. */
static int
ir56_supported(const struct dsh_node *nodes, unsigned int used)
{
        unsigned int i;
        for (i = 0U; i < used; ++i)
                switch (nodes[i].type) {
                case DSH_N_PIPE: case DSH_N_BG: case DSH_N_DEF: case DSH_N_SUBST:
                        return 0;
                }
        return 1;
}
