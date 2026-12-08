# DSH V96 exact-image regression

One changed compiler-generated heap assembly input layers over V95.
No additional hand-written assembler. Heap source:
../daimos-dsh-heap-20261208-v96.c. Initial10498 words, window1578.

    python3 tests/experiments/dsh-v96-replay-20261208/replay-v96.py

Use the matched V95 tools and environment. Normal and STRIP DXR and
bundle identities checked separately. No dependency on original scratch
files. Not production source integration.
