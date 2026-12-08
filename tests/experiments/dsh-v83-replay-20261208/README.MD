# DSH V83 exact-image regression

Three changed assembler inputs replace the corresponding V81/V79
snapshots. The native output members are real DAIMOS libc sources;
this fixture preserves the private DSH candidate, not production code.
Use the V79 replay environment with the V82 native output library:

    python3 tests/experiments/dsh-v83-replay-20261208/replay-v83.py

Initial 10965 words. Both normal and STRIP image/bundle hashes are
verified separately: archive extraction order differs, but both have
identical size, retain all required objects and validate both manifests.
Matching GCC v260 r4 libgcc ABI, DAS/DARC/P10FOLD and sibling DAS packer
are required. No original scratch directory or installed tool change.
