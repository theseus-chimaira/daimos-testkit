#!/bin/sh
# Admission regression, not a new equivalence verifier.
set -eu
: "${PDP10_PREFIX:?}" "${P10SUPER:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/p10super-pair-policy-v291.XXXXXX")
echo "V291 evidence: $w"
cat > "$w/probe.s" <<'ASM'
.text
.globl plain_v291, conditional_v291, compare_v291
.globl skipped_v291, indexed_v291, indirect_v291, named_v291, entry_v291
.globl skipped_compare_v291, skipped_cond_v291, io_v291, indexed_cond_v291
plain_v291:
        ADDI 1,1
        JRST target_v291
conditional_v291:
        SUBI 1,1
        JUMPN 1,target_v291
compare_v291:
        CAIE 1,0
        JRST target_v291
skipped_v291:
        SKIPA 2,2
        ADDI 1,1
        JRST target_v291
indexed_v291:
        ADDI 1,1
        JRST 0(1)
indirect_v291:
        CAIE 1,0
        JRST @target_v291
named_v291:
        ADDI 1,1
entry_v291:
        JRST target_v291
skipped_compare_v291:
        CAIN 2,0
        CAIE 1,0
        JRST target_v291
skipped_cond_v291:
        SKIPA 2,2
        SUBI 1,1
        JUMPN 1,target_v291
io_v291:
        CONSZ 0,1
        ADDI 1,1
        JRST target_v291
indexed_cond_v291:
        ADDI 1,1
        JUMPN 1,0(1)
target_v291:
        POPJ 17,
ASM
"$PDP10_PREFIX/bin/das" -F -C -O "$w/probe.dobj" "$w/probe.s"
"$P10SUPER" "$w/probe.dobj" > "$w/report.log" 2>&1
# Exact sites, not just totals; only these three direct branch candidates
# are admitted. The test deliberately does not assert semantic equivalence.
sed -n 's/^PEEP-[^ ]* .*+\([0-7]*\) :.*$/\1/p' "$w/report.log" | sort > "$w/actual"
printf '%s\n' 000000 000002 000004 > "$w/expected"
diff -u "$w/expected" "$w/actual"
grep -q '^  PEEPHOLE-SHORTENING: 3 WORDS$' "$w/report.log"
"$P10SUPER" --peephole-only "$w/probe.dobj" > "$w/only.log" 2>&1
for n in report only; do
    grep -E '^PEEP-|PEEPHOLE-SHORTENING' "$w/$n.log" > "$w/$n.filtered"
done
cmp "$w/report.filtered" "$w/only.filtered"
echo 'V291 pair admission and peephole-only PASS'
