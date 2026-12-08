# DSH V98 exact-image regression

One changed compiler-generated executor assembly input layers over V97.
No additional hand-written assembler. Executor source:
../daimos-dsh-executor-20261208-v98.c. Initial10493 words, window1578.

    python3 tests/experiments/dsh-v98-replay-20261208/replay-v98.py

Use the matched V97 tools and environment. Normal and STRIP DXR and
bundle identities checked separately. No dependency on original scratch
files. Not production source integration. Alias pointers refer to the
private packed pair representation, never the old fixed structure.
