# KPT7 compact integer transport and quoted identifiers

Use 13e16f8 (v63l) as KCC_BASE_SOURCE and v63m as KCC_SOURCE.
Run run-v63m.py with Python 3 and PDP10_PREFIX set. It verifies
the historical alignment-prefix computation independently, compares
integer payloads and malformed streams, preserves bad hex/binary
diagnostics and tests quoted identifier normalization in both
optimization modes. The ordinary split-phase corpus must retain
byte-identical KIR and assembly on PDP-6 and KI10. The quoted
identifier fixture must be rejected on v63l and pass on v63m.
The string fixture guards existing behavior; string escape decoding
has not been relocated in this accepted patch.
