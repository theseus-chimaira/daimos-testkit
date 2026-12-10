#!/bin/sh
# Admission regression for the private whole-link candidate plan.
set -eu
: "${PDP10_PREFIX:?}" "${P10SUPER:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/p10super-direct-call-v294.XXXXXX")
echo "V294 evidence: $w"
cat > "$w/callee.s" <<'ASM'
.text
.globl sum_v294
sum_v294:
        MOVEI 4,0
        CAIL 1,1
        CAIL 1,0777776
        JRST refuse_v294
        MOVE 12,1
        ADDI 12,1
refuse_v294:
        POPJ 17,
ASM
cat > "$w/direct.s" <<'ASM'
.text
.globl call_v294
call_v294:
        PUSHJ 17,sum_v294
        POPJ 17,
ASM
sed 's/sum_v294$/sum_v294+1/' "$w/direct.s" > "$w/addend.s"
sed 's/PUSHJ 17,/MOVEI 1,/' "$w/direct.s" > "$w/address.s"
sed 's/PUSHJ 17,/PUSHJ 17,@/' "$w/direct.s" > "$w/indirect.s"
for n in callee direct addend address indirect; do
    "$PDP10_PREFIX/bin/das" -F -C -O "$w/$n.dobj" "$w/$n.s"
done
"$P10SUPER" --guarded-plan "$w/callee.dobj" "$w/direct.dobj" > "$w/direct.plan"
printf '%s\t000004\t1\t12\t1\n' "$w/callee.dobj" > "$w/expected"
cmp "$w/expected" "$w/direct.plan"
for n in addend address indirect; do
    "$P10SUPER" --guarded-plan "$w/callee.dobj" "$w/$n.dobj" > "$w/$n.plan"
    test ! -s "$w/$n.plan"
done
"$P10SUPER" --guarded-plan "$w/callee.dobj" "$w/callee.dobj" > "$w/duplicate.plan"
test ! -s "$w/duplicate.plan"
echo 'V294 direct-call domain PASS (1 positive, 4 negatives)'
