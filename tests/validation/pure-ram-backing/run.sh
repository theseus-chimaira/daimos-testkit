#!/bin/sh
# Execute the real v1379 registry-free PURE transaction against the
# unchanged resident PDP-6 executable vnode/mount busy scans.
set -eu
retired=$(CDPATH= cd -- "$(dirname "$0")/../../fixtures/retired-daimos" && pwd)
: "${DAIMOS_REPO:?}"
PDP10_PREFIX=${PDP10_PREFIX:-$HOME/cross}
TMPDIR=${TMPDIR:-$HOME/tmp}
export TMPDIR PDP10_PREFIX
testkit=$(CDPATH= cd -- "$(dirname "$0")/../../.." && pwd)
work="$TMPDIR/pure-ram-backing-native"
mkdir -p "$work"
include="-I$retired/system/kernel/proc -I$DAIMOS_REPO/system/kernel/proc -I$DAIMOS_REPO/system/kernel/core -I$DAIMOS_REPO/system/kernel/mm -I$DAIMOS_REPO/system/kernel/fs -I$DAIMOS_REPO/system/kernel/storage -I$DAIMOS_REPO/system/kernel/modules -I$DAIMOS_REPO/system/kernel/drivers -I$PDP10_PREFIX/include -I$testkit/tests/validation/pure-ram-lifecycle"
"$PDP10_PREFIX/bin/kcc" -Pgnu99 -O -x=pdp6 -m=gas \
    -DDAIMOS_SWAPLESS_PURE_RAM_V1379=1 $include \
    -S "$retired/system/kernel/proc/proc_pure_ram_registryfree.c" \
    -o "$work/proc_pure_ram_registryfree.s"
"$PDP10_PREFIX/bin/kcc" -Pgnu99 -O -x=pdp6 -m=gas \
    -DDAIMOS_TEST_FIXTURE_NO_MAIN=1 -DDAIMOS_TEST_NO_LAYOUT_V1380=1 \
    -Dproc_pure_ram_drop_v1377=proc_pure_ram_drop_v1379 \
    -Dproc_pure_ram_restore_v1377=proc_pure_ram_restore_v1379 \
    -Dproc_pure_ram_discard_v1377=proc_pure_ram_discard_v1379 \
    $include -S \
    "$testkit/tests/validation/pure-ram-backing-registry/test-backing.c" \
    -o "$work/test-native-v1380.s"
{
    printf '.text\n'
    printf '.globl proc_swap_backing_busy\n.globl proc_swap_mount_busy\n'
    printf '.equ PROC_SWAP_BACKING_OFFSET,0506\n'
    printf '.equ PROC_SWAP_MOUNT_SHIFT,022\n'
    printf '.equ PROC_SWAP_TEXT_SHIFT,026\n'
    printf '.equ PROC_SWAP_TEXT_MASK,037777\n'
    sed -n '/^proc_swap_backing_busy:$/,$p' \
        "$DAIMOS_REPO/system/kernel/proc/proc_pure_backing_pdp6.s"
 printf '.bss\n.globl proc_exec_resv_head\nproc_exec_resv_head: .block 1\n'
} > "$work/pure-backing-guards-v1380.s"
"$PDP10_PREFIX/bin/p10run" --machine pdp6 --mode deposit \
    --exec-mode go --start 1000 --timeout 30 \
    --workdir "$work/guest" --name pure-ram-backing \
    --expect __test_exit=0 \
    --examine guard_checks_v1378 --examine free_checks_v1378 \
    "$testkit/tests/validation/daimos-test-crt0.s" \
    "$work/proc_pure_ram_registryfree.s" \
    "$DAIMOS_REPO/system/kernel/proc/proc_storage_runtime.s" \
    "$DAIMOS_REPO/system/kernel/drivers/device_state.s" \
    "$testkit/tests/validation/pure-ram-backing/invariant.s" \
    "$work/pure-backing-guards-v1380.s" \
    "$work/test-native-v1380.s"
