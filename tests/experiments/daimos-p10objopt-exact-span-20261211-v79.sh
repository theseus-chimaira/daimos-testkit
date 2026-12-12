#!/bin/sh
# A forward LOCAL TEXT target can make a short prefix unequal while
# the complete block is equal. Exercise existing DLINK and native runs.
set -eu
: "${PDP10_PREFIX:?}" "${P10FOLD:?}" "${DLINK:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
crt=$(CDPATH= cd -- "$(dirname "$0")" && pwd)/../validation/daimos-test-crt0-v1.s
w=$(mktemp -d "$TMPDIR/p10fold-span-v20261211_36.XXXXXX")
trap 'rm -rf "$w"' EXIT HUP INT TERM
cd "$w"
for n in a b; do
    cat > "$n.s" <<EOF_ASM
        .text
        .globl span_${n}_v36
span_${n}_v36:
        JRST entry_${n}_v36
        POPJ 17,
entry_${n}_v36:
        JUMPE 1,done_${n}_v36
        MOVEI 1,42
done_${n}_v36:
        MOVEI 2,7
        POPJ 17,
EOF_ASM
    "$PDP10_PREFIX/bin/das" -F -C -O "$n.dobj" "$n.s"
done
printf 'P10FOLD1\nFOLD\tb.dobj\t2\ta.dobj\t2\t4\n' > expected.fold
"$P10FOLD" --exact -m 2 -P selected.fold a.dobj b.dobj > analysis.log
# Either equal anchor direction is valid; compare the exact plan shape.
printf 'P10FOLD1\nFOLD\ta.dobj\t2\tb.dobj\t2\t4\n' > reverse.fold
cmp -s expected.fold selected.fold || cmp reverse.fold selected.fold
"$DLINK" --fold-plan selected.fold -b 01000 -o selected.dxr a.dobj b.dobj
"$DLINK" -b 01000 -o original.dxr a.dobj b.dobj
"$PDP10_PREFIX/bin/dxrcheck" selected.dxr
# Truncating the equal block leaves distinct external LOCAL targets.
printf 'P10FOLD1\nFOLD\tb.dobj\t2\ta.dobj\t2\t2\n' > invalid.fold
if "$DLINK" --fold-plan invalid.fold -b 01000 -o invalid.dxr a.dobj b.dobj > invalid.log 2>&1; then
    echo 'p10fold-span: unequal truncated plan accepted' >&2
    exit 1
fi
grep 'stale or invalid fold plan range' invalid.log >/dev/null
# Execute both branches in both copies through the existing runner.
cat > folded-link.sh <<'LINK'
#!/bin/sh
set -eu
python3 - "$@" <<'PY'
import os, subprocess, sys
args = sys.argv[1:]
objects = [x for x in args if x.endswith('.dobj')]
plan = args[args.index('-o')+1] + '.fold'
subprocess.run([os.environ['P10FOLD'], '--exact', '-m', '2', '-P', plan] + objects,
               check=True, stdout=subprocess.DEVNULL)
os.execv(os.environ['DLINK'], [os.environ['DLINK'], '--fold-plan', plan] + args)
PY
LINK
chmod +x folded-link.sh
cat > check.s <<'ASM'
        .text
        .globl main
main:
        SETZ 1,
        PUSHJ 17,span_a_v36
        JUMPN 1,bad
        CAIE 2,7
        JRST bad
        MOVEI 1,1
        PUSHJ 17,span_a_v36
        CAIE 1,42
        JRST bad
        CAIE 2,7
        JRST bad
        SETZ 1,
        PUSHJ 17,span_b_v36
        JUMPN 1,bad
        CAIE 2,7
        JRST bad
        MOVEI 1,1
        PUSHJ 17,span_b_v36
        CAIE 1,42
        JRST bad
        CAIE 2,7
        JRST bad
        SETZ 1,
        POPJ 17,
bad:    MOVEI 1,1
        POPJ 17,
        .bss
        .globl __test_exit
__test_exit: .block 1
ASM
for cpu in pdp6 ka10; do
    PDP10_DLINK="$w/folded-link.sh" "$PDP10_PREFIX/bin/p10run" --machine "$cpu" --mode deposit --exec-mode step --start 1000 --step-limit 100000 --timeout 20 --workdir "$w/$cpu" --name "exact-span-$cpu-v79" --expect __test_exit=0 "$crt" "$w/check.s" "$w/a.s" "$w/b.s"
    grep '^FOLD' "$w/$cpu/exact-span-$cpu-v79.dxr.fold" >/dev/null
done
echo 'p10objopt-exact-span-v79: PASS (four-word fold, invalid prefix rejected, native execution)'
