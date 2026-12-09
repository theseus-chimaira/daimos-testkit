# DSH V114 frozen-input regression

Private minimal V110-derived candidate. One changed compiler-generated
executor object; shares consecutive identical non-globbing operands
without changing the original native arena helper ABI. Other inputs
inherit the V110 replay. Matching installed GCC V322/V325 and
DAS/DARC/P10FOLD required.

    export DAIMOS_REPO=$HOME/git/DAIMOS
    export DSH_GCC=$PDP10_PREFIX/bin/pdp10-dec-none-gcc
    python3 tests/experiments/dsh-v114-replay-20261208/replay-v114.py

Four normal/STRIP DXR and bundle hashes checked. Test fixture only;
not regular source integration or release acceptance.
