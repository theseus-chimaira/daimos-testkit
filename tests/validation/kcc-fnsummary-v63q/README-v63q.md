# Function-wide semantic summaries v63q

Set KCC_BASE_SOURCE to the d18091f (v63p) source tree,
KCC_SOURCE to v63q, and PDP10_PREFIX to the installed toolchain.
Run run-v63q.py with Python 3.

The suite compares the compact split-phase pipelines. KPT7 and
KPCODED streams and generated assembly must be byte-identical.
KIR3 must differ from KIR2 only in the version and the one added
summary word per external-definition header. The focused fixture
checks exact signed/unsigned division counts and scratch masks.
The stride fixture checks the CPU-dependent mask separately.
Both old-format and malformed header inputs must be rejected.
The focused PDP-6 programs execute with the normal division helper.
The KI10 cases test preprocessing and parsing with that target;
the compact generator itself uses its fixed PDP-6 target.
Evidence is retained in versioned TMPDIR directories.
