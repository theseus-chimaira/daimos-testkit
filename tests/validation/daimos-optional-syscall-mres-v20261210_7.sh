#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
k="$DAIMOS_REPO/system/kernel"
work=$(mktemp -d "$TMPDIR/optional-syscall-v20261210_7.XXXXXX")
trap 'if test "${KEEP_TEST:-0}" = 1; then echo "Evidence: $work"; else rm -rf "$work"; fi' EXIT
python3 - "$k" "$work/leaves.s" <<'PY'
import sys
from pathlib import Path
k=Path(sys.argv[1]); s=(k/'proc/syscall_dispatch_pdp6.s').read_text()
v=(k/'proc/vm_pdp6.s').read_text(); f=(k/'fs/file_runtime.s').read_text()
def take(source, a, b):
    i=source.index(a); return source[i:source.index(b,i)]
parts=['.text\n.globl native_sys_logctl\n.globl native_sys_storagectl\n.globl native_sys_map_one\n.globl file_check_root\n.globl vm_user_words\n.globl vm_user_mapping_hold\n.globl vm_user_mapping_release\n',
       take(s,'native_sys_map_one:', '%L66:'),
       '.globl native_sys_map_call_v20261210_23\n.globl native_sys_map_pair_call_v20261210_23\n.globl native_sys_map_second_call_v20261210_23\n.globl native_sys_record_map_v172\n'+take(s,'native_sys_two_paths:', '%L90:'),
       '.globl native_sys_read_words_mapped\n.globl native_sys_write_words_mapped\n.globl native_sys_tty_read_words\n.globl native_sys_pipe_read_words\n'+take(s,'native_sys_read_words_mapped:', '%L86:'),
       take(s,'native_sys_write_words_mapped:', 'native_sys_write_words_zero:'),
       take(s,'native_sys_tty_read_words:', 'native_sys_pipe_write_words:'),
       take((k/'fs/fs_mres.s').read_text(),'        .globl  fs_copy_words','        .globl  fs_move_words'),
       take(s,'native_sys_storagectl:', 'native_sys_mkfifo:'),
       take(s,'native_sys_logctl:', '; EXEC AC2 points'),
       take(s,'        .globl  sys_dtc_read_block_jump','; Root-only MEMFS mount'),
       take(v,'vm_user_words:', '/** @brief Program the PDP-6 APR'),
       take(f,'file_check_root:', '        .globl  file_path_char'),
       take(s,'        .globl  native_sys_lookup_user_path','native_sys_chmod:'),
       '.globl native_sys_chmod\n.globl native_sys_utime\n.globl native_sys_chown\n.globl native_sys_memfs_mount\n'+take(s,'native_sys_chmod:', 'native_sys_dtfs_format:'),
       take(s,'native_sys_dtfs_mount:', 'native_sys_unmount:'),
       take(s,'native_sys_memfs_mount:', '        .globl  sys_d6fs_mount_jump'),
       take(s,'native_sys_chown:', 'native_sys_rmdir:'),
       take(s,'native_sys_utime:', 'native_sys_sleep:'),
       take(s,'        .globl  sys_d6fs_rawread_jump_v20261210_16','; AC2 is zero to query'),
       take(s,'        .globl  sys_d6fs_mount_jump_v20261210_16','native_sys_dup2:'),
       take((k/'fs/vfs.s').read_text(),'        .globl  vfs_readonly','; int vfs_storage_release'),
       '        .globl  d6fs_sys_rawread_v20261210_16'+(k/'fs/d6fs_runtime.s').read_text().split('        .globl  d6fs_sys_rawread_v20261210_16',1)[1],
       '; Decode a literal /DEV/DTC0'+(k/'fs/dtfs_runtime.s').read_text().split('; Decode a literal /DEV/DTC0',1)[1]]
Path(sys.argv[2]).write_text('\n'.join(parts))
PY
"$PDP10_PREFIX/bin/pdp10-dec-none-gcc" -std=c99 -Os -march=pdp6 -S \
    "$here/daimos-optional-syscall-mres-v20261210_7.c" -o "$work/oracle.s"
"$PDP10_PREFIX/bin/p10run" --machine "${DAIMOS_OPTIONAL_SYSCALL_CPU_V33:-pdp6}" --mode deposit --exec-mode step \
    --start 1000 --step-limit 240000 --timeout 20 --workdir "$work/run" \
    --name optional-syscall-v20261210_7 --expect __test_exit=0 \
    "$here/daimos-test-crt0-v1.s" "$work/oracle.s" "$work/leaves.s" \
    "$here/daimos-optional-syscall-mres-v20261210_7.s" \
    "$k/drivers/tape_syscall_v20261210_7.s" "$k/storage/logstore_syscall_v20261210_7.s" \
    "$k/core/ret.s" > "$work/log" 2>&1 || { tail -60 "$work/log" >&2; exit 1; }
echo 'Optional MRES syscall ABI: 83 checks, absent and installed services, span bounds, privilege, return and mapping ownership PASS'
