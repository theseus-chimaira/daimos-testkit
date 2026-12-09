# DSH V116 frozen-input regression

Private minimal V115-derived candidate, layered over V114. Retains the
V115 prompt expansion/interactive objects and V116 command executor.
Frozen compiler outputs are test fixtures, not production assembly.
Use matching installed GCC V322/V325 and DAS/DARC/P10FOLD.

    export DAIMOS_REPO=$HOME/git/DAIMOS
    export DSH_GCC=$PDP10_PREFIX/bin/pdp10-dec-none-gcc
    python3 tests/experiments/dsh-v116-replay-20261208/replay-v116.py

Checks all four DXR and bundle hashes. Regular integration and final
release qualification remain separate.
