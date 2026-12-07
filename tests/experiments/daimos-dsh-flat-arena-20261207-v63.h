#ifndef DAIMOS_DSH_FLAT_ARENA_V63_H
#define DAIMOS_DSH_FLAT_ARENA_V63_H
#include "daimos-dsh-postfix-20261207-v62.h"

/* A trusted, consecutive lexer stream, optionally overlapping output.
 * In the shared allocation, input begins max_nodes words after output.
 * At any point, emitted operand words <= consumed token words, and
 * emitted headers <= max_nodes. Advance before writing an operand.
 * Delayed redirects are copied into caller-owned scratch immediately.
 * Two maximum records: header + eleven SIXBIT + four mask words.
 * Only one SIMPLE parser is active, including substitution parsing.
 */
#define PF63_RECORD_WORDS (1U+DSH_S6_MAX_WORDS+4U)
#define PF63_SCRATCH_WORDS (2U*PF63_RECORD_WORDS)
int pf63_lex(const struct dsh_line *line,unsigned int max_tokens,
    unsigned int *ntokens,int *errpos,kword_t *payload,unsigned int *words);
int pf63_parse(const kword_t *tokens,unsigned int ntokens,
    kword_t *body,unsigned int capacity,unsigned int max_nodes,
    unsigned int *root,unsigned int *used,unsigned int *arg_used,
    unsigned int *words,struct dsh_parse_diag *diag,kword_t *scratch);
#endif
