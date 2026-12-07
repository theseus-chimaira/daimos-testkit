#include "daimos-dsh-flat-arena-20261207-v63.h"
#include "dsh_lex.h"
/* Stop sets use the shared keyword ordinals; bit zero is reserved for
 * the nonword closing parenthesis. */
#define DSH_STOP_RPAREN 1U
#define DSH_STOP_THEN  (1U << DSH_K_THEN)
#define DSH_STOP_ELSE  (1U << DSH_K_ELSE)
#define DSH_STOP_FI    (1U << DSH_K_FI)
#define DSH_STOP_DO    (1U << DSH_K_DO)
#define DSH_STOP_DONE  (1U << DSH_K_DONE)
#define DSH_STOP_END   (1U << DSH_K_END)
#define DSH_STOP_ESAC  (1U << DSH_K_ESAC)
#define DSH_STOP_WHEN  (1U << DSH_K_WHEN)

struct dsh_parser {
        const kword_t *cursor;
        kword_t *scratch;
        unsigned int ntokens;
        unsigned int remaining;
        kword_t *body;
        int capacity, words, pending;
        unsigned int arg_used;
        int max_nodes;
        int used;
        struct dsh_parse_diag *diag;
};

static int dsh_parse_list(struct dsh_parser *p, unsigned int stops,
        unsigned int *out);

static int
dsh_mark_error(struct dsh_parser *p, int code, unsigned int expect)
{
        if (p != 0 && p->diag != 0 && p->diag->code == DSH_OK) {
                p->diag->code = code;
                p->diag->token = p->ntokens - p->remaining;
                p->diag->expect = expect;
        }
        return code;
}

static unsigned int
dsh_expect_id_kw(unsigned int kw)
{
        switch (kw) {
        case DSH_K_THEN:
                return DSH_PE_THEN;
        case DSH_K_ELSE:
                return DSH_PE_ELSE;
        case DSH_K_FI:
                return DSH_PE_FI;
        case DSH_K_IN:
                return DSH_PE_IN;
        case DSH_K_DO:
                return DSH_PE_DO;
        case DSH_K_DONE:
                return DSH_PE_DONE;
        case DSH_K_END:
                return DSH_PE_END;
        case DSH_K_ESAC:
                return DSH_PE_ESAC;
        default:
                return DSH_PE_WORD;
        }
}

static int
dsh_at_stop(const struct dsh_parser *p, unsigned int stops)
{
        const kword_t *t;

        if (p->remaining == 0U)
                return 1;
        if (stops == 0U)
                return 0;
        t = p->cursor;
        if ((stops & DSH_STOP_RPAREN) != 0U &&
            DSH_RECORD_TYPE(t) == DSH_T_RPAREN)
                return 1;
        {
                unsigned int kw = dsh_record_kw(t);
                return kw != 0U && (stops & (1U << kw)) != 0U;
        }
}

/* Reserve a header without writing it until its subtree is complete. */
static int
pf_reserve(struct dsh_parser *p)
{
        if (p->used>=p->max_nodes || p->words+p->pending>=p->capacity)
                return dsh_mark_error(p,DSH_E_OVERFLOW,DSH_PE_NONE);
        ++p->used;
        ++p->pending;
        return DSH_OK;
}

/* Span/count fields are filled only once, when the subtree closes. */
static void
pf_finish(struct dsh_parser *p, unsigned int start, unsigned int count,
    kword_t h,unsigned int *out)
{
        *out=p->words;
        p->body[p->words]=h|
            ((kword_t)(p->words-start+1U)<<5U)|
            ((kword_t)count<<15U);
        ++p->words;
        --p->pending;
}

static int
dsh_link_node(struct dsh_parser *p,int type,unsigned int left,
    unsigned int right,unsigned int *out)
{
        kword_t h=p->body[left];
        unsigned int start=left+1U-PF62_SPAN(h);
        unsigned int count=1U+PF62_COUNT(h);
        int rc=pf_reserve(p);
        if(rc!=DSH_OK)return rc;
        if(right!=DSH_NONE)count+=PF62_COUNT(p->body[right]);
        pf_finish(p,start,count,(kword_t)type,out);
        return DSH_OK;
}

/* Compute the next cursor before output can overwrite the record. */
static const kword_t *
pf_next(struct dsh_parser *p)
{
        const kword_t *r=p->cursor;
        p->cursor+=dsh_record_words(r);
        --p->remaining;
        return r;
}

static int
dsh_expect_word(struct dsh_parser *p, unsigned int kw)
{
        if (p->remaining == 0U || dsh_record_kw(p->cursor) != kw)
                return dsh_mark_error(p, DSH_E_SYNTAX,
                    dsh_expect_id_kw(kw));
        (void)pf_next(p);
        return DSH_OK;
}

static int
dsh_expect_token(struct dsh_parser *p, int type, unsigned int expect)
{
        if (p->remaining == 0U ||
            DSH_RECORD_TYPE(p->cursor) != type)
                return dsh_mark_error(p, DSH_E_SYNTAX, expect);
        (void)pf_next(p);
        return DSH_OK;
}

static int
dsh_accept_word(struct dsh_parser *p, unsigned int kw)
{
        if (p->remaining != 0U && dsh_record_kw(p->cursor) == kw) {
                (void)pf_next(p);
                return 1;
        }
        return 0;
}

/* Output may overwrite consumed input, never unread records. */
static int
pf_record(struct dsh_parser *p, const kword_t *record)
{
        int n = (int)dsh_record_words(record);
        if (n > p->capacity - p->words - p->pending)
                return DSH_E_OVERFLOW;
        (void)dsh_record_copy(record, p->body + p->words);
        p->words += n;
        return DSH_OK;
}

static int
dsh_take_arg(struct dsh_parser *p, kword_t *header)
{
        int rc = pf_record(p, pf_next(p));
        if (rc == DSH_OK) {
                *header += 1UL<<20U;
                ++p->arg_used;
        }
        return rc;
}

static int
dsh_parse_simple(struct dsh_parser *p, unsigned int stops, unsigned int *out)
{
        unsigned int start=p->words;
        kword_t h=DSH_N_SIMPLE, *n=&h;
        kword_t *redir=p->scratch;
        int rc;

        rc = pf_reserve(p);
        if (rc != DSH_OK)
                return rc;
        while (p->remaining != 0U && !dsh_at_stop(p, stops)) {
                if (DSH_RECORD_TYPE(p->cursor) == DSH_T_REDIR_IN ||
                    DSH_RECORD_TYPE(p->cursor) == DSH_T_REDIR_OUT ||
                    DSH_RECORD_TYPE(p->cursor) == DSH_T_APPEND) {
                        int rtype;
                        unsigned int path;

                        rtype = DSH_RECORD_TYPE(p->cursor);
                        (void)pf_next(p);
                        if (p->remaining == 0U ||
                            DSH_RECORD_TYPE(p->cursor) != DSH_T_WORD)
                                return dsh_mark_error(p, DSH_E_SYNTAX,
                                    DSH_PE_WORD);
                        path = rtype == DSH_T_REDIR_IN ?
                            DSH_PATH_IN : DSH_PATH_OUT;
                        (void)dsh_record_copy(pf_next(p),redir+path*PF63_RECORD_WORDS);
                        *n |= (kword_t)(path == DSH_PATH_IN ?
                            DSH_REDIR_IN : DSH_REDIR_OUT) << 25U;
                        if (rtype == DSH_T_APPEND)
                                *n |= (kword_t)DSH_REDIR_APPEND << 25U;
                        continue;
                }
                if (DSH_RECORD_TYPE(p->cursor) ==
                    DSH_T_DOLLAR_LPAREN) {
                        unsigned int a;
                        unsigned int parts;
                        struct dsh_token command;
                        int words;

                        /* One standalone unquoted substitution argument,
                         * containing a bounded simple worker command. */
                        if ((PF62_FLAGS(*n) & DSH_SUBST_ARG) != 0U ||
                            PF62_ARGC(*n) >= DSH_PARSE_MAX_WORDS)
                                return dsh_mark_error(p, DSH_E_SYNTAX,
                                    DSH_PE_WORD);
                        a = PF62_ARGC(*n);
                        dsh_token_clear(&command);
                        command.type = DSH_T_WORD;
                        *n |= (kword_t)(DSH_SUBST_ARG |
                            (a << 4U)) << 25U;
                        (void)pf_next(p);
                        parts = 0U;
                        while (p->remaining != 0U &&
                            DSH_RECORD_TYPE(p->cursor) !=
                            DSH_T_RPAREN) {
                                const kword_t *t;

                                t = p->cursor;
                                if (DSH_RECORD_TYPE(t) != DSH_T_WORD ||
                                    DSH_RECORD_QUOTED(t))
                                        return dsh_mark_error(p,
                                            DSH_E_SYNTAX, DSH_PE_WORD);
                                if (parts++ != 0U &&
                                    dsh_s6_append(&command.text, ' ') != 0)
                                        return DSH_E_OVERFLOW;
                                if (dsh_s6_append_record(&command.text, t) != 0)
                                        return DSH_E_OVERFLOW;
                                (void)pf_next(p);
                        }
                        if (parts == 0U || p->remaining == 0U)
                                return dsh_mark_error(p, DSH_E_SYNTAX,
                                    DSH_PE_RPAREN);
                        (void)pf_next(p);
                        /* The joined substitution has no mask lanes.
                         * Reserve its exact extent before direct packing. */
                        words = 1U + (command.text.len + 5U) / 6U;
                        if (words > p->capacity - p->words - p->pending)
                                return DSH_E_OVERFLOW;
                        p->words += dsh_record_pack(&command,
                            p->body + p->words);
                        *n += 1UL<<20U;
                        ++p->arg_used;
                        continue;
                }
                if (DSH_RECORD_TYPE(p->cursor) != DSH_T_WORD)
                        break;
                {
                        unsigned int kw = dsh_record_kw(p->cursor);

                        if (kw == DSH_K_AND || kw == DSH_K_OR)
                                break;
                }
                if (PF62_ARGC(*n) >= DSH_PARSE_MAX_WORDS)
                        return dsh_mark_error(p, DSH_E_OVERFLOW,
                            DSH_PE_WORD);
                if (dsh_take_arg(p, n) != DSH_OK)
                        return DSH_E_OVERFLOW;
        }
        if (PF62_ARGC(*n) == 0U)
                return dsh_mark_error(p, DSH_E_SYNTAX, DSH_PE_COMMAND);
        if (((PF62_FLAGS(h)&DSH_REDIR_IN) && pf_record(p,redir)!=DSH_OK) ||
            ((PF62_FLAGS(h)&DSH_REDIR_OUT) &&
             pf_record(p,redir+PF63_RECORD_WORDS)!=DSH_OK))
                return DSH_E_OVERFLOW;
        pf_finish(p,start,1U,h,out);
        return DSH_OK;
}

static int
dsh_parse_if(struct dsh_parser *p, unsigned int *out)
{
        unsigned int start=p->words, count;
        unsigned int cond;
        unsigned int then_part;
        unsigned int else_part;
        int rc;

        (void)pf_next(p);
        rc = dsh_parse_list(p, DSH_STOP_THEN, &cond);
        if (rc != DSH_OK)
                return rc;
        rc = dsh_expect_word(p, DSH_K_THEN);
        if (rc != DSH_OK)
                return rc;
        rc = dsh_parse_list(p, DSH_STOP_ELSE | DSH_STOP_FI, &then_part);
        if (rc != DSH_OK)
                return rc;
        else_part = DSH_NONE;
        if (dsh_accept_word(p, DSH_K_ELSE)) {
                rc = dsh_parse_list(p, DSH_STOP_FI, &else_part);
                if (rc != DSH_OK)
                        return rc;
        }
        rc = dsh_expect_word(p, DSH_K_FI);
        if (rc != DSH_OK)
                return rc;
        rc = pf_reserve(p);
        if (rc != DSH_OK)
                return rc;
        count=1U+PF62_COUNT(p->body[cond])+PF62_COUNT(p->body[then_part]);
        if(else_part!=DSH_NONE)count+=PF62_COUNT(p->body[else_part]);
        pf_finish(p,start,count,(kword_t)DSH_N_IF|
            ((kword_t)(else_part!=DSH_NONE)<<25U),out);
        return DSH_OK;
}

static int
dsh_parse_for(struct dsh_parser *p, unsigned int *out)
{
        unsigned int start=p->words;
        kword_t h=DSH_N_FOR;
        unsigned int body;
        kword_t *n=&h;
        int rc;

        (void)pf_next(p);
        if (p->remaining == 0U ||
            DSH_RECORD_TYPE(p->cursor) != DSH_T_WORD)
                return dsh_mark_error(p, DSH_E_SYNTAX, DSH_PE_WORD);
        rc = pf_reserve(p);
        if (rc != DSH_OK)
                return rc;
        if (dsh_take_arg(p, n) != DSH_OK)
                        return DSH_E_OVERFLOW;
        rc = dsh_expect_word(p, DSH_K_IN);
        if (rc != DSH_OK)
                return rc;
        while (p->remaining != 0U && dsh_record_kw(p->cursor) != DSH_K_DO) {
                if (DSH_RECORD_TYPE(p->cursor) != DSH_T_WORD)
                        return dsh_mark_error(p, DSH_E_SYNTAX,
                            DSH_PE_WORD);
                if (PF62_ARGC(*n) >= DSH_PARSE_MAX_WORDS)
                        return dsh_mark_error(p, DSH_E_OVERFLOW,
                            DSH_PE_WORD);
                if (dsh_take_arg(p, n) != DSH_OK)
                        return DSH_E_OVERFLOW;
        }
        rc = dsh_expect_word(p, DSH_K_DO);
        if (rc != DSH_OK)
                return rc;
        rc = dsh_parse_list(p, DSH_STOP_DONE, &body);
        if (rc != DSH_OK)
                return rc;
        rc = dsh_expect_word(p, DSH_K_DONE);
        if (rc != DSH_OK)
                return rc;
        pf_finish(p,start,1U+PF62_COUNT(p->body[body]),h,out);
        return DSH_OK;
}

static int
dsh_parse_loop(struct dsh_parser *p, unsigned int *out, int type)
{
        unsigned int cond;
        unsigned int body;
        int rc;

        (void)pf_next(p);
        rc = dsh_parse_list(p, DSH_STOP_DO, &cond);
        if (rc != DSH_OK)
                return rc;
        rc = dsh_expect_word(p, DSH_K_DO);
        if (rc != DSH_OK)
                return rc;
        rc = dsh_parse_list(p, DSH_STOP_DONE, &body);
        if (rc != DSH_OK)
                return rc;
        rc = dsh_expect_word(p, DSH_K_DONE);
        if (rc != DSH_OK)
                return rc;
        rc = dsh_link_node(p, type, cond, body, out);
        if (rc != DSH_OK)
                return rc;
        return DSH_OK;
}

static int
dsh_parse_def(struct dsh_parser *p, unsigned int *out)
{
        unsigned int start=p->words;
        kword_t h=DSH_N_DEF;
        unsigned int body;
        int rc;

        (void)pf_next(p);
        if (p->remaining == 0U ||
            DSH_RECORD_TYPE(p->cursor) != DSH_T_WORD)
                return dsh_mark_error(p, DSH_E_SYNTAX, DSH_PE_WORD);
        rc = pf_reserve(p);
        if (rc != DSH_OK)
                return rc;
        if (dsh_take_arg(p, &h) != DSH_OK)
                        return DSH_E_OVERFLOW;
        rc = dsh_expect_word(p, DSH_K_DO);
        if (rc != DSH_OK)
                return rc;
        rc = dsh_parse_list(p, DSH_STOP_DONE, &body);
        if (rc != DSH_OK)
                return rc;
        rc = dsh_expect_word(p, DSH_K_DONE);
        if (rc != DSH_OK)
                return rc;
        pf_finish(p,start,1U+PF62_COUNT(p->body[body]),h,out);
        return DSH_OK;
}

/* Parse an arm at the same reservation point as V54. Its successor
 * is emitted before closing the current arm. The global 16-node
 * budget bounds this recursion, including malformed input. */
static int
pf_arm(struct dsh_parser *p,unsigned int *out)
{
        unsigned int start=p->words,body,next,count;
        kword_t h=DSH_N_CASE_ARM;
        int rc;
        if(!dsh_accept_word(p,DSH_K_WHEN))
                return dsh_mark_error(p,DSH_E_SYNTAX,DSH_PE_WORD);
        rc=pf_reserve(p);
        if(rc!=DSH_OK)return rc;
        while(p->remaining != 0U && dsh_record_kw(p->cursor)!=DSH_K_DO) {
                if(DSH_RECORD_TYPE(p->cursor)!=DSH_T_WORD ||
                    PF62_ARGC(h)>=DSH_PARSE_MAX_WORDS)
                        return dsh_mark_error(p,DSH_E_SYNTAX,DSH_PE_WORD);
                if(dsh_take_arg(p,&h)!=DSH_OK)return DSH_E_OVERFLOW;
        }
        if(!PF62_ARGC(h))
                return dsh_mark_error(p,DSH_E_SYNTAX,DSH_PE_WORD);
        rc=dsh_expect_word(p,DSH_K_DO);
        if(rc!=DSH_OK)return rc;
        rc=dsh_parse_list(p,DSH_STOP_WHEN|DSH_STOP_ESAC,&body);
        if(rc!=DSH_OK)return rc;
        count=1U+PF62_COUNT(p->body[body]);
        if(p->remaining != 0U && dsh_record_kw(p->cursor)!=DSH_K_ESAC) {
                rc=pf_arm(p,&next);
                if(rc!=DSH_OK)return rc;
                count+=PF62_COUNT(p->body[next]);
                h|=1UL<<25U;
        }
        pf_finish(p,start,count,h,out);
        return DSH_OK;
}

static int
dsh_parse_case(struct dsh_parser *p,unsigned int *out)
{
        unsigned int start=p->words,arm;
        kword_t h=DSH_N_CASE;
        int rc;
        (void)pf_next(p);
        if(p->remaining == 0U || DSH_RECORD_TYPE(p->cursor)!=DSH_T_WORD)
                return dsh_mark_error(p,DSH_E_SYNTAX,DSH_PE_WORD);
        rc=pf_reserve(p);
        if(rc!=DSH_OK)return rc;
        if(dsh_take_arg(p,&h)!=DSH_OK)return DSH_E_OVERFLOW;
        rc=dsh_expect_word(p,DSH_K_IN);
        if(rc!=DSH_OK)return rc;
        if(p->remaining == 0U || dsh_record_kw(p->cursor)==DSH_K_ESAC)
                return dsh_mark_error(p,DSH_E_SYNTAX,DSH_PE_WORD);
        rc=pf_arm(p,&arm);
        if(rc!=DSH_OK)return rc;
        rc=dsh_expect_word(p,DSH_K_ESAC);
        if(rc!=DSH_OK)return rc;
        pf_finish(p,start,1U+PF62_COUNT(p->body[arm]),h,out);
        return DSH_OK;
}

static int
dsh_parse_group(struct dsh_parser *p, unsigned int *out)
{
        unsigned int body;
        int rc;

        (void)pf_next(p);
        rc = dsh_parse_list(p, DSH_STOP_END, &body);
        if (rc != DSH_OK)
                return rc;
        rc = dsh_expect_word(p, DSH_K_END);
        if (rc != DSH_OK)
                return rc;
        rc = dsh_link_node(p, DSH_N_GROUP, body, DSH_NONE, out);
        if (rc != DSH_OK)
                return rc;
        return DSH_OK;
}

static int
dsh_parse_paren_group(struct dsh_parser *p, unsigned int *out)
{
        int rc;

        (void)pf_next(p);
        rc = dsh_parse_list(p, DSH_STOP_RPAREN, out);
        if (rc != DSH_OK)
                return rc;
        return dsh_expect_token(p, DSH_T_RPAREN, DSH_PE_RPAREN);
}

static int
dsh_parse_command(struct dsh_parser *p, unsigned int stops, unsigned int *out)
{
        const kword_t *t;

        if (p->remaining == 0U || dsh_at_stop(p, stops))
                return dsh_mark_error(p, DSH_E_SYNTAX, DSH_PE_COMMAND);
        t = p->cursor;
        switch (dsh_record_kw(t)) {
        case DSH_K_IF: return dsh_parse_if(p, out);
        case DSH_K_FOR: return dsh_parse_for(p, out);
        case DSH_K_WHILE: return dsh_parse_loop(p, out, DSH_N_WHILE);
        case DSH_K_UNTIL: return dsh_parse_loop(p, out, DSH_N_UNTIL);
        case DSH_K_DEF: return dsh_parse_def(p, out);
        case DSH_K_CASE: return dsh_parse_case(p, out);
        case DSH_K_BEGIN: return dsh_parse_group(p, out);
        default: break;
        }
        if (DSH_RECORD_TYPE(t) == DSH_T_LPAREN)
                return dsh_parse_paren_group(p, out);
        return dsh_parse_simple(p, stops, out);
}

static int
dsh_parse_pipeline(struct dsh_parser *p, unsigned int stops, unsigned int *out)
{
        unsigned int left;
        unsigned int right;
        int rc;

        rc = dsh_parse_command(p, stops, &left);
        if (rc != DSH_OK)
                return rc;
        while (p->remaining != 0U &&
            DSH_RECORD_TYPE(p->cursor) == DSH_T_PIPE) {
                (void)pf_next(p);
                rc = dsh_parse_command(p, stops, &right);
                if (rc != DSH_OK)
                        return rc;
                rc = dsh_link_node(p, DSH_N_PIPE, left, right, &left);
                if (rc != DSH_OK)
                        return rc;
        }
        *out = left;
        return DSH_OK;
}

static int
dsh_parse_notpipe(struct dsh_parser *p, unsigned int stops, unsigned int *out)
{
        unsigned int child;
        int rc;

        if (p->remaining != 0U && dsh_record_kw(p->cursor) == DSH_K_NOT) {
                (void)pf_next(p);
                rc = dsh_parse_pipeline(p, stops, &child);
                if (rc != DSH_OK)
                        return rc;
                rc = dsh_link_node(p, DSH_N_NOT, child, DSH_NONE, out);
                if (rc != DSH_OK)
                        return rc;
                return DSH_OK;
        }
        return dsh_parse_pipeline(p, stops, out);
}

static int
dsh_parse_andor(struct dsh_parser *p, unsigned int stops, unsigned int *out)
{
        unsigned int left;
        unsigned int right;
        int type;
        int rc;

        rc = dsh_parse_notpipe(p, stops, &left);
        if (rc != DSH_OK)
                return rc;
        while (p->remaining != 0U) {
                if (dsh_at_stop(p, stops))
                        break;
                type = (int)dsh_record_kw(p->cursor);
                if (type == DSH_K_AND)
                        type = DSH_N_AND;
                else if (type == DSH_K_OR)
                        type = DSH_N_OR;
                else
                        break;
                (void)pf_next(p);
                rc = dsh_parse_notpipe(p, stops, &right);
                if (rc != DSH_OK)
                        return rc;
                rc = dsh_link_node(p, type, left, right, &left);
                if (rc != DSH_OK)
                        return rc;
        }
        *out = left;
        return DSH_OK;
}

static int
dsh_parse_list(struct dsh_parser *p, unsigned int stops, unsigned int *out)
{
        unsigned int result;
        unsigned int current;
        int rc;

        while (p->remaining != 0U &&
            (DSH_RECORD_TYPE(p->cursor) == DSH_T_SEMI ||
             DSH_RECORD_TYPE(p->cursor) == DSH_T_BG))
                (void)pf_next(p);
        if (p->remaining == 0U || dsh_at_stop(p, stops))
                return dsh_mark_error(p, DSH_E_SYNTAX, DSH_PE_COMMAND);
        rc = dsh_parse_andor(p, stops, &current);
        if (rc != DSH_OK)
                return rc;
        result = DSH_NONE;
        while (p->remaining != 0U &&
            (DSH_RECORD_TYPE(p->cursor) == DSH_T_SEMI ||
             DSH_RECORD_TYPE(p->cursor) == DSH_T_BG)) {
                int sep;

                sep = DSH_RECORD_TYPE(p->cursor);
                (void)pf_next(p);
                if (sep == DSH_T_BG) {
                        rc = dsh_link_node(p, DSH_N_BG, current, DSH_NONE, &current);
                        if (rc != DSH_OK)
                                return rc;
                }
                if (result == DSH_NONE) {
                        result = current;
                } else {
                        rc = dsh_link_node(p, DSH_N_LIST, result, current, &result);
                        if (rc != DSH_OK)
                                return rc;
                }
                while (p->remaining != 0U &&
                    (DSH_RECORD_TYPE(p->cursor) == DSH_T_SEMI ||
                     DSH_RECORD_TYPE(p->cursor) == DSH_T_BG))
                        (void)pf_next(p);
                if (p->remaining == 0U || dsh_at_stop(p, stops))
                        break;
                rc = dsh_parse_andor(p, stops, &current);
                if (rc != DSH_OK)
                        return rc;
        }
        if (p->remaining == 0U || dsh_at_stop(p, stops)) {
                if (result == DSH_NONE) {
                        result = current;
                } else if (result != current) {
                        /* A trailing separator already committed current. */
                        if (PF62_TYPE(p->body[result]) != DSH_N_LIST ||
                            result-1U != current) {
                                rc = dsh_link_node(p, DSH_N_LIST, result, current, &result);
                                if (rc != DSH_OK)
                                        return rc;
                        }
                }
        }
        *out = result;
        return DSH_OK;
}

int
pf63_parse(const kword_t *tokens, unsigned int ntokens,
    kword_t *body, unsigned int capacity, unsigned int max_nodes,
    unsigned int *root, unsigned int *used, unsigned int *arg_used,
    unsigned int *words, struct dsh_parse_diag *diag,kword_t *scratch)
{
        struct dsh_parser p;
        int rc;
        if (!tokens || !body || !root || !scratch || capacity < 1U ||
            capacity > PF62_MAX_WORDS || max_nodes > DSH_PARSE_MAX_NODES)
                return DSH_E_ARG;
        dsh_parse_diag_clear(diag);
        p.cursor = tokens;
        p.scratch=scratch;
        p.ntokens = ntokens;
        p.remaining = ntokens;
        p.body = body;
        p.capacity = capacity;
        p.words = p.pending = 0U;
        p.max_nodes = max_nodes;
        p.used = p.arg_used = 0U;
        p.diag = diag;
        if (ntokens == 0U) {
                rc=pf_reserve(&p);
                if(rc==DSH_OK)pf_finish(&p,0U,1U,DSH_N_EMPTY,root);
        } else
                rc = dsh_parse_list(&p, 0U, root);
        if (rc != DSH_OK)
                return rc;
        if (p.remaining != 0U)
                return dsh_mark_error(&p, DSH_E_SYNTAX, DSH_PE_NONE);
        if (used)
                *used = p.used;
        if (arg_used)
                *arg_used = p.arg_used;
        if (words)
                *words = p.words;
        return DSH_OK;
}
