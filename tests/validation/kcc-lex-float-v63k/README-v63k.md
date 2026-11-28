# KPT5 floating literal transport

Use c406165 (v63j) as KCC_BASE_SOURCE and v63k as KCC_SOURCE.
Run run-v63k.py with Python 3 and PDP10_PREFIX set. The test uses
the existing hosted native-phase compiler harness and the independent
rational floating-point oracle from pdp10-testkit. It compares
preprocessor records, KIR2 files and final assembly on PDP-6 and
KI10, including optimization-disabled output. It tests delayed
diagnostics (including ignored attributes and strict C89), malformed
records, mixed KPT versions, macro-expanded literals, and executes
the focused generated program on PDP-6 in both optimization modes.
No compiler execution in the guest is implied. Evidence remains
in versioned TMPDIR directories.
