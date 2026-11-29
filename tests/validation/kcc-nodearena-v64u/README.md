# KIR node arena and compact reconstruction (v64u)

Set KCC_BASE_SOURCE to KCC 3f601e2, KCC_SOURCE to the candidate,
and PDP10_PREFIX to the installed PDP-10 tools. Run run-v64u.py.

The hosted split-phase corpus compares all four streams exactly.
It includes compiler source units, arithmetic, casts, packed
objects, VLA parameter bounds and a generated 420-statement
function. The generated large graph and the existing focused
fixtures execute on PDP-6. Reject duplicate/zero node IDs,
invalid type and mode fields, invalid opcode and oversized
graph count with a normal exit status 1. Swapping two node
records preserves output, including forward references.

For target structure sizes, compile sizes-v64u.c with the
integrated host KCC, -Pgnu99 -O -x=pdp6 -m=gas
-DHOST_DAIMOS=1 -DHOST_UNIX=0 -DKCC_PHASE_GEN=1,
-I pointing to the appropriate KCC source, and the normal
self/include paths. Define KCC_ARENA_BASELINE for v64t.
The emitted kir_sizes_v64u array gives sizes in 36-bit words.
Do not use the host C struct sizes to estimate native RAM.
