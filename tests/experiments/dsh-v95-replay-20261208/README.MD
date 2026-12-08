# DSH V95 exact-image regression

Two changed compiler-generated parser and dispatcher assembly inputs
layer over V94. No additional hand-written assembler. Parser source:
../daimos-dsh-parser-list-20261208-v95.c. Initial10524 words, window1578.

    python3 tests/experiments/dsh-v95-replay-20261208/replay-v95.py

Use the matched V94 tools and environment. Normal and STRIP DXR and
bundle identities checked separately. No dependency on original scratch
files. Not production source integration.
