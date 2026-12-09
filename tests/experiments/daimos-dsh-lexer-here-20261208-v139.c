#include "dsh_lex.h"
#include "daimos-dsh-flat-arena-20261207-v63.h"

/* One classification for word boundaries and operator emission.
 * The record type of >> and $( is selected only at the token boundary. */
static int
dsh_operator(int ch)
{
        switch (ch) {
        case ';': return DSH_T_SEMI;
        case '&': return DSH_T_BG;
        case '!': return DSH_T_PIPE;
        case '<': return DSH_T_REDIR_IN;
        case '>': return DSH_T_REDIR_OUT;
        case '(': return DSH_T_LPAREN;
        case ')': return DSH_T_RPAREN;
        default: return 0;
        }
}

/* All token-limit checking occurs at the outer token boundary. A
 * failed word leaves the public input position at its first character. */
static int
dsh_add_word(const struct dsh_line *line, unsigned int *posp, kword_t *payload, unsigned int *words)
{
        struct dsh_token scratch;
        struct dsh_token *t;
        unsigned int pos;
        int quote;
        int rc;
        int ch;

        t = &scratch;
        dsh_token_clear(t);
        t->type = DSH_T_WORD;
        pos = *posp;

        while ((ch = dsh_line_get(line, pos)) != 0) {
                if (ch == '\'' || ch == '"') {
                        quote = ch;
                        t->type |= DSH_T_QUOTED;
                        pos++;
                        while ((ch = dsh_line_get(line, pos)) != 0 &&
                            ch != quote) {
                                int literal = quote == '\'';
                                ++pos;
                                if (quote == '"' && ch == '\\') {
                                        int next = dsh_line_get(line, pos);
                                        if (next == '"' || next == '\\' || next == '$') {
                                                ch = next;
                                                ++pos;
                                        }
                                        /* An unrecognized escape keeps the
                                         * backslash and does not eat next. */
                                        literal = 1;
                                }
                                dsh_mask_set(&t->quote_mask, t->text.len);
                                if (literal)
                                        dsh_mask_set(&t->literal_mask, t->text.len);
                                rc = dsh_s6_append(&t->text, ch);
                                if (rc != DSH_OK)
                                        return rc;
                        }
                        if (ch != quote)
                                return DSH_E_CHAR;
                        pos++;
                        continue;
                }
                if (ch == '\\') {
                        t->type |= DSH_T_QUOTED;
                        pos++;
                        ch = dsh_line_get(line, pos);
                        if (ch == 0)
                                return DSH_E_CHAR;
                        pos++;
                        dsh_mask_set(&t->literal_mask, t->text.len);
                        dsh_mask_set(&t->quote_mask, t->text.len);
                } else {
                        if (ch == ' ' || dsh_operator(ch))
                                break;
                        pos++;
                }
                rc = dsh_s6_append(&t->text, ch);
                if (rc != DSH_OK)
                        return rc;
        }

        if (t->text.len == 0U && !DSH_TOKEN_QUOTED(t))
                return DSH_E_CHAR;
        if (DSH_TOKEN_QUOTED(t) && t->text.len != 0U &&
            (t->quote_mask.bits[0] | t->quote_mask.bits[1]) == 0UL)
                t->quote_mask.bits[0] = DSH_MASK_EMPTY_QUOTE;
        *posp = pos;
        *words += dsh_record_pack(t,payload ? payload+*words : 0);
        return DSH_OK;
}

int
pf63_lex(const struct dsh_line *line, unsigned int max_tokens, unsigned int *ntokens, int *errpos, kword_t *payload, unsigned int *words)
{
        unsigned int pos;
        int rc;
        int ch, type;

        if (line == 0 || ntokens == 0 || words == 0)
                return DSH_E_ARG;
        *ntokens = 0;
        *words = 0U;
        if (errpos != 0)
                *errpos = -1;
        pos = 0;

        while ((ch = dsh_line_get(line, pos)) != 0) {
                if (ch == ' ') {
                        pos++;
                        continue;
                }
                if (ch == '#')
                        break;
                /* Check before consuming either two-character operator,
                 * so overflow reports its first character as before. */
                if (*ntokens >= max_tokens) {
                        rc = DSH_E_OVERFLOW;
                        goto bad;
                }
                type = dsh_operator(ch);
                if ((ch == '1' || ch == '2') &&
                    dsh_line_get(line,pos+1U) == '>' &&
                    dsh_line_get(line,pos+2U) == '&' &&
                    dsh_line_get(line,pos+3U) == (ch == '1' ? '2' : '1')) {
                        type = ch == '1' ? DSH_T_OUT_DUP : DSH_T_ERR_DUP;
                        pos += 3U;
                } else if (ch == '2' && dsh_line_get(line,pos+1U) == '>') {
                        type = DSH_T_ERR_OUT;
                        ++pos;
                        if (dsh_line_get(line,pos+1U) == '>') {
                                type = DSH_T_ERR_APPEND;
                                ++pos;
                        }
                } else if (ch == '$' && dsh_line_get(line, pos + 1U) == '(') {
                        type = DSH_T_DOLLAR_LPAREN;
                        pos++;
                } else if (type == DSH_T_REDIR_IN &&
                    dsh_line_get(line,pos+1U)=='<') {
                        type=DSH_T_HERE;
                        ++pos;
                } else if (type == DSH_T_REDIR_OUT &&
                    dsh_line_get(line, pos + 1U) == '>') {
                        type = DSH_T_APPEND;
                        pos++;
                }
                if (type != 0) {
                        if (payload)
                                payload[*words]=(kword_t)type<<DSH_RECORD_TYPE_SHIFT;
                        ++*words;
                        ++pos;
                } else {
                        rc = dsh_add_word(line, &pos, payload, words);
                        if (rc != DSH_OK)
                                goto bad;
                }
                ++*ntokens;
        }

        return DSH_OK;

bad:
        if (errpos != 0)
                *errpos = (int)pos;
        return rc;
}
