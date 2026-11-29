/* Compile with the native target layout, not the host C ABI.
** Include the reader to expose its private temporary structures.
** Define KCC_ARENA_BASELINE when measuring the v64t source. */
#include "cckirread.c"
int kir_sizes_v64u[] = {
    sizeof(NODE)/sizeof(INT),
#ifdef KCC_ARENA_BASELINE
    sizeof(struct nref)/sizeof(INT),
#endif
    sizeof(struct tref)/sizeof(INT), sizeof(struct sref)/sizeof(INT)
#ifdef KCC_ARENA_BASELINE
    , sizeof(struct vtref)/sizeof(INT), sizeof(struct voref)/sizeof(INT)
#endif
};
