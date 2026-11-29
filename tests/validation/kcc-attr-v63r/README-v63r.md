# GNU attribute classification v63r

Set KCC_BASE_SOURCE to c0ed08c (v63q), KCC_SOURCE to v63r,
and PDP10_PREFIX to the installed toolchain. Run run-v63r.py
with Python 3. The independent classification oracle checks all
28 attribute names, their double-underscore aliases and near
misses. Ordinary identifier spellings must remain unchanged.
The diagnostic tests exercise deferred errors, ignored tokens,
attribute width and conflicts. The corpus compares KIR, KPCODE
and assembly byte-for-byte, with eight focused PDP-6 program
executions. The existing GCC-oriented aligned-typedef fixture
is rejected by both compilers and compared separately. Evidence
is retained under versioned TMPDIR directories.
