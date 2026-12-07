/* Feasibility model: lower the existing AST without modifying the
 * production shell, and validate bounded position-independent bodies.
 * No execution, worker protocol, or native ABI is asserted here. */
#include "daimos-dsh-ir-20261207-v55.h"
#include "dsh_lex.h"

struct ir55_writer {
        const struct dsh_node *nodes;
        kword_t *out;
        unsigned int used, cap, pos, seen;
};

static int
ir55_record_size(kword_t header)
{
        unsigned int len, flags, n;
        len = (unsigned int)(header & 0777777UL);
        flags = (unsigned int)(header >> DSH_RECORD_MASK_SHIFT);
        if (len > DSH_S6_MAX_CHARS || flags > 017U ||
            ((header >> DSH_RECORD_TYPE_SHIFT) & DSH_T_TYPE_MASK) != DSH_T_WORD)
                return -1;
        n = 1U + ((len + 5U) / 6U);
        while (flags) {
                n += flags & 1U;
                flags >>= 1U;
        }
        return (int)n;
}

/* Return the number of child slots, including optional absent links.
 * Argument and flag constraints are shared by writer and reader. */
static int
ir55_shape(unsigned int type, unsigned int argc, unsigned int flags)
{
        if (argc > DSH_PARSE_MAX_WORDS)
                return -1;
        switch (type) {
        case DSH_N_SIMPLE:
                if ((flags & ~(017U | (037U << DSH_SUBST_SHIFT))) ||
                    ((flags & DSH_REDIR_APPEND) && !(flags & DSH_REDIR_OUT)) ||
                    ((flags & DSH_SUBST_ARG) ?
                     DSH_SUBST_INDEX(flags) >= argc :
                     DSH_SUBST_INDEX(flags) != 0U))
                        return -1;
                return 0;
        case DSH_N_EMPTY: return argc == 0U ? 0 : -1;
        case DSH_N_LIST: case DSH_N_AND: case DSH_N_OR:
        case DSH_N_PIPE: case DSH_N_WHILE: case DSH_N_UNTIL:
                return argc == 0U ? 2 : -1;
        case DSH_N_NOT: case DSH_N_BG: case DSH_N_GROUP:
                return argc == 0U ? 1 : -1;
        case DSH_N_IF: return argc == 0U ? 3 : -1;
        case DSH_N_FOR: return argc >= 1U ? 1 : -1;
        case DSH_N_DEF: case DSH_N_CASE: return argc == 1U ? 1 : -1;
        case DSH_N_CASE_ARM: return argc >= 1U ? 2 : -1;
        default: return -1;
        }
}

static int
ir55_optional(unsigned int type, unsigned int i)
{
        return (type == DSH_N_IF && i == 2U) ||
            (type == DSH_N_CASE_ARM && i == 1U);
}

static int
ir55_put_record(struct ir55_writer *w, const kword_t *r)
{
        int n;
        if (!r || (n = ir55_record_size(r[0])) < 0 ||
            (unsigned int)n > w->cap - w->pos)
                return -1;
        if (w->out)
                (void)dsh_record_copy(r, w->out + w->pos);
        w->pos += (unsigned int)n;
        return 0;
}

static int
ir55_node(struct ir55_writer *w, unsigned int idx)
{
        const struct dsh_node *n;
        unsigned int here, type, i, flags, off, shift;
        kword_t header;
        int children;
        if (idx >= w->used || (w->seen & (1U << idx)) ||
            w->pos >= w->cap)
                return -1;
        w->seen |= 1U << idx;
        n = &w->nodes[idx];
        type = (unsigned int)n->type;
        flags = type == DSH_N_SIMPLE ? n->child[DSH_NODE_FLAGS] : 0U;
        children = ir55_shape(type,n->argc,flags);
        if (children < 0)
                return -1;
        here = w->pos++;
        header = type | ((kword_t)n->argc << 5U);
        for (i = 0U; i < n->argc; ++i)
                if (ir55_put_record(w,n->args[i]))
                        return -1;
        if (type == DSH_N_SIMPLE) {
                header |= (kword_t)flags << 10U;
                for (i = 0U; i < 2U; ++i)
                        if ((flags & (1U << i)) &&
                            ir55_put_record(w,n->redir[i]))
                                return -1;
        }
        for (i = 0U; i < (unsigned int)children; ++i) {
                if (n->child[i] == DSH_NONE) {
                        if (!ir55_optional(type,i))
                                return -1;
                        continue;
                }
                off = w->pos;
                shift = (type == DSH_N_IF ? 5U : 10U) + 10U*i;
                header |= (kword_t)off << shift;
                if (ir55_node(w,n->child[i]))
                        return -1;
        }
        if (w->out)
                w->out[here] = header;
        return 0;
}

int
ir55_encode(const struct dsh_node *nodes, unsigned int used,
    unsigned int root, kword_t *out, unsigned int cap)
{
        struct ir55_writer w;
        if (!nodes || !used || used > DSH_PARSE_MAX_NODES ||
            cap < 2U || cap > IR55_MAX_WORDS)
                return -1;
        w.nodes=nodes; w.out=out; w.used=used; w.cap=cap;
        w.pos=1U; w.seen=0U;
        if (ir55_node(&w,root))
                return -1;
        if (out)
                out[0]=w.pos;
        return (int)w.pos;
}

struct ir55_reader {
        const kword_t *body;
        unsigned int words, pos, nodes, records;
};

static int
ir55_skip_record(struct ir55_reader *r)
{
        int n;
        if (r->pos >= r->words || r->records >= DSH_SCRIPT_MAX_TOKENS)
                return -1;
        n=ir55_record_size(r->body[r->pos]);
        if (n < 0 || (unsigned int)n > r->words-r->pos)
                return -1;
        ++r->records;
        r->pos += (unsigned int)n;
        return 0;
}

/* Validate all child offsets against the unique next preorder position.
 * This rejects backwards links, cycles, overlaps, gaps, and trailing data
 * without building a separate index array. This is format validation,
 * not full language or worker authorization validation. */
static int
ir55_check_node(struct ir55_reader *r)
{
        kword_t h;
        unsigned int type, argc, flags, i, off, shift;
        int children;
        if (r->pos >= r->words || r->nodes >= DSH_PARSE_MAX_NODES)
                return -1;
        ++r->nodes;
        h=r->body[r->pos++];
        type=IR55_TYPE(h);
        argc=type == DSH_N_IF ? 0U : IR55_ARGC(h);
        flags=type == DSH_N_SIMPLE ? IR55_FLAGS(h) : 0U;
        children=ir55_shape(type,argc,flags);
        if (children < 0)
                return -1;
        if (type == DSH_N_SIMPLE) {
                if ((h >> 23U) != 0UL)
                        return -1;
                argc += (flags & DSH_REDIR_IN) != 0U;
                argc += (flags & DSH_REDIR_OUT) != 0U;
        } else if (type == DSH_N_IF) {
                if ((h >> 35U) != 0UL)
                        return -1;
        } else if ((h >> (10U+10U*(unsigned int)children)) != 0UL)
                return -1;
        for (i=0U; i<argc; ++i)
                if (ir55_skip_record(r))
                        return -1;
        for (i=0U; i<(unsigned int)children; ++i) {
                shift=(type == DSH_N_IF ? 5U : 10U)+10U*i;
                off=IR55_OFF(h,shift);
                if (!off) {
                        if (!ir55_optional(type,i))
                                return -1;
                        continue;
                }
                if (off != r->pos || ir55_check_node(r))
                        return -1;
        }
        return 0;
}

int
ir55_validate(const kword_t *body, unsigned int words)
{
        struct ir55_reader r;
        if (!body || words < 2U || words > IR55_MAX_WORDS ||
            body[0] != (kword_t)words)
                return -1;
        r.body=body; r.words=words; r.pos=1U; r.nodes=0U; r.records=0U;
        return ir55_check_node(&r) || r.pos != words ? -1 : 0;
}
