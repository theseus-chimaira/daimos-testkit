# Switch dispatch v63o

Set KCC_BASE_SOURCE to the 52bf10d (v63n) source tree,
KCC_SOURCE to the v63o source tree, and PDP10_PREFIX to the installed
toolchain. Run run-v63o.py with Python 3.

The suite builds both compact hosted compiler pipelines. It checks
dense tables beyond the old fixed 513-entry workspace, the maximum
case count, signed 36-bit boundaries, unsigned selectors, linear
tests, both hash variants, binary splitting and nested control flow.
It executes the candidate fixtures on PDP-6, in both optimization
modes; KI10 is compile-tested. The independent Python oracle specifies
all expected case/default results. The baseline dense overflow must
fail and the signed-boundary program must return failure on PDP-6.
The compiler source corpus must retain identical KPT and KIR streams;
backend output may differ because the dispatch algorithms changed.
Evidence is retained in versioned TMPDIR directories.
