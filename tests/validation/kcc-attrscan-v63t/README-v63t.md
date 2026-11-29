# Streaming GNU attribute scanner v63t

Set KCC_BASE_SOURCE to 2924038 (v63s), KCC_SOURCE to v63t,
and PDP10_PREFIX to the installed toolchain. Run run-v63t.py
with Python 3.

The suite compares diagnostics and source positions on malformed,
ignored and supported attributes. It checks the event encoding,
malformed payload rejection and incompatible format rejection.
The corpus requires identical typed graphs, except for removed
attribute-only symbols and bounded reference-count reductions
associated with removed identifier spellings. Final assembly
must remain identical. The separate unused-static fixture
reproduces the old false reference and requires the corrected
compiler to omit the unused object in both optimization modes.
Focused programs execute on PDP-6; KI10 selects the input target
for preprocessing and parsing. Evidence is retained in TMPDIR
versioned directories.
