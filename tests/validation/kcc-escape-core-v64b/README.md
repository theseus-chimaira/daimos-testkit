# Shared simple escape mapping v64b

Set KCC_BASE_SOURCE to 66ffcf9 (v63z), KCC_SOURCE to v64b,
and PDP10_PREFIX to the installed toolchain. Run run-v64b.py.
The independent oracle covers all keys -1 through 511. The
fixture exercises every mapped escape in both preprocessing
and ordinary C literals, and checks representative octal,
hexadecimal, universal-character and permissive #if escapes.
Both optimized and unoptimized builds compare all four streams
byte-for-byte and execute generated PDP-6 programs.
The existing kcc-parse-prune-v63u corpus covers broader identity.
