/* Validate the exact bounded shape before the executor can see it.
 * Each child returns a contiguous interval. Adjacent intervals in
 * grammar allocation order prove disjointness without a bitmap.
 * The node budget is consumed on entry, including failed/cyclic trees.
 */
#include "daimos-dsh-ir-wire-20261207-v59.h"
#include "dsh_lex.h"

struct ir59_check {
        const kword_t *body;
        unsigned int words, nodes, records;
};

static int
ir59_node(struct ir59_check *c, unsigned int pc,
    unsigned int arm, unsigned int *lo, unsigned int *hi)
{
        kword_t h;
        unsigned int type, argc, flags, children, shift;
        unsigned int i, pos, len, child, low, high, start, end, early;
        const kword_t *r;

        if (pc == 0U || pc >= c->words ||
            c->nodes >= DSH_PARSE_MAX_NODES)
                return -1;
        ++c->nodes;
        h = c->body[pc];
        type = IR57_TYPE(h);
        argc = type == DSH_N_IF ? 0U : IR57_ARGC(h);
        flags = type == DSH_N_SIMPLE ? IR57_FLAGS(h) : 0U;
        children = 0U;
        early = 0U;
        if (argc > DSH_MAX_ARGS ||
            ((type == DSH_N_CASE_ARM) != (arm != 0U)))
                return -1;
        switch (type) {
        case DSH_N_EMPTY:
                if (argc) return -1;
                break;
        case DSH_N_SIMPLE:
                if (!argc || (flags & ~(017U|(037U<<DSH_SUBST_SHIFT))) ||
                    ((flags & DSH_REDIR_APPEND) && !(flags & DSH_REDIR_OUT)) ||
                    ((flags & DSH_SUBST_ARG) ?
                     DSH_SUBST_INDEX(flags) >= argc : DSH_SUBST_INDEX(flags) != 0U) ||
                    (h >> 23U))
                        return -1;
                argc += (flags & DSH_REDIR_IN) != 0U;
                argc += (flags & DSH_REDIR_OUT) != 0U;
                break;
        case DSH_N_IF:
                children = 3U;
                if (h >> 35U) return -1;
                break;
        case DSH_N_LIST: case DSH_N_AND: case DSH_N_OR:
        case DSH_N_PIPE: case DSH_N_WHILE: case DSH_N_UNTIL:
                if (argc) return -1;
                children = 2U;
                break;
        case DSH_N_NOT: case DSH_N_BG: case DSH_N_GROUP:
                if (argc) return -1;
                children = 1U;
                break;
        case DSH_N_FOR: case DSH_N_DEF: case DSH_N_CASE: case DSH_N_CASE_ARM:
                if (!argc || ((type == DSH_N_DEF || type == DSH_N_CASE) && argc != 1U))
                        return -1;
                early = 1U;
                children = type == DSH_N_CASE_ARM ? 2U : 1U;
                break;
        default: return -1;
        }
        if (type != DSH_N_SIMPLE && type != DSH_N_IF &&
            (h >> (10U+10U*children)))
                return -1;
        pos = pc+1U;
        for (i=0U; i<argc; ++i) {
                if (pos >= c->words || c->records >= DSH_SCRIPT_MAX_TOKENS)
                        return -1;
                r = c->body+pos;
                if (DSH_RECORD_LEN(r) > DSH_S6_MAX_CHARS ||
                    DSH_RECORD_TYPE(r) != DSH_T_WORD ||
                    (r[0] >> DSH_RECORD_MASK_SHIFT) > 017UL)
                        return -1;
                if ((flags & DSH_SUBST_ARG) && i == DSH_SUBST_INDEX(flags) &&
                    (DSH_RECORD_QUOTED(r) ||
                     (r[0] >> DSH_RECORD_MASK_SHIFT) != 0UL))
                        return -1;
                len = dsh_record_words(r);
                if (len > c->words-pos)
                        return -1;
                ++c->records;
                pos += len;
        }
        start = pc;
        end = pos;
        for (i=0U; i<children; ++i) {
                shift=(type==DSH_N_IF?5U:10U)+10U*i;
                child=IR57_CHILD(c->body,pc,shift);
                if (child == DSH_NONE) {
                        if ((type==DSH_N_IF && i==2U) ||
                            (type==DSH_N_CASE_ARM && i==1U))
                                continue;
                        return -1;
                }
                if (ir59_node(c,child,type==DSH_N_CASE ||
                    (type==DSH_N_CASE_ARM && i==1U),&low,&high))
                        return -1;
                if (early) {
                        if (low != end) return -1;
                        end = high;
                } else {
                        if (i==0U) {
                                start=low;
                                end=high;
                        } else {
                                if (low != end) return -1;
                                end=high;
                        }
                }
        }
        if (!early && children) {
                if (end != pc) return -1;
                end = pos;
        }
        *lo=start;
        *hi=end;
        return 0;
}

int
ir59_validate(const kword_t *body,unsigned int words,unsigned int root,
    unsigned int *nodes)
{
        struct ir59_check c;
        unsigned int lo,hi;
        if (!body || words < 2U || words > IR59_MAX_WORDS ||
            body[0] != (kword_t)words)
                return -1;
        c.body=body;
        c.words=words;
        c.nodes=c.records=0U;
        if (ir59_node(&c,root,0U,&lo,&hi) || lo!=1U || hi!=words)
                return -1;
        if (nodes) *nodes=c.nodes;
        return 0;
}
