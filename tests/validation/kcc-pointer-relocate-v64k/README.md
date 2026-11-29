# Finalized pointer conversions v64k

Set KCC_BASE_SOURCE to a checkout of e8c2d71, KCC_SOURCE to
the candidate, and PDP10_PREFIX to the installed PDP-10 tools.
Run run-v64k.py. The actual hosted KGEN and KOPT phase inventories
consume a common KIR5 stream from the candidate parser.

Compare baseline and candidate execution for the focused pointer
representation fixture and five existing regressions, optimized
and unoptimized, on PDP-6. The synthetic pointers are never
dereferenced; native exact-width pointers have S=16 or S=8,
not rounded 18/9-bit sizes. Null, word-address reconstruction,
native size matches, S=1 preservation/conversion and mixed
representation equality are covered. Reject malformed KPCODE
operation lengths, scratch/zero ACs, sizes and flags, and both
directions of mixed wire versions. Evidence stays in TMPDIR.
