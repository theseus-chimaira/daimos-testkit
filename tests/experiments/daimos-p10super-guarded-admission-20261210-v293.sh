#!/bin/sh
# Admission regression; no rewritten object is produced.
set -eu
: "${PDP10_PREFIX:?}" "${P10SUPER:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/p10super-guarded-admission-v293.XXXXXX")
echo "V293 admission evidence: $w"
cat > "$w/probe.s" <<'ASM'
.text
.globl plain_v293, grow_v293, skip_v293, entry_v293, inner_v293
.globl wrap_v293, changed_v293, wrong_ac_v293, unguarded_v293
plain_v293:
        MOVEI 4,0
        CAIL 1,1
        CAIL 1,0777776
        JRST refuse_v293
        MOVE 12,1
        ADDI 12,1
        POPJ 17,
grow_v293:
        JUMPE 2,refuse_v293
        CAIL 2,0
        CAIL 2,0777776
        JRST refuse_v293
        MOVE 13,1
        SUBI 13,1
        MOVE 12,2
        ADDI 12,1
        POPJ 17,
skip_v293:
        SKIPA 4,4
        CAIL 1,1
        CAIL 1,0777776
        JRST refuse_v293
        MOVE 12,1
        ADDI 12,1
        POPJ 17,
entry_v293:
        MOVEI 4,0
        CAIL 1,1
inner_v293:
        CAIL 1,0777776
        JRST refuse_v293
        MOVE 12,1
        ADDI 12,1
        POPJ 17,
wrap_v293:
        MOVEI 4,0
        CAIL 1,1
        CAIL 1,0777777
        JRST refuse_v293
        MOVE 12,1
        ADDI 12,2
        POPJ 17,
changed_v293:
        MOVEI 4,0
        CAIL 1,1
        CAIL 1,0777776
        JRST refuse_v293
        MOVE 1,2
        SUBI 1,1
        MOVE 12,1
        ADDI 12,1
        POPJ 17,
wrong_ac_v293:
        MOVEI 4,0
        CAIL 1,1
        CAIL 2,0777776
        JRST refuse_v293
        MOVE 12,1
        ADDI 12,1
        POPJ 17,
unguarded_v293:
        MOVE 12,1
        ADDI 12,1
refuse_v293:
        POPJ 17,
ASM
"$PDP10_PREFIX/bin/das" -F -C -O "$w/probe.dobj" "$w/probe.s"
"$P10SUPER" --peephole-only "$w/probe.dobj" > "$w/report.log" 2>&1
sed -n 's/^GUARDED-SUM-CANDIDATE .*+\([0-7]*\) :.*/\1/p' "$w/report.log" > "$w/actual"
printf '%s\n' 000004 000015 > "$w/expected"
diff -u "$w/expected" "$w/actual"
echo 'V293 guarded candidate admission PASS (2 positives, 6 negatives)'
