# ABI tail reload relocation (v64p)

Set KCC_BASE_SOURCE to KCC d8c0b2c, KCC_SOURCE to the candidate,
and PDP10_PREFIX to the installed tools. Run run-v64p.py.

Six fixtures run through the hosted split compiler and PDP-6,
with and without optimization, on both versions. The new fixture
covers register permutations, repeated source registers, deferred
global loads and compatibility-mode tail transfers. The compatibility
tail reload record must occur. Five malformed records and both
directions of version incompatibility must be rejected.
