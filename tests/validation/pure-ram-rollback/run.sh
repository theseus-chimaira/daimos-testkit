#!/bin/sh
# Verify all four MM rollback/finalization refusal cases with native KCC.
set -eu
: "${DAIMOS_REPO:?}"
PDP10_PREFIX=${PDP10_PREFIX:-$HOME/cross}
export TMPDIR="${TMPDIR:-$HOME/tmp}" PDP10_PREFIX
testkit=$(CDPATH= cd -- "$(dirname "$0")/../../.." && pwd)
work=$(mktemp -d "$TMPDIR/daimos-pure-rollback-v1395.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
src="$DAIMOS_REPO/system/kernel"
# Exercise the identical RAW failure cases with the optional zero-tail
# branches compiled in as well as with the original RAW-only build.
zero_flags=
case "${PURE_ZERO_TAIL_TEST_V9:-0}" in
    0) ;;
    1) zero_flags=-DDAIMOS_PURE_ZERO_TAIL=1 ;;
    *) echo "invalid PURE_ZERO_TAIL_TEST_V9" >&2; exit 1 ;;
esac
include="-I$src/proc -I$src/core -I$src/mm -I$src/fs -I$src/storage -I$src/modules -I$src/drivers -I$PDP10_PREFIX/include -I$testkit/tests/validation/pure-ram-lifecycle -I$testkit/tests/validation/pure-ram-registryfree -I$testkit/tests/validation/pure-ram-inplace -I$testkit/tests/validation/pure-ram-prefix"
for spec in 'proc_pure_ram DAIMOS_SWAPLESS_PURE_RAM' 'proc_pure_restore DAIMOS_SWAPLESS_PREFIX'; do
    set -- $spec
    if [ "$1" = proc_pure_ram ]; then
        "$PDP10_PREFIX/bin/kcc" -Pgnu99 -O -x=pdp6 -m=gas \
            $zero_flags -D"$2"=1 -Dmm_unpin=mm_unpin_fault_v1395 \
            -Dmm_pure_rebase_pinned=mm_pure_rebase_fault_v1397 \
            $include -S "$src/proc/$1.c" -o "$work/$1.s"
    else
        "$PDP10_PREFIX/bin/kcc" -Pgnu99 -O -x=pdp6 -m=gas \
            -D"$2"=1 $include -S "$src/proc/$1.c" -o "$work/$1.s"
    fi
done
"$PDP10_PREFIX/bin/kcc" -Pgnu99 -O -x=pdp6 -m=gas \
    $zero_flags -DDAIMOS_PURE_FULL=1 \
    -Dmm_unpin=mm_unpin_fault_v1395 -Dmm_free=mm_free_fault_v1395 \
    $include -S "$src/proc/proc_pure_ram_restore.c" \
    -o "$work/proc-pure-restore-v1395.s"
{
    printf '#define DAIMOS_TEST_PURE_ROLLBACK_V1395 1\n'
    cat "$testkit/tests/validation/pure-ram-prefix/test-prefix.c" \
        "$testkit/tests/validation/pure-ram-rollback/test-native.c"
} > "$work/combined-native-v1395.c"
"$PDP10_PREFIX/bin/kcc" -Pgnu99 -O -x=pdp6 -m=gas $include \
    -S "$work/combined-native-v1395.c" \
    -o "$work/test-native-v1395.s"
"$PDP10_PREFIX/bin/p10run" --machine pdp6 --mode deposit \
    --exec-mode go --start 1000 --timeout 30 \
    --workdir "$work/guest" --name pure-rollback-v1395 \
    --expect __test_exit=0 "$testkit/tests/validation/daimos-test-crt0.s" \
    "$work/proc_pure_ram.s" "$work/proc_pure_restore.s" \
    "$work/proc-pure-restore-v1395.s" \
    "$src/mm/mm_pure_rebase.s" "$src/mm/mm_pure_expand.s" \
    "$src/proc/proc_storage_runtime.s" \
    "$src/drivers/device_state.s" "$work/test-native-v1395.s"
echo 'PASS v1395/v1397: native PURE FULL and DROP MM failure isolation'
