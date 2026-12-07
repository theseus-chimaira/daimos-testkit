#ifndef DAIMOS_DSH_IR_V55_H
#define DAIMOS_DSH_IR_V55_H
#include "dsh_parse.h"

/* Experimental pointer-free tree instruction stream, not a public ABI.
 * Word 0 is total length; root is word 1. Zero is an absent link.
 * Every node has one header, inline counted arguments/redirects, then
 * child subtrees in preorder. Offsets are relative to the body base.
 * IF: type:5, left:10, right:10, else:10, reserved:1.
 * Other: type:5, argc:5, left:10, right:10, reserved:6.
 * SIMPLE replaces both child fields with the existing 13-bit flags.
 * No pointer, index array, alignment padding or machine instruction.
 */
#define IR55_MAX_WORDS 1023U
#define IR55_TYPE(w) ((unsigned int)((w) & 037UL))
#define IR55_ARGC(w) ((unsigned int)(((w) >> 5U) & 037UL))
#define IR55_OFF(w,s) ((unsigned int)(((w) >> (s)) & 01777UL))
#define IR55_FLAGS(w) ((unsigned int)(((w) >> 10U) & 017777UL))

int ir55_encode(const struct dsh_node *nodes, unsigned int used,
    unsigned int root, kword_t *out, unsigned int cap);
int ir55_validate(const kword_t *body, unsigned int words);
#endif
