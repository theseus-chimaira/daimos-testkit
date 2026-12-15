#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}"
PDP10_PREFIX=${PDP10_PREFIX:-$HOME/cross}
TMPDIR=${TMPDIR:-$HOME/tmp}
export TMPDIR PDP10_PREFIX
testkit=$(CDPATH= cd -- "$(dirname "$0")/../../.." && pwd)
work="$TMPDIR/pure-ram-inplace-native"
mkdir -p "$work"
includes="-I$DAIMOS_REPO/system/kernel/proc -I$DAIMOS_REPO/system/kernel/mm -I$DAIMOS_REPO/system/kernel/core -I$DAIMOS_REPO/system/kernel/fs -I$DAIMOS_REPO/system/kernel/storage -I$DAIMOS_REPO/system/kernel/modules -I$DAIMOS_REPO/system/kernel/drivers -I$PDP10_PREFIX/include -I$testkit/tests/validation/pure-ram-lifecycle -I$testkit/tests/validation/pure-ram-registryfree"
"$PDP10_PREFIX/bin/kcc" -Pgnu99 -O -x=pdp6 -m=gas \
    -DDAIMOS_SWAPLESS_PURE_RAM=1 $includes \
    -S "$DAIMOS_REPO/system/kernel/proc/proc_pure_ram.c" \
    -o "$work/proc_pure_ram.s"
"$PDP10_PREFIX/bin/kcc" -Pgnu99 -O -x=pdp6 -m=gas $includes \
    -S "$testkit/tests/validation/pure-ram-inplace/test-inplace.c" \
    -o "$work/test-inplace.s"
"$PDP10_PREFIX/bin/p10run" --machine pdp6 --mode deposit \
    --exec-mode go --start 1000 --timeout 30 \
    --workdir "$work/guest" --name pure-ram-inplace \
    --expect __test_exit=0 \
    "$testkit/tests/validation/daimos-test-crt0.s" \
    "$work/proc_pure_ram.s" \
    "$DAIMOS_REPO/system/kernel/mm/mm_pure_rebase.s" \
    "$DAIMOS_REPO/system/kernel/proc/proc_storage_runtime.s" \
    "$DAIMOS_REPO/system/kernel/drivers/device_state.s" \
    "$work/test-inplace.s"
