#ifndef DAIMOS_DSH_IR_PARSER_V57_H
#define DAIMOS_DSH_IR_PARSER_V57_H
#include "dsh_parse.h"

/* Direct emission in grammar allocation order. Early nodes precede
 * their children, completed control nodes follow them. Each child
 * field is a nonzero relative displacement modulo 1024. A copied
 * contiguous subtree needs no rebasing, even when links go backwards.
 * Header layout otherwise follows V55. Word zero stores total length.
 * The root offset is returned separately. All operands of an early
 * node precede its children; SIMPLE redirects follow its arguments. */
#define IR57_MAX_WORDS 1023U
#define IR57_TYPE(h) ((unsigned int)((h)&037UL))
#define IR57_ARGC(h) ((unsigned int)(((h)>>5U)&037UL))
#define IR57_FLAGS(h) ((unsigned int)(((h)>>10U)&017777UL))
#define IR57_CHILD(body,pc,shift) \
    ((((body)[pc]>>(shift))&01777UL) ? \
    (unsigned int)(((pc)+(((body)[pc]>>(shift))&01777UL))&01777UL) : DSH_NONE)

int ir57_parse(const dsh_record *tokens, unsigned int ntokens,
    kword_t *body, unsigned int capacity, unsigned int max_nodes,
    unsigned int *root, unsigned int *used, unsigned int *arg_used,
    unsigned int *words, struct dsh_parse_diag *diag);
#endif
