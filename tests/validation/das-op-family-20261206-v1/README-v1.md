# Native opcode-family decoder qualification

This is a representation optimization, not a CPU legality
extension. oracle-v17.tsv freezes 390 main and 24 extra opcode
names as octal 10-bit descriptors (bit 9 = nonbase, bits 0..8
= opcode). It agrees with the pre-existing v1877/v1883 testkit
tables except for three pre-V18 policy changes: ADJBP 0133 ->
1133, ADJSP 0105 -> 1105, XMOVEI 1201 -> 1415. These are
descriptor values, not literal 9-bit opcodes. Do not silently
rewrite the historical independent tests to make them pass.

decoder-check-v1.py extracts the actual staged-native decoder
from das.c and compiles that code on the host. It checks all
414 descriptors and 200495 total exact/near-miss packed keys,
including the NULL policy output used during layout. This is
a frozen-behavior regression, not an independent hardware ISA
oracle. It does not execute PDP-6 bytepointer or instruction
code generation.

fixtures-v1.py generates OPFAM.A (packed ASCII7 source),
OPFAM.s and a 439-word independently encoded image. The source
uses all 414 main/extra opcodes, mixed case, instruction and
.WORD paths, negative suffix spellings as symbols, selected
fixed-AC aliases and all eight I/O functions. Only the final
JRST START needs relocation. Assemble OPFAM.s with the frozen
host DAS -A -F (DXR) and -A -F -C (DOBJ). Check DXR image
starting at file word 2 and the following relocation bitmap.

Run opcode-run-v1.sh with DAIMOS_REPO, DAS_ROOT, EXPECTED_NATIVE,
WORK, FIXTURES, BUNDLE_NAME=DOVL02, DAS_GUEST_OUTPUT_DIR=/WORK
and TRACE_MM=0. Use the same frozen reference media for both
V17 and the candidate. A matching read-only SIMH observer
can measure physical allocation, stack and executed user
instruction boundaries, not elapsed cycles. Preserve the
ordinary regression and stress acceptance suites.

No TSFS/DTFS test or new assembler dialect.

membership-check-v1.py additionally extracts the actual
layout classifier, mnemonic key and fixed-AC alias lookup.
It checks all 457 recognized names and uppercase/lowercase
near misses (105144 comparisons). table-v1.py generates
the descriptor words and proves disjoint exact expansion
from the frozen oracle. verify-v1.py validates guest suite
counts, exact executable and bundle bytes, kernel maps and
the observed extent/stack bounds. Use --checkpoint for
incomplete evidence, not acceptance.
