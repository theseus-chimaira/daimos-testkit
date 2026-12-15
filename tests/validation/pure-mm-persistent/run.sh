#!/bin/sh
# Native PDP-6 original MM pin/rebase precommit fault and recovery.
set -eu
: "${DAIMOS_REPO:?DAIMOS source worktree required}"
TMPDIR=${TMPDIR:-$HOME/tmp}
PDP10_PREFIX=${PDP10_PREFIX:-$HOME/cross}
export TMPDIR PDP10_PREFIX
mkdir -p "$TMPDIR"
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
testkit=$(CDPATH= cd -- "$here/../../.." && pwd)
src="$DAIMOS_REPO/system/kernel"
work=$(mktemp -d "$TMPDIR/daimos-pure-mm-persistent.XXXXXX")
trap 'echo "v1679 native evidence: $work"' EXIT HUP INT TERM
inc="-I$src/proc -I$src/mm -I$src/core -I$src/fs -I$src/storage -I$src/modules -I$src/drivers -I$PDP10_PREFIX/include -I$testkit/tests/validation/pure-ram-lifecycle -I$testkit/tests/validation/pure-ram-registryfree -I$testkit/tests/validation/pure-ram-inplace"

sh "$testkit/tests/validation/pure-full-commit-v1654/run-v1654.sh" >"$work/v1654-baseline.log" 2>&1
sh "$testkit/tests/validation/pure-service-v1612/run-v1612.sh" >"$work/v1612-baseline.log" 2>&1
echo 'v1658: original FULL fault and source-linked service baselines PASS'

for spec in \
    'proc_pure_ram DAIMOS_SWAPLESS_PURE_RAM' \
    'proc_pure_restore DAIMOS_SWAPLESS_PREFIX' \
    'proc_pure_ram_restore DAIMOS_PURE_FULL'; do
    set -- $spec
    extra=
    if [ "$1" = proc_pure_ram ]; then
        extra='-Dmm_unpin=mm_unpin_fault_v1677 -Dmm_pin=mm_pin_fault_v1678 -Dmm_pure_rebase_pinned=mm_pure_rebase_fault_v1678'
    fi
    "$PDP10_PREFIX/bin/kcc" -Pgnu99 -O -x=pdp6 -m=gas \
        -D"$2"=1 $extra $inc -S "$src/proc/$1.c" \
        -o "$work/$1.s" >"$work/$1.log" 2>&1 || {
        cat "$work/$1.log" >&2
        exit 1
    }
done
"$PDP10_PREFIX/bin/kcc" -Pgnu99 -O -x=pdp6 -m=gas $inc \
    -S "$src/proc/proc_pure_service_pdp6.c" \
    -o "$work/service.s" >"$work/service.log" 2>&1 || {
    cat "$work/service.log" >&2
    exit 1
}
{
    printf '#define DAIMOS_TEST_PURE_ROLLBACK_V1395 1\n'
    cat "$testkit/tests/validation/pure-ram-prefix/test-prefix.c"
    printf '#define main baseline_main_v1658\n'
    printf '#define exec_image_prefix_backing exec_image_prefix_fixture_v1611\n'
    cat "$testkit/tests/validation/pure-service-v1611/test-native-v1611.c"
    printf '#undef exec_image_prefix_backing\n'
    printf '#undef main\n'
    printf '#define main baseline_main_v1677\n'
    cat "$testkit/tests/validation/pure-mm-owner-v1658/test-native-v1658.c"
    printf '#undef main\n'
    printf '#define main baseline_main_v1678\n'
    cat "$testkit/tests/validation/pure-pi6-fault-pressure-v1677/test-native-v1677.c"
    printf '#undef main\n'
    printf '#define main baseline_main_v1679\n'
    cat "$testkit/tests/validation/pure-mm-precommit/test-native.c"
    printf '#undef main\n'
    cat "$here/test-native.c"
} >"$work/test.c"
"$PDP10_PREFIX/bin/kcc" -Pgnu99 -O -x=pdp6 -m=gas \
    -DDAIMOS_TEST_PURE_SERVICE_V1612=1 \
    -Dproc_pure_mres_reclaim_v1611=proc_pure_mres_reclaim \
    -Dproc_pure_mres_service_v1611=proc_pure_mres_service \
    $inc -S "$work/test.c" -o "$work/test.s" \
    >"$work/test.log" 2>&1 || {
    cat "$work/test.log" >&2
    exit 1
}

run_guest() {
    name=$1
    mmfile=$2
    target=$3
    drop=${4:-$work/proc_pure_ram.s}
    service=${5:-$work/service.s}
    mkdir -p "$work/$name"
    "$PDP10_PREFIX/bin/p10run" --machine pdp6 --mode deposit \
        --exec-mode go --start 1000 --timeout 30 \
        --workdir "$work/$name" --name "$name" --expect __test_exit=0 \
        "$testkit/tests/validation/daimos-test-crt0.s" \
        "$drop" \
        "$work/proc_pure_restore.s" \
        "$work/proc_pure_ram_restore.s" \
        "$service" \
        "$src/mm/mm_pure_rebase.s" \
        "$mmfile" \
        "$src/proc/proc_storage_runtime.s" \
        "$src/drivers/device_state.s" \
        "$work/test.s" >"$target" 2>&1
}

run_guest pure-mm-persistent "$src/mm/mm_pure_expand.s" \
    "$work/native-pass.log" || {
    tail -90 "$work/native-pass.log" >&2
    exit 1
}
echo 'PASS v1679: four genuine MM refusals per owner, healthy bystander and retry'

# Two original source regressions must fail in the *new* repeated-refusal
# oracle, with exact distinct native guest codes rather than a timeout.
python3 "$testkit/tests/lib/pure-precommit-mutants.py" \
    "$src/proc/proc_pure_ram.c" "$src/proc/proc_pure_service_pdp6.c" \
    "$work/unsafe-drop-v1679.c" "$work/unsafe-service-v1679.c" apr
"$PDP10_PREFIX/bin/kcc" -Pgnu99 -O -x=pdp6 -m=gas \
    -DDAIMOS_SWAPLESS_PURE_RAM=1 \
    -Dmm_unpin=mm_unpin_fault_v1677 \
    -Dmm_pin=mm_pin_fault_v1678 \
    -Dmm_pure_rebase_pinned=mm_pure_rebase_fault_v1678 \
    $inc -S "$work/unsafe-drop-v1679.c" -o "$work/unsafe-drop-v1679.s" \
    >"$work/unsafe-drop-build.log" 2>&1 || {
    cat "$work/unsafe-drop-build.log" >&2; exit 1;
}
"$PDP10_PREFIX/bin/kcc" -Pgnu99 -O -x=pdp6 -m=gas $inc \
    -S "$work/unsafe-service-v1679.c" \
    -o "$work/unsafe-service-v1679.s" \
    >"$work/unsafe-service-build.log" 2>&1 || {
    cat "$work/unsafe-service-build.log" >&2; exit 1;
}
if run_guest unsafe-leaked-pin-v1679 "$src/mm/mm_pure_expand.s" \
    "$work/unsafe-leaked-pin.log" "$work/unsafe-drop-v1679.s" \
    "$work/service.s"; then
    echo 'FAIL v1679: persistent source pin leak survived' >&2; exit 1
fi
if ! grep -q '^FAIL: __test_exit: got 000000003201 ' \
    "$work/unsafe-leaked-pin.log"; then
    tail -65 "$work/unsafe-leaked-pin.log" >&2
    echo 'FAIL v1679: pin leak did not fail rebase case 2' >&2; exit 1
fi
echo 'PASS v1679: executed source pin-leak mutant rejected at case 2'
if run_guest unsafe-resident-apr-v1679 \
    "$src/mm/mm_pure_expand.s" \
    "$work/unsafe-resident-apr.log" \
    "$work/proc_pure_ram.s" "$work/unsafe-service-v1679.s"; then
    echo 'FAIL v1679: corrupt RESIDENT APR survived' >&2; exit 1
fi
if ! grep -q '^FAIL: __test_exit: got 000000003101 ' \
    "$work/unsafe-resident-apr.log"; then
    tail -65 "$work/unsafe-resident-apr.log" >&2
    echo 'FAIL v1679: unsafe APR mutation not caught by case 1' >&2; exit 1
fi
echo 'PASS v1679: executed premature APR clear mutant rejected at case 1'
