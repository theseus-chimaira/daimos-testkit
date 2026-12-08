# DSH V100 rejected-control exact-image regression

Four compiler-generated assembly inputs layer over V99 (main, executor,
expansion, init). No new hand-written assembler. All 13 C translation
units rebuilt using GCC V322, but the interactive overlay retained
an old state offset. This control is not qualified.
Initial10382 words, parser window1578.

    export DAIMOS_REPO=$HOME/git/DAIMOS
    export DSH_GCC=$PDP10_PREFIX/bin/pdp10-dec-none-gcc
    python3 tests/experiments/dsh-v100-replay-20261208/replay-v100.py

Use the matched V322 compiler/libgcc and V99 compatible tools. This
replay verifies normal and STRIP DXR and bundle hashes separately, with
no dependency on original scratch files. The private state layout must
never be mixed with earlier state-offset-bearing objects. Not production
integration.

Rejected control: the initial V100 image failed the login-profile
status check on both kernels due to an old interactive state offset.
Use V100b; the frozen V100 inputs are retained only for regression.
