#!/bin/sh
set -eu
: "${PDP10_PREFIX:?}"
: "${DAIMOS_REPO:?}"
: "${TMPDIR:?}"
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd -P)
work="$TMPDIR/daimos-vfs-symlink-native-v448-$$"
trap 'rm -rf "$work"' EXIT HUP INT TERM
mkdir -p "$work"
"$PDP10_PREFIX/bin/pdp10-dec-none-gcc" -std=c99 -Os -fno-builtin -fno-common -march=pdp6 \
  -I"$DAIMOS_REPO/system/kernel/core" -I"$DAIMOS_REPO/system/kernel/fs" \
  -I"$DAIMOS_REPO/system/kernel/storage" \
  -S "$self/daimos-vfs-symlink-native-v448.c" -o "$work/test.s"
# Link the actual tested leaves, not unrelated provider lifetime paths.
k="$DAIMOS_REPO/system/kernel"
{
    printf '.text\n.globl vfs_create_op\n.globl vfs_readonly\n'
    sed -n '/^        \.globl  vfs_create$/,/^        \.globl  vfs_name_valid$/p' "$k/fs/vfs.s" | sed '$d'
    sed -n '/^        \.globl  vfs_unlink$/,/^        \.globl  vfs_sync$/p' "$k/fs/vfs.s" | sed '$d'
    sed -n '/^vfs_readonly:$/,/^; int vfs_storage_release/p' "$k/fs/vfs.s" | sed '$d'
    sed -n '/^vfs_mount_target_base:$/,$p' "$k/fs/vfs.s" | sed '1i .data\n.globl vfs_mount_target_base\n.globl vfs_mount_root_base\n.globl vfs_mount_limit'
} > "$work/vfs.s"
PDP10_PREFIX="$PDP10_PREFIX" TMPDIR="$work" \
"$PDP10_PREFIX/bin/p10run" --machine pdp6 --mode deposit --exec-mode step \
  --start 1000 --step-limit 1000000 --timeout 15 \
  --workdir "$work/run" --name daimos-vfs-symlink-native-v448 \
  --expect __test_exit=0 \
  "$self/daimos-test-crt0-v1.s" "$work/test.s" \
  "$work/vfs.s" \
  "$DAIMOS_REPO/system/kernel/drivers/device_state.s" \
  "$DAIMOS_REPO/system/kernel/core/ret.s" \
  "$self/daimos-vfs-symlink-native-stubs-v448.s" >/dev/null
printf '%s\n' 'daimos-vfs-symlink-native-v448: PASS'
