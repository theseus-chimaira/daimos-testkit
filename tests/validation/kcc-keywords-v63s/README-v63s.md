# KPT9 reserved-word classification

Set KCC_BASE_SOURCE to the 7e3e399 (v63r) source tree,
KCC_SOURCE to v63s, and PDP10_PREFIX to the installed toolchain.
Run run-v63s.py with Python 3.

The suite derives an independent keyword oracle from the baseline
token table and historical dialect rules. It checks GNU99, GNU89,
strict C99 and strict C89, including aliases and near misses.
The focused fixture exercises macro expansion, token pasting,
quoted identifiers, type-name recognition and attribute scanning.
KIR3, KPCODED and assembly must remain byte-identical across the
valid corpus; KPT9 differences are checked against the original
token spellings. Ten generated PDP-6 programs execute. Four
pre-existing alignment-fixture rejections are compared separately.
Five diagnostic cases, eight malformed keyword records and two
incompatible format versions are checked. Evidence is retained in
versioned TMPDIR directories.
