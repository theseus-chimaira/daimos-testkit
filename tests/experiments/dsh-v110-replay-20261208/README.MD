# DSH V110 frozen-input regression

Private V108-derived minimal candidate. Immutable shared ARGV records,
direct pinned parser entries and INIT-only interactive reservation.
Five changed compiler-generated objects; other inputs inherit V108.
Use matching installed GCC V322/V325 and DAS/DARC/P10FOLD tools.

    export DAIMOS_REPO=$HOME/git/DAIMOS
    export DSH_GCC=$PDP10_PREFIX/bin/pdp10-dec-none-gcc
    python3 tests/experiments/dsh-v110-replay-20261208/replay-v110.py

Four DXR/bundle hashes checked. This is a test fixture, not a release.
The original V103 workload passes; V111 distinct-argument witness fails.
