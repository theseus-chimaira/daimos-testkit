# DSH V93 exact-image regression

One changed compiler-generated executor assembly input layers over V90.
No additional hand-written assembler. Source change also applied to the
regular DAIMOS dsh_exec.c. Initial10618 words, parser window1618.

    python3 tests/experiments/dsh-v93-replay-20261208/replay-v93.py

Use the V90 matched tools and environment. Normal and STRIP DXR and
bundle identities checked separately. No dependency on original scratch
files. This is not full compact IR production integration.
