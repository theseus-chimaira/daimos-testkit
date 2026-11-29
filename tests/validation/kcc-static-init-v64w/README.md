# Finalized initializer emission (v64w)

Set KCC_BASE_SOURCE to KCC 863abb7, KCC_SOURCE to the candidate,
and PDP10_PREFIX to the installed tools. Run run-v64w.py.

Require byte-identical assembly for the initializer corpus and baseline
compiler source units in both optimization modes. KPCODED version 21
contains complete pointer-word output, scalar width alignment and
standalone label differences. Check the actual record sizes and
reject malformed pointer, difference and layout records, as well as
both directions of mixed versions. The nested initializer and
static-label-difference fixtures execute on PDP-6 for both versions
and both optimization modes. Two existing flexible-array parser
rejections are retained. The test reports total wire transport bytes.
