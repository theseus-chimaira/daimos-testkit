#!/bin/sh
# A three-word fold must not prevent a disjoint two-word fold just
# because the latter group also contains the first anchor's suffix.
set -eu
: "${PDP10_PREFIX:?}" "${P10FOLD:?}" "${DLINK:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
TESTKIT_CRT0=$(CDPATH= cd -- "$(dirname "$0")" && pwd)/daimos-test-crt0-v1.s
w=$(mktemp -d "$TMPDIR/p10fold-selection-v20261211_35.XXXXXX")
trap 'rm -rf "$w"' EXIT HUP INT TERM
cd "$w"
for n in a b c d; do
    {
        printf '.text\n.globl %s_entry\n%s_entry:\n' "$n" "$n"
        case "$n" in b|d) printf ' jrst .+1\n';; esac
        case "$n" in a|b) printf ' movei 1,1\n';; esac
        printf ' movei 2,2\n popj 17,\n'
    } > "$n.s"
    "$PDP10_PREFIX/bin/das" -F -C -O "$n.dobj" "$n.s"
done
"$P10FOLD" -m 2 -P selected.fold a.dobj b.dobj c.dobj d.dobj > analysis.log
printf 'P10FOLD1\nFOLD\tb.dobj\t1\ta.dobj\t0\t3\nFOLD\td.dobj\t1\tc.dobj\t0\t2\n' > expected.fold
cmp selected.fold expected.fold
"$DLINK" --fold-plan selected.fold -b 01000 -o selected.dxr -M selected.map a.dobj b.dobj c.dobj d.dobj
"$DLINK" -b 01000 -o original.dxr -M original.map a.dobj b.dobj c.dobj d.dobj
# A plan that removes a retained anchor must still fail at DLINK.
cp selected.fold invalid.fold
printf 'FOLD\ta.dobj\t1\tc.dobj\t0\t2\n' >> invalid.fold
if "$DLINK" --fold-plan invalid.fold -b 01000 -o invalid.dxr a.dobj b.dobj c.dobj d.dobj > invalid.log 2>&1; then
    echo 'fold-selection: invalid overlapping plan accepted' >&2
    exit 1
fi
grep -E 'fold anchor is also removed|stale or invalid fold plan range' invalid.log >/dev/null
# Native run of a folded image. The p10run link hook generates a real
# plan for the runner's actual object names and delegates to DLINK.
cat > folded-link.sh <<'EOS'
#!/bin/sh
set -eu
# p10run puts the DOBJ inputs after its linker options. Exclude archives.
python3 - "$@" <<'PY'
import os, subprocess, sys
args = sys.argv[1:]
objects = [x for x in args if x.endswith('.dobj')]
plan = args[args.index('-o')+1] + '.fold'
subprocess.run([os.environ['P10FOLD'], '-m', '1', '-P', plan] + objects,
               check=True, stdout=subprocess.DEVNULL)
os.execv(os.environ['DLINK'], [os.environ['DLINK'], '--fold-plan', plan] + args)
PY
EOS
chmod +x folded-link.sh
cat > check.s <<'EOS'
        .text
        .globl main
main:
        setz 1,
        setz 2,
        pushj 17,a_entry
        caie 1,1
        jrst bad
        caie 2,2
        jrst bad
        setz 1,
        setz 2,
        pushj 17,b_entry
        caie 1,1
        jrst bad
        caie 2,2
        jrst bad
        movei 1,3
        setz 2,
        pushj 17,c_entry
        caie 1,3
        jrst bad
        caie 2,2
        jrst bad
        movei 1,4
        setz 2,
        pushj 17,d_entry
        caie 1,4
        jrst bad
        caie 2,2
        jrst bad
        setz 1,
        popj 17,
bad:    movei 1,1
        popj 17,
        .bss
        .globl __test_exit
__test_exit: .block 1
EOS
for cpu in pdp6 ka10; do
    PDP10_DLINK="$w/folded-link.sh" "$PDP10_PREFIX/bin/p10run" --machine "$cpu" --mode deposit --exec-mode step --start 1000 --step-limit 100000 --timeout 20 --workdir "$w/$cpu" --name "fold-select-$cpu-v35" --expect __test_exit=0 "$TESTKIT_CRT0" "$w/check.s" "$w/a.s" "$w/b.s" "$w/c.s" "$w/d.s"
    grep '^FOLD' "$w/$cpu/fold-select-$cpu-v35.dxr.fold" >/dev/null
done
echo 'p10fold-selection-v20261211_35: PASS (partial groups, retained anchors, real linked execution)'
