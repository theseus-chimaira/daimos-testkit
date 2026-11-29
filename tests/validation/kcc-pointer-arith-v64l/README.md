# Pointer arithmetic relocation v64l

Run with KCC_BASE_SOURCE pointing to KCC 081542a, KCC_SOURCE
pointing to the candidate tree, and PDP10_PREFIX set.
TMPDIR defaults to HOME/tmp. The harness builds actual hosted
split phases and runs their generated programs on PDP-6.

Five established fixtures run on both baseline and candidate,
with and without optimization. The mixed-width native/packed
stress fixture additionally runs on the candidate in both
modes. Baseline optimized stress output did not finish within
three million simulated steps / 35 seconds; the candidate
completed within 10000 steps in the initial reproduction.
This is a regression fixture, not a speed benchmark. The
precise cause of the baseline nontermination is not isolated.

Both relocated operations must occur in the recorded corpus.
Eleven malformed records and both mixed-version directions
must be rejected. KPCODED version 15 is required.
