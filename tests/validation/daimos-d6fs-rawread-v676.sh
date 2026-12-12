#!/bin/sh
# Verify the native checker has RO-only, root-only logical-block inspection.
set -eu
: "${DAIMOS_REPO:?}"
python3 - "$DAIMOS_REPO" <<'PY'
from pathlib import Path
import sys
r=Path(sys.argv[1])
s=(r/'system/kernel/proc/syscall_dispatch_pdp6.s').read_text()
h=(r/'system/kernel/proc/syscall.h').read_text()
u=(r/'userland/libc/syscall.s').read_text()
m=(r/'system/kernel/fs/d6fs_runtime.s').read_text()
f=m.split('d6fs_sys_rawread_v20261210_16:',1)[1].split('native_sys_d6fs_read_done:',1)[0]
assert '#define SYS_EXT_D6FS_READ_BLOCK    053U' in h
assert 'caile   5,033' in s or 'caile   5,034' in s
assert '.word   native_sys_brk,,native_sys_d6fs_read_block' in s
assert 'sys_d6fs_rawread_jump_v20261210_16:\n        jrst    kret_neg1' in s
for item in ('file_check_root', 'vfs_namespace_root',
             'vfs_readonly',
             'fs_provider_reg_call'):
    assert item in f, item
assert 'native_sys_map_one' in f or 'native_sys_map_span_v20261210_7' in f
assert 'blockset_write_block' not in f
assert 'dsys_d6fs_read_block:' in u
assert 'movei 1,053' in u
print('daimos-d6fs-rawread-v676: source gate PASS')
PY
