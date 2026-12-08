# DSH V99 exact-image regression

One changed compiler-generated executor assembly input layers over V98.
No additional hand-written assembler. Executor source:
../daimos-dsh-executor-20261208-v99.c. Initial10419 words, window1578.
Typed transient views added by the private scratch-link script; main
recompiled with those views is byte-identical to the previous object.

    python3 tests/experiments/dsh-v99-replay-20261208/replay-v99.py

Use the matched V98 tools and environment. Normal and STRIP DXR and
bundle identities checked separately. No dependency on original scratch
files. Not production source integration.
