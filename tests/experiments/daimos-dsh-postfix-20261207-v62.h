#ifndef DAIMOS_DSH_POSTFIX_V62_H
#define DAIMOS_DSH_POSTFIX_V62_H
#include "dsh_parse.h"

/* [own counted operands][child 0][child 1][child 2][header].
 * Header fields, low to high: type 5, length 10, node count 5,
 * argc 5, flags 9, reserved 2. Child roots are trailing headers;
 * there are no links. Flag bit 0 is optional child presence for
 * IF/CASE_ARM; SIMPLE compacts its substitution index to bits 4..8.
 * The caller supplies length; the last word is always the root.
 */
#define PF62_MAX_WORDS (DSH_SCRIPT_MAX_TOKENS*16U+DSH_PARSE_MAX_NODES)
#define PF62_TYPE(h) ((unsigned int)((h)&037UL))
#define PF62_SPAN(h) ((unsigned int)(((h)>>5U)&01777UL))
#define PF62_COUNT(h) ((unsigned int)(((h)>>15U)&037UL))
#define PF62_ARGC(h) ((unsigned int)(((h)>>20U)&037UL))
#define PF62_FLAGS(h) ((unsigned int)(((h)>>25U)&0777UL))
#define PF62_START(p) ((p)+1U-PF62_SPAN(*(p)))
#define PF62_SIMPLE_FLAGS(h) ((PF62_FLAGS(h)&017U)|((PF62_FLAGS(h)&0760U)<<4U))

const kword_t *pf62_child(const kword_t *root,unsigned int slot);
int pf62_validate(const kword_t *body,unsigned int words);
int pf62_encode(const struct dsh_node *nodes,unsigned int used,
    unsigned int root,kword_t *body,unsigned int cap);
int pf62_parse(const dsh_record *tokens,unsigned int ntokens,
    kword_t *body,unsigned int capacity,unsigned int max_nodes,
    unsigned int *root,unsigned int *used,unsigned int *arg_used,
    unsigned int *words,struct dsh_parse_diag *diag);
#endif
