# DAS native symbol and lexer qualification

The public DXR/DOBJ name encoding and the host/legacy symbol
record formats are unchanged. Staged native V16 combines the
private symbol cache and spill record, keeping the complete
36-bit value separate from the packed metadata. The ASCII7
five-character experiment is not the selected V16 implementation.

fixtures-v1.py generates 31 symbol names, including case-distinct
names, 63-character names, punctuation, and 24 deliberate
bucket/direct-cache collisions. It also writes an independent
79-word image oracle. lexer-fixtures-v1.py exercises the V17
native lexer changes with mixed-case directives, whitespace
before label colons, long labels, explicit number bases, and
conditional/repetition/iterator expansion. Its independent
image contains 15 words.

Generate each fixture into a fresh directory, then assemble
SYMPACK.s or LEXER.s with the frozen host DAS using -A (DXR)
and -A -C (DOBJ). The expected DXR image begins at file word
2 and is followed by the independently expected relocation
map. SYMPACK: only the last image word has a relocation bit.
LEXER: image indices 7, 8, 9 and 14 have relocation bits.
Run symbol-run-v1.sh or lexer-run-v1.sh with DAIMOS_REPO,
DAS_ROOT, EXPECTED_NATIVE, WORK, FIXTURES, BUNDLE_NAME=DOVL02,
DAS_GUEST_OUTPUT_DIR=/WORK, TRACE_MM=0. Use the same frozen
references for every native candidate.

For qualification replay the expression, mixed-expression,
standard regression, parallel/depth/cleanup stress, literal
and startup suites from the earlier testkit directories.
The exact resident and overlay bundle must be installed as
a matched pair. Use the read-only stack-observer-v2.py
against the exact kernel and DAS maps and bundle identity
for the standard regression. Functional suites may run
without this relatively expensive observer. Preserve any
timed-out attempt separately and retry on fresh media;
a timeout does not count as a pass.

verify-v1.py checks the recorded results, exact matched
native binaries, kernel map, observed VM and directly owned
peak, and stack bounds. The evidence layout is documented
in the script. Its --checkpoint option displays incomplete
results; omit that option for acceptance. V16 expects 15360
user words, V17 expects 14336. Neither uses a changed kernel
or stack reservation. No TSFS/DTFS test.
