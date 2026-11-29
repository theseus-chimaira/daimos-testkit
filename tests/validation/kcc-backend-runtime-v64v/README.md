# Native backend runtime (v64v)

Set KCC_SOURCE, DAIMOS_SOURCE, PDP10_PREFIX, KCC_NATIVE_BUILD
and KCC_HOST as for the parser-runtime v63w tests. Run run-v64v.sh.
The test links the actual native full and backend runtime assemblies
against in-memory syscall fixtures and executes them on PDP-6.
It tests simultaneous binary input and output, ninth-bit characters,
embedded NUL, bulk read, EOF, short final words, packed ASCII7
output, formatting, counted SIXBIT arguments and argument rejection.
The backend also rejects text input. The existing v63w test
continues to cover full and parser source-text input.

The backend is private to KGEN/KOPT, not a general libc replacement.
