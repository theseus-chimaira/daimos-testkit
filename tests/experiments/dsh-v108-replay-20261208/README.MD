# DSH V108 frozen-input regression

Private minimal V102-derived candidate. One changed compiler-generated
object; all other inputs inherited from the V102 replay chain.
Use matching installed GCC V322/V325 and DAS/DARC/P10FOLD tools.

    export DAIMOS_REPO=$HOME/git/DAIMOS
    export DSH_GCC=$PDP10_PREFIX/bin/pdp10-dec-none-gcc
    python3 tests/experiments/dsh-v108-replay-20261208/replay-v108.py

All four normal/STRIP DXR and bundle hashes checked. This is a test
fixture, not a regular source-build integration or installed release.
