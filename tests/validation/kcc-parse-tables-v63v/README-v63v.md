# Parser diagnostic table compaction v63v

Set KCC_BASE_SOURCE to 854c417 (v63u), KCC_SOURCE to v63v,
and PDP10_PREFIX to the installed toolchain. Run run-v63v.py
with Python 3. The diagnostic-name test compares all valid
and out-of-range token-name results using the actual formatter
translation units. It then verifies byte-identical KPTA, KIR3,
KPCODED and assembly for the compiler-source and semantic fixture
corpus, in both modes and with PDP-6/KI10 input target selection.
Twelve generated PDP-6 programs execute. The host helper links
CCNODE because CCERR has a NODEIDX dependency. Evidence is
retained under versioned TMPDIR directories.
