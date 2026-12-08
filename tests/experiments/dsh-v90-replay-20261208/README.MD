# DSH V90 exact-image regression

Three changed compiler-generated assembly inputs layer over V89 and
its earlier fixtures. Actual source fix in DAIMOS libc/text.c,
text.h, dsh/dsh.c and dsh/dsh_exec.c. Private V90 executor and main
sources in testkit. No new hand-written assembler. Initial 10622 words;
parser window 1618. Use the matched V89 replay environment:

    python3 tests/experiments/dsh-v90-replay-20261208/replay-v90.py

Normal and STRIP DXR and bundle hashes verified separately, both overlay
manifests validated. No original scratch dependency. Not full compact
IR production integration.
