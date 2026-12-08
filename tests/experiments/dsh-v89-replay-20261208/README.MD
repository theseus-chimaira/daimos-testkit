# DSH V89 exact-image regression

Three changed compiler-generated assembly inputs layer over the
V79/V81/V83/V85/V87 fixtures. V89 adds no hand-written assembler.
Use the matched V87 replay environment and V82 native output archive:

    python3 tests/experiments/dsh-v89-replay-20261208/replay-v89.py

Initial 10582 words; parser window 1618. Normal and STRIP DXR and
bundle hashes verified separately, both overlay manifests validated.
No original scratch dependency. Not production source integration.
