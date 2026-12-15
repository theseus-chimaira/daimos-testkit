/* Compile the current shared C helpers and, for portable tests, the
 * independent C implementations of native assembly primitives. */
#include "dsh_s6.c"
#ifndef DSH_NATIVE_S6
#include "dsh_s6_primitives.c"
#endif
