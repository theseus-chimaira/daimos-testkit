#!/usr/bin/env python3
"""v963: live lookup/attach and VFS PURE lifetime source contract.

Non-mutating source audit; the sibling v961/v962 native tests execute the
production guards and a separate 256K guest checks boot integration.
"""
from pathlib import Path
import sys
root = Path(sys.argv[1]) / 'system/kernel'
exec_load = (root/'proc/exec_load.s').read_text()
attach = (root/'proc/proc_pure_attach.c').read_text()
vfs = (root/'fs/vfs.s').read_text()
guards = (root/'proc/proc_pure_backing_pdp6.s').read_text()

def ordered(source, *items):
    cursor = -1
    for item in items:
        cursor = source.find(item, cursor + 1)
        assert cursor >= 0, 'missing or unordered: ' + item

def within(source, begin, end):
    assert source.count(begin) == 1
    return source.split(begin, 1)[1].split(end, 1)[0]

load = within(exec_load, '\nexec_load_process:', '\nexec_load_vm_fail:')
ordered(load, 'pushj   17,file_lookup_path', 'pushj   17,vfs_stat',
        'pushj   17,file_check_access', 'pushj   17,vfs_read_words',
        'pushj   17,vm_space_load_file', 'exec_load_attach:',
        'pushj   17,proc_swap_attach')
ordered(attach, 'provider = VFS_PROVIDER(backing);',
        'mount = VFS_MOUNT_ID(backing);',
        'kind = VFS_LOCAL_KIND(backing);',
        'VFS_PROVIDER(vfs_mount_root_base[mount - 1U]) != provider',
        'VFS_MOUNT_ID(vfs_mount_root_base[mount - 1U]) != mount',
        'proc_swap_records[slot].state = packed;')
lookup = within(vfs, '\nvfs_lookup:', '\n; int vfs_readdir(')
ordered(lookup, 'vfs_lookup_provider:', 'pushj   17,fs_provider_reg_call',
        'vfs_lookup_return:', 'pushj   17,vfs_lookup_resolve_mount')
unmount = within(vfs, '\nvfs_unmount:', '\nvfs_mount_retire_slot:')
ordered(unmount, 'pushj   17,vfs_unmount_owner_check_v1523',
        'jumpn   1,vfs_unmount_fail', 'pushj   17,vfs_dtfs_quiesce_begin_v1562',
        'pushj   17,vfs_sync')
owner = within(vfs, '\nvfs_unmount_owner_check_v1523:', '\nvfs_unmount_owner_return_v1523:')
ordered(owner, 'pushj   17,pipe_fifo_mount_busy',
        'pushj   17,proc_swap_mount_busy',
        'jumpn   1,vfs_unmount_owner_return_v1523',
        'pushj   17,file_mount_busy_v1523')
write = within(vfs, '\nvfs_write_guard_v449:', '\nvfs_write_words_ro:')
ordered(write, 'pushj   17,proc_swap_backing_busy',
        'jumpn   1,vfs_write_words_ro', 'jrst    fs_provider_reg_call')
body = guards.split('proc_owner_scan_v20261210_11:', 1)[1]
assert 'jrst    proc_owner_scan_v20261210_11' in guards.split('proc_swap_backing_busy:',1)[1].split('proc_swap_mount_busy:',1)[0]
assert 'proc_owner_scan_v20261210_11:' in guards.split('proc_swap_mount_busy:',1)[1]
ordered(body, 'proc_owner_loop_v20261210_11:', 'proc_swap_records',
        'proc_owner_stable_v20261210_11:', 'proc_swap_records',
        'PROC_SWAP_BACKING_OFFSET(1)', 'proc_owner_record_v20261210_11:')
print('v963: VFS lookup, live root attach, mount and write lifetime contract PASS')
