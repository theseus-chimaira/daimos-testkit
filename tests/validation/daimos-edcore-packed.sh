#!/bin/sh
# Host exhaustive oracle, then native PDP-6 boundary cases.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/edcore-packed.XXXXXX")
echo "EDCORE diagnostics: $work"
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
src="$DAIMOS_REPO/userland/edcore"
incs="-I$src -I$DAIMOS_REPO/system/kernel/core"
testsrc="$self/daimos-edcore-packed.c"
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror $incs \
    "$testsrc" "$src/edcore_s6.c" "$src/edcore_s6_transform.c" "$src/edcore_a7.c" -o "$work/host"
"$work/host"
echo 'EDCORE packed host exhaustive: PASS'
(
    cd "$work"
    TERM=dumb kcc -S -v=nostats -Pgnu99 -O -x=pdp6 -m=gas \
        -DEDCORE_NATIVE_SMALL $incs -R=edcore-test "$testsrc"
    for format in s6 s6_transform a7; do
        TERM=dumb kcc -S -v=nostats -Pgnu99 -O -x=pdp6 -m=gas \
            $incs -R=edcore-$format "$src/edcore_$format.c"
    done
)
cat > "$work/exit.s" <<'ASM'
.bss
.globl __test_exit
__test_exit: .block 1
ASM
p10run --machine pdp6 --mode deposit --exec-mode go --timeout 180 \
    --workdir "$work/run-kcc" --name edcore_packed \
    --expect __test_exit=0 "$self/daimos-test-crt0.s" \
    "$work/exit.s" "$work/edcore-test.s" "$work/edcore-s6.s" "$work/edcore-s6_transform.s" "$work/edcore-a7.s" \
    > "$work/kcc-run.log" 2>&1 || { tail -45 "$work/kcc-run.log"; exit 1; }
echo 'EDCORE packed KCC PDP-6: PASS'
p10run --machine pdp6 --emulator simh --mode deposit --exec-mode go \
    --timeout 180 --workdir "$work/run-gcc" --name edcore_packed_gcc \
    --gcc-extra -Os --gcc-extra -DEDCORE_NATIVE_SMALL \
    --gcc-extra "-I$src" \
    --gcc-extra "-I$DAIMOS_REPO/system/kernel/core" \
    --expect __test_exit=0 "$self/daimos-test-crt0.s" \
    "$work/exit.s" "$testsrc" "$src/edcore_s6.c" "$src/edcore_s6_transform.c" "$src/edcore_a7.c" \
    > "$work/gcc-run.log" 2>&1 || { tail -45 "$work/gcc-run.log"; exit 1; }
echo 'EDCORE packed GCC PDP-6: PASS'
