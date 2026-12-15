#!/bin/sh
set -eu
retired=$(CDPATH= cd -- "$(dirname "$0")/../../fixtures/retired-daimos" && pwd)
: "${DAIMOS_REPO:?}"
PDP10_PREFIX=${PDP10_PREFIX:-$HOME/cross}
TMPDIR=${TMPDIR:-$HOME/tmp}
export TMPDIR PDP10_PREFIX
testkit=$(CDPATH= cd -- "$(dirname "$0")/../../.." && pwd)
work="$TMPDIR/pure-ram-lifecycle-native"
mkdir -p "$work"
include="-I$retired/system/kernel/proc -I$DAIMOS_REPO/system/kernel/proc -I$DAIMOS_REPO/system/kernel/core -I$DAIMOS_REPO/system/kernel/mm -I$DAIMOS_REPO/system/kernel/fs -I$DAIMOS_REPO/system/kernel/storage -I$DAIMOS_REPO/system/kernel/modules -I$DAIMOS_REPO/system/kernel/drivers -I$PDP10_PREFIX/include"
for name in proc_pure_ram_registry proc_storage_map \
    proc_packed_layout proc_packed_owner; do
    # Deliberately split common include arguments here for KCC.
    source="$DAIMOS_REPO/system/kernel/proc/$name.c"
    if [ "$name" = proc_pure_ram_registry ]; then source="$retired/system/kernel/proc/proc_pure_ram_registry.c"; fi
    "$PDP10_PREFIX/bin/kcc" -Pgnu99 -O -x=pdp6 -m=gas \
        -DDAIMOS_SWAPLESS_PURE_RAM_V1377=1 $include \
        -S "$source" \
        -o "$work/$name.s"
done
"$PDP10_PREFIX/bin/kcc" -Pgnu99 -O -x=pdp6 -m=gas $include \
    -S "$testkit/tests/validation/pure-ram-lifecycle/test-lifecycle.c" \
    -o "$work/test-lifecycle.s"
"$PDP10_PREFIX/bin/p10run" --machine pdp6 --mode deposit \
    --exec-mode go --start 1000 --timeout 30 \
    --workdir "$work/guest" --name pure-ram-lifecycle \
    --expect __test_exit=0 \
    "$testkit/tests/validation/daimos-test-crt0.s" \
    "$work/proc_pure_ram_registry.s" \
    "$work/proc_storage_map.s" \
    "$work/proc_packed_layout.s" \
    "$work/proc_packed_owner.s" \
    "$work/test-lifecycle.s"
