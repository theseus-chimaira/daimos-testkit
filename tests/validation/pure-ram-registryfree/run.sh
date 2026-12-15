#!/bin/sh
set -eu
retired=$(CDPATH= cd -- "$(dirname "$0")/../../fixtures/retired-daimos" && pwd)
: "${DAIMOS_REPO:?}"
PDP10_PREFIX=${PDP10_PREFIX:-$HOME/cross}
TMPDIR=${TMPDIR:-$HOME/tmp}
export TMPDIR PDP10_PREFIX
testkit=$(CDPATH= cd -- "$(dirname "$0")/../../.." && pwd)
work="$TMPDIR/pure-ram-registryfree-native"
mkdir -p "$work"
include="-I$retired/system/kernel/proc -I$DAIMOS_REPO/system/kernel/proc -I$DAIMOS_REPO/system/kernel/core -I$DAIMOS_REPO/system/kernel/mm -I$DAIMOS_REPO/system/kernel/fs -I$DAIMOS_REPO/system/kernel/storage -I$DAIMOS_REPO/system/kernel/modules -I$DAIMOS_REPO/system/kernel/drivers -I$PDP10_PREFIX/include -I$testkit/tests/validation/pure-ram-lifecycle"
"$PDP10_PREFIX/bin/kcc" -Pgnu99 -O -x=pdp6 -m=gas \
    -DDAIMOS_SWAPLESS_PURE_RAM_V1379=1 $include \
    -S "$retired/system/kernel/proc/proc_pure_ram_registryfree.c" \
    -o "$work/proc_pure_ram_registryfree.s"
"$PDP10_PREFIX/bin/kcc" -Pgnu99 -O -x=pdp6 -m=gas $include \
    -S "$testkit/tests/validation/pure-ram-registryfree/test-registryfree.c" \
    -o "$work/test-registryfree.s"
"$PDP10_PREFIX/bin/p10run" --machine pdp6 --mode deposit \
    --exec-mode go --start 1000 --timeout 30 \
    --workdir "$work/guest" --name pure-ram-registryfree \
    --expect __test_exit=0 \
    "$testkit/tests/validation/daimos-test-crt0.s" \
    "$work/proc_pure_ram_registryfree.s" \
    "$DAIMOS_REPO/system/kernel/proc/proc_storage_runtime.s" \
    "$DAIMOS_REPO/system/kernel/drivers/device_state.s" \
    "$work/test-registryfree.s"
