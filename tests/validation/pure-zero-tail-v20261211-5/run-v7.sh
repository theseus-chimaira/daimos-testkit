#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}"
PDP10_PREFIX=${PDP10_PREFIX:-$HOME/cross}
export TMPDIR="${TMPDIR:-$HOME/tmp}" PDP10_PREFIX
export PATH="$PDP10_PREFIX/bin:$PATH"
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
base=$(dirname "$here")
src="$DAIMOS_REPO/system/kernel"
work=$(mktemp -d "$TMPDIR/pure-zero-service-v20261211-7.XXXXXX")
echo "Evidence: $work"
inc="-I$src/proc -I$src/core -I$src/mm -I$src/fs -I$src/storage -I$src/modules -I$src/drivers -I$PDP10_PREFIX/include -I$base/pure-ram-lifecycle-v1377 -I$base/pure-ram-registryfree-v1379 -I$base/pure-ram-inplace-v1381 -I$base/pure-ram-prefix-v1384"
flag=-DDAIMOS_PURE_ZERO_TAIL_V20261211_5=1
{
    printf '#define DAIMOS_TEST_PURE_ROLLBACK_V1395 1\n'
    cat "$base/pure-ram-prefix-v1384/test-native-v1384.c"
    printf '\n#define main direct_leaf_main_v7\n'
    cat "$here/test-native-v5.c"
    printf '\n#undef main\n'
    cat "$here/test-service-v7.c"
} > "$work/test.c"
{
    printf '%s\n' '.equ PROC_SWAP_TEXT_SHIFT,026' \
        '.equ PROC_SWAP_TEXT_MASK,037777' '.equ PROC_SWAP_BACKING_OFFSET,0506' \
        '.equ EXEC_USER_ORIGIN,020' '.equ DAIMOS_PURE_ZERO_TAIL_V20261211_5,1'
    cat "$src/proc/proc_pure_packed_detach_v1609.s"
} > "$work/terminal.s"
for compiler in kcc gcc; do
    case "$compiler" in
      kcc) cc="$PDP10_PREFIX/bin/kcc"; opts="-Pgnu99 -O -x=pdp6 -m=gas";;
      gcc) cc="$PDP10_PREFIX/bin/pdp10-dec-none-gcc"; opts="-std=gnu99 -Os -march=pdp6 -mcpu=pdp6";;
    esac
    out="$work/$compiler"
    mkdir -p "$out"
    "$cc" $opts $inc $flag -DDAIMOS_SWAPLESS_PURE_RAM_V1381=1 -S "$src/proc/proc_pure_ram_v1381.c" -o "$out/drop.s"
    "$cc" $opts $inc -DDAIMOS_SWAPLESS_PREFIX_V1384=1 -S "$src/proc/proc_pure_restore_v1384.c" -o "$out/prefix.s"
    "$cc" $opts $inc $flag -DDAIMOS_PURE_FULL_V1391=1 -S "$src/proc/proc_pure_ram_restore_v1391.c" -o "$out/full.s"
    "$cc" $opts $inc $flag -S "$src/proc/proc_pure_service_pdp6_v1612.c" -o "$out/service.s"
    "$cc" $opts $inc $flag -S "$work/test.c" -o "$out/test.s"
    # Same native fixture CRT and real MM range/rebase and mode ASM.
    p10run --machine pdp6 --mode deposit --exec-mode go --start 1000 \
        --timeout 30 --workdir "$out/guest" --name pure-zero-service-v7 \
        --expect __test_exit=0 "$base/daimos-test-crt0-v1.s" \
        "$out/drop.s" "$out/prefix.s" "$out/full.s" "$out/service.s" "$work/terminal.s" \
        "$src/mm/mm_pure_rebase_v1381.s" "$src/mm/mm_pure_expand_v1384.s" \
        "$src/proc/proc_storage_runtime_v30.s" "$src/drivers/device_state.s" \
        "$out/test.s"
    echo "$compiler: MRES reclaim, restore, idle recovery and terminal PASS"
done
