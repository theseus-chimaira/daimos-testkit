# DSH V79 exact-image regression fixture

This fixture freezes the twenty assembly inputs of the measured private
V79 candidate, including the individually audited unused-entry removals.
The adjacent source directory preserves the private executor and parser
sources and their overlay entry/dispatch code for further experiments.
They are not a replacement for the production V54 shell in DAIMOS.
The source transformation and differential test scripts are in the
parent experiments directory. The assembly snapshot is the exact link
input, not a claim that recompilation of arbitrary future toolchains
will reproduce the same object code.

Replay with a compatible PDP-6 DAS/DARC/P10FOLD, the matching overlay
packer from the sibling DAS checkout, KCC for the archive, and GCC v260
r4 for its libgcc ABI. Use the DAIMOS source checkpoint that includes
V76 host DLINK and V74 libc. The replay builds privately under TMPDIR:

    export DAIMOS_REPO=$HOME/git/DAIMOS
    export PDP10_PREFIX=$HOME/cross
    export DSH_GCC=/path/to/matched/pdp10-dec-none-gcc
    python3 tests/experiments/dsh-v79-replay-20261207/replay-v79.py

It assembles all inputs, rebuilds libc and host DLINK, folds resident
code, rebuilds/verifies both overlay manifests, and checks the exact
DXR and bundle SHA256 with and without --strip-unused. No installed
tools or production source are changed. This is a link regression,
not a substitute for guest runtime and pressure acceptance.

Initial VM: 11237 words (1024 stack + origin included); target 10240.
See the V78/V79 reports in pdp10-doc/USER for completed qualification.
