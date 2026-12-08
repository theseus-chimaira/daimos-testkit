# DSH V102 exact-image regression

Three changed compiler-generated inputs layer over the corrected V100b
image: executor, parser and dispatch. The pinned window is 1480 words.
Initial10233 words, including 1024-word stack reserve and origin.
No additional hand-written assembler. Parser specialization matches
the existing null-diagnostic dispatcher; general parser is unchanged.

    export DAIMOS_REPO=$HOME/git/DAIMOS
    export DSH_GCC=$PDP10_PREFIX/bin/pdp10-dec-none-gcc
    python3 tests/experiments/dsh-v102-replay-20261208/replay-v102.py

Use matched GCC V322/V325 and V100b tools. Normal and STRIP DXR and
bundle identities checked separately. No dependency on original scratch
trees. Private minimal image; not production integration.
