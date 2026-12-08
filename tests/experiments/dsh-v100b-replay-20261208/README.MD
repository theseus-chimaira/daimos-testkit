# DSH V100b exact-image regression

The initial V100 private state layout was not consistently included by
the interactive overlay, due to quoted local include lookup. V100b
preincludes the authoritative private header for all 13 C translations.
The interactive overlay's status store changes from octal offset 134 to
132. Both images have initial10382 words and parser window1578.
V100 is a rejected control; never use its bundle as a qualified image.

    export DAIMOS_REPO=$HOME/git/DAIMOS
    export DSH_GCC=$PDP10_PREFIX/bin/pdp10-dec-none-gcc
    python3 tests/experiments/dsh-v100b-replay-20261208/replay-v100b.py

This layers the corrected interactive assembly over the V100 frozen
inputs. V322/V325 compiler and selected libgcc, matching DAS and KCC
archive required. No dependency on original scratch trees.
