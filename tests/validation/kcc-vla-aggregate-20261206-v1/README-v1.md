# KCC dynamic-frame aggregate result ABI

The pinned baseline is KCC 1c01dc1 (same generated reproduction
assembly as the installed compiler). The fixed compiler uses AC14
rather than the dynamically adjusted AC17 for fixed aggregate-result
slots and the incoming hidden result pointer.

aggregate-v2.c selects four independent modes by argument count:
five-word result across a VLA-bearing caller and callee, three-word
register result, four-word register result, and five-word result with
additional stack-passed arguments. Each checks both returned fields
and retained VLA data. Build both optimized and unoptimized versions.

Set OLD_KCC and NEW_KCC to exact private host compiler paths;
DAIMOS_REPO, DAS_ROOT and PDP10_PREFIX to matching checkouts/prefix;
FIXTURES to a fresh directory, then run build-v2.sh. Set WORK to a
fresh evidence parent directory, EXPECTED_NATIVE to the matching
native DAS pair, BUNDLE_NAME=DOVL02, DAS_GUEST_OUTPUT_DIR=/WORK.
Run run-v2.sh. Old negative controls expect status 1 (first three
modes) and 131073 (stack-argument mode); all eight new cases expect
status 0. No TSFS/DTFS test or installation is required.

Historical run-v1 and aggregate-v1 preserve the initial reproduction.
The first v2 run intentionally expected success even for the old
compiler to demonstrate its eight failures; the current runner
makes those negative controls explicit.
