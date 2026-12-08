# DSH V85 exact-image regression

Four changed assembler inputs replace the corresponding V79/V81/V83
snapshots. V84/V85 private source experiments are in the parent folder.
The V82 native output library is required. Initial 10803 words.

Use the V79 replay environment with the matched GCC v260 r4 libgcc ABI,
DAS/DARC/P10FOLD and sibling DAS packer:

    python3 tests/experiments/dsh-v85-replay-20261208/replay-v85.py

The fresh links verify normal and STRIP hashes separately and validate
both overlay manifests. No original scratch directory or installed
change. This is a private experiment, not the accepted V54 production
shell or a complete release-qualification result.
