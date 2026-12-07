#ifndef DAIMOS_DSH_IR_WIRE_V59_H
#define DAIMOS_DSH_IR_WIRE_V59_H
#include "daimos-dsh-ir-parser-20261207-v57.h"

/* Internal worker framing, not a public shell language.
 * Two words: body length (including reserved word zero), root offset.
 * Followed by words 1..length-1, then EOF. No native pointers.
 * The maximum is derived from the lexer and active-node limits. */
#define IR59_MAX_WORDS (DSH_SCRIPT_MAX_TOKENS*16U+DSH_PARSE_MAX_NODES+1U)
int ir59_validate(const kword_t *body, unsigned int words,
    unsigned int root, unsigned int *nodes);
#endif
