# DSH V97 exact-image regression

One changed compiler-generated heap assembly input layers over V96.
No additional hand-written assembler. Heap source:
../daimos-dsh-heap-20261208-v97.c. Initial10496 words, window1578.

    python3 tests/experiments/dsh-v97-replay-20261208/replay-v97.py

Use the matched V95 tools and environment. Normal and STRIP DXR and
bundle identities checked separately. No dependency on original scratch
files. Not production source integration. The heap header is private to
this complete linked candidate; never mix live blocks from two layouts.
