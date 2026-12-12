#!/bin/sh
set -eu
: "${PDP10_PREFIX:?}"
: "${DAIMOS_REPO:?}"
: "${TMPDIR:?}"
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd -P)
work="$TMPDIR/daimos-rename-gateway-v466-$$"
trap 'rm -rf "$work"' EXIT HUP INT TERM
mkdir -p "$work"
"$PDP10_PREFIX/bin/pdp10-dec-none-gcc" -std=c99 -Os -fno-builtin -fno-common -march=pdp6 \
  -I"$DAIMOS_REPO/system/kernel/core" -I"$DAIMOS_REPO/system/kernel/fs" \
  -I"$DAIMOS_REPO/system/kernel/storage" \
  -S "$self/daimos-rename-gateway-v466.c" -o "$work/test.s"
{
  printf '%s\n' '.text' 'kconst_14_14: .word 014,,014' '.globl file_rename'
  awk '/^file_rename:$/ {copy=1} /^; int file_chdir/ {copy=0} copy {print}' \
    "$DAIMOS_REPO/system/kernel/fs/file_runtime.s"
} > "$work/rename.s"
{
  printf '%s\n' '.text' '.globl native_sys_two_paths'
  awk '/^native_sys_two_paths:$/ {copy=1} /^; AC6 selects a fixed kernel leaf/ {copy=0} copy {print}' \
    "$DAIMOS_REPO/system/kernel/proc/syscall_dispatch_pdp6.s"
} > "$work/mapper.s"
{
  printf '%s\n' '.globl fs_provider_reg_call' '.globl fs_dtfs_service_jump' \
    '.globl fs_memfs_service_jump' '.globl fs_d6fs_service_jump' \
    '.globl fs_tsfs_service_jump'
  sed -n '/^fs_provider_reg_call:/,/^; KCORE memory-pressure bridge/p' \
    "$DAIMOS_REPO/system/kernel/fs/fs_mres.s" | sed '$d'
} > "$work/gateway.s"
# The isolated native test has a FILE table but no scheduler process
# slot. Supply a stable, nonzero current slot for the gateway contract.
printf '%s\n' '.data' '.globl proc_current_slot' \
  'proc_current_slot: .word 2' \
  '.globl fs_provider_wait_event_v917' \
  'fs_provider_wait_event_v917: .word 1' >> "$work/gateway.s"
sed -n '/^[[:space:]]*\.globl mfsdev_lookup/,$p' \
  "$self/daimos-vfs-stat-frame-stubs-v1.s" > "$work/dependencies.s"
PDP10_PREFIX="$PDP10_PREFIX" TMPDIR="$work" \
"$PDP10_PREFIX/bin/p10run" --machine pdp6 --mode deposit --exec-mode step \
  --start 1000 --step-limit 1000000 --timeout 20 \
  --workdir "$work/run" --name daimos-rename-gateway-v466 \
  --expect __test_exit=0 \
  "$self/daimos-test-crt0-v1.s" "$work/test.s" "$work/rename.s" "$work/mapper.s" \
  "$DAIMOS_REPO/system/kernel/fs/vfs.s" \
  "$DAIMOS_REPO/system/kernel/drivers/device_state.s" \
  "$DAIMOS_REPO/system/kernel/core/ret.s" \
  "$work/dependencies.s" "$work/gateway.s" \
  "$self/daimos-rename-gateway-v466.s" >/dev/null
printf '%s\n' 'daimos-rename-gateway-v466: PASS'
