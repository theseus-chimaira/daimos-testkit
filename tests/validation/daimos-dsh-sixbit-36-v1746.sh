#!/bin/sh
# Exercise the shared production assembly with native KCC and PDP-6 SIMH.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
TMPDIR=${TMPDIR:-$HOME/tmp}
export TMPDIR PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/daimos-dsh-sixbit-v1746.XXXXXX")
incs=''
for dir in boot core drivers fs mm modules proc storage; do
    incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"
done
incs="$incs -I$DAIMOS_REPO/userland/libc -I$DAIMOS_REPO/userland/dsh -I$PDP10_PREFIX/include"
trap 'rm -rf "$work"' EXIT HUP INT TERM
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
(
    cd "$work"
    TERM=dumb "$PDP10_PREFIX/bin/kcc" -S -v=nostats -Pgnu99 -O \
        -x=pdp6 -m=gas $incs -R=v1746-test \
        "$self/daimos-dsh-sixbit-36-v1746.c"
    TERM=dumb "$PDP10_PREFIX/bin/kcc" -S -v=nostats -Pgnu99 -O \
        -x=pdp6 -m=gas $incs -R=v1746-text \
        "$DAIMOS_REPO/userland/dsh/dsh_s6_text.c"
)
cat > "$work/stubs.s" <<'ASSEMBLY'
.text
.globl u_put_s6
u_put_s6: seto 1,
        popj 17,
.bss
.globl __test_exit
__test_exit: .block 1
ASSEMBLY
"$PDP10_PREFIX/bin/p10run" --machine pdp6 --mode deposit \
    --exec-mode step --step-limit 500000 --timeout 30 \
    --workdir "$work/run" --name dsh_sixbit_v1746 \
    --expect __test_exit=0 "$self/daimos-test-crt0.s" \
    "$work/stubs.s" "$work/v1746-test.s" "$work/v1746-text.s" \
    "$DAIMOS_REPO/userland/dsh/dsh_s6_pdp6.s" "$DAIMOS_REPO/userland/dsh/dsh_s6_copy.s" \
    > "$work/run.log" 2>&1 || {
        tail -45 "$work/run.log" >&2
        exit 1
    }
# Retain the original wrong-width negative control, now on the actual
# common native assembly rather than the retired C implementation.
python3 - "$DAIMOS_REPO/userland/dsh/dsh_s6_pdp6.s" "$work/mutant.s" <<'PYMUTANT'
from pathlib import Path
import sys
s = Path(sys.argv[1]).read_text()
needle = 's6_locate:\n        idivi 3,6'
assert s.count(needle) == 1
Path(sys.argv[2]).write_text(s.replace(needle, needle[:-1] + '5'))
PYMUTANT
if "$PDP10_PREFIX/bin/p10run" --machine pdp6 --mode deposit \
    --exec-mode step --step-limit 500000 --timeout 30 \
    --workdir "$work/run-unsafe" --name dsh_sixbit_mutant_v1746 \
    --expect __test_exit=0 "$self/daimos-test-crt0.s" \
    "$work/stubs.s" "$work/v1746-test.s" "$work/v1746-text.s" "$work/mutant.s" "$DAIMOS_REPO/userland/dsh/dsh_s6_copy.s" \
    > "$work/unsafe.log" 2>&1; then
    echo 'DSH SIXBIT v1746: invalid word boundary unexpectedly passed' >&2
    exit 1
fi
grep -q '^FAIL:' "$work/unsafe.log" || {
    tail -35 "$work/unsafe.log" >&2
    exit 1
}
echo 'DSH SIXBIT configured positions, counted conversion and mutant PDP-6: PASS'
