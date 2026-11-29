# Streaming static initializer layout (v64q)

Set KCC_BASE_SOURCE to KCC 23371e4, KCC_SOURCE to the candidate,
and PDP10_PREFIX to the installed tools. Run run-v64q.py.

The hosted split-phase producers consume the same KIR6 files;
the candidate KOPT processes the version 19 layout events.
The output assembly must be byte-identical to v64p. The corpus
contains static/packed/wide initializer and pointer regressions,
all baseline compiler source units, and a new nested ordinary
and packed initializer with local static data and relocations.
The new fixture also executes on PDP-6, on both versions,
in both optimization modes.

Reject malformed layout operations, including invalid nesting
and noncanonical 18-bit integer chunks, and both directions
of mixed KPCODE versions. Flexible-array initializer cases
already rejected by KPARSE remain parser rejections.
Evidence and total wire byte counts are reported under TMPDIR.
