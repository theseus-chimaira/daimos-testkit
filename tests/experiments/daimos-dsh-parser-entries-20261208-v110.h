#ifndef DSH_PARSER_ENTRIES_V110_H
#define DSH_PARSER_ENTRIES_V110_H
#include "daimos-dsh-flat-arena-20261207-v63.h"

/* Publish only after the checksum-verified parser has been pinned
 * and its bundle descriptor successfully closed. Native function
 * pointers use the ordinary compiler ABI, not a new wire format. */
struct dsh_parser_entries_v110 {
        int (*lex)(const struct dsh_line *,unsigned int,
            unsigned int *,int *,kword_t *,unsigned int *);
        int (*parse)(const kword_t *,unsigned int,kword_t *,
            unsigned int,unsigned int,unsigned int *,unsigned int *,
            unsigned int *,unsigned int *,struct dsh_parse_diag *,kword_t *);
};
extern struct dsh_parser_entries_v110 dsh_parser_entries_v110;
#endif
