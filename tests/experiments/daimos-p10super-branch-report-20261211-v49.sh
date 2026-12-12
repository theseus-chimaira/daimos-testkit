#!/bin/sh
# V49 shared report contract: exact match, one-word tail and entry exclusions.
set -eu
: "${PDP10_PREFIX:?}" "${P10SUPER:?}" "${P10FOLD:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/branch-report-v49.XXXXXX")
trap 'rm -rf "$w"' EXIT HUP INT TERM
cd "$w"
cat > positive.s <<'ASM'
        .text
        .globl candidate_v49
candidate_v49:
        JUMPN 1,refusal_v49
        SETZ 2,
        POPJ 17,
refusal_v49:
        SETO 1,
        POPJ 17,
        SETZ 2,
        POPJ 17,
ASM
cat > single.s <<'ASM'
        .text
        .globl single_v49
single_v49:
        JUMPN 1,single_fail_v49
        POPJ 17,
single_fail_v49:
        JRST single_fail_v49
        POPJ 17,
ASM
cat > named.s <<'ASM'
        .text
        .globl named_v49
        .globl entered_v49
named_v49:
        JUMPN 1,named_fail_v49
entered_v49:
        SETZ 2,
        POPJ 17,
named_fail_v49:
        SETO 1,
        POPJ 17,
        SETZ 2,
        POPJ 17,
ASM
cat > skip.s <<'ASM'
        .text
        .globl skip_v49
skip_v49:
        SKIPN 3,3
        JUMPN 1,skip_fail_v49
        SETZ 2,
        POPJ 17,
skip_fail_v49:
        SETO 1,
        POPJ 17,
        SETZ 2,
        POPJ 17,
ASM
cat > indexed.s <<'ASM'
        .text
        .globl indexed_v49
indexed_v49:
        JUMPN 1,indexed_fail_v49(2)
        SETZ 2,
        POPJ 17,
indexed_fail_v49:
        SETO 1,
        POPJ 17,
        SETZ 2,
        POPJ 17,
ASM
for n in positive single named skip indexed; do
    "$PDP10_PREFIX/bin/das" -F -C -O "$n.dobj" "$n.s"
done
printf 'positive.dobj\t0\t1\t5\t2\t326\t3\nsingle.dobj\t0\t1\t3\t1\t326\t2\n' > expected.tsv
"$P10SUPER" --branch-report positive.dobj single.dobj named.dobj skip.dobj indexed.dobj > super.tsv
"$P10FOLD" --branch-report positive.dobj single.dobj named.dobj skip.dobj indexed.dobj > fold.tsv
cmp expected.tsv super.tsv
cmp super.tsv fold.tsv
echo 'branch-report-v49: PASS (two positives, three exclusions)'
