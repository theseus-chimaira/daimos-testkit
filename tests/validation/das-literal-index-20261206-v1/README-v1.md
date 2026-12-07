# Native literal header regression

fixtures-v1.py generates 28 distinct literal spellings (including
equal numeric values, same-length nonmatches and two-word records)
and repeated references. The 97-word unrelocated image oracle is
independent of the assembler. Build LITIDX.DXR and LITIDX.DOBJ
from LITIDX.s with the frozen matched V14 host tools, -A and -A -C.
measure-v1.py verifies the independently computed image and relocation
bitmap and the paired observed SIMH runs. Its evidence layout is
fixtures-v2, lit-v14 and lit-v15 under the supplied work directory.

literal-observer-v1.py is a read-only SIMH observer derived from
das-batch-20261206-v1/io-observer-v3.py. Match exact kernel map,
resident manifest and bundle identity. Match the private counted
SIXBIT literal filename (D + six octal digits + T). Count actual
seek and read completions and returned words. Position after writes
is not tracked, so do not interpret logged positions as movement.
No guest-side instrumentation or installed simulator change.

Use literal-run-v1.sh with DAIMOS_REPO, DAS_ROOT, EXPECTED_NATIVE,
WORK, FIXTURES, SIMH_PDP6, BUNDLE_NAME=DOVL02,
DAS_GUEST_OUTPUT_DIR=/WORK, TRACE_MM=0 and matching toolchain.
Both DXR and DOBJ word comparisons must pass.
