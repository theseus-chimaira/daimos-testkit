; Execute production syscall leaves and actual VM mapping helpers.
; Provider mocks record the native ABI at the device boundary only.
        .text
        .globl test_logctl_v7
        .globl test_storagectl_v7
        .globl test_dtc_read_v7
        .globl test_dtc_write_v7
        .globl test_bind_v7
test_logctl_v7:
        move    4,3
        move    3,2
        move    2,1
        jrst    native_sys_logctl
test_storagectl_v7:
        move    2,1
        jrst    native_sys_storagectl
test_dtc_read_v7:
        move    4,3
        move    3,2
        move    2,1
        jrst    sys_dtc_read_block_jump
test_dtc_write_v7:
        move    4,3
        move    3,2
        move    2,1
        jrst    sys_dtc_write_block_jump
test_bind_v7:
        movei   1,logstore_mres_dispatch
        hrrm    1,sys_logstore_call_0
        hrrm    1,sys_logstore_call_1
        movei   1,mtc_service
        hrrm    1,sys_mtc_call_1
        movei   1,logstore_sys_ops_v20261210_7
        hrrm    1,sys_logstore_ops_v20261210_7
        movei   1,tape_sys_mtc_ops_v20261210_7
        hrrm    1,sys_mtc_ops_v20261210_7
        movei   1,tape_sys_dtc_read_block
        hrrm    1,sys_dtc_read_block_jump
        movei   1,tape_sys_dtc_write_block
        hrrm    1,sys_dtc_write_block_jump
        popj    17,

        .globl file_current_cred
file_current_cred:
        move    6,test_cred_v7
        popj    17,

        .globl logstore_mres_dispatch
logstore_mres_dispatch:
        movei   0,1
        movem   0,test_service_v7
        pushj   17,test_record_v7
        caie    5,1
        jrst    test_return_v7
        movei   1,0101
        movei   2,0102
        movei   3,0103
        popj    17,
        .globl mtc_service
mtc_service:
        movei   0,2
        movem   0,test_service_v7
        pushj   17,test_record_v7
        caie    4,1
        jrst    test_return_v7
        movei   1,0104
        popj    17,
        .globl dtc_read_block
dtc_read_block:
        movei   0,3
        jrst    test_dtc_common_v7
        .globl dtc_write_block
dtc_write_block:
        movei   0,4
test_dtc_common_v7:
        movem   0,test_service_v7
        pushj   17,test_record_v7
test_return_v7:
        move    1,test_result_v7
        popj    17,
test_record_v7:
        aos     test_calls_v7
        movem   1,test_args_v7
        movem   2,test_args_v7+1
        movem   3,test_args_v7+2
        movem   4,test_args_v7+3
        movem   5,test_args_v7+4
        move    0,test_uarea_v7+024
        movem   0,test_mapping_v7
        popj    17,
        .data
        .globl vm_pdp6_apr
vm_pdp6_apr: .word 0,,test_area_v7
        .globl proc_current_ptr
proc_current_ptr: .word test_desc_v7
test_desc_v7: .word test_uarea_v7,,0
        .bss
        .globl test_area_v7
        .globl test_uarea_v7
        .globl test_cred_v7
        .globl test_result_v7
        .globl test_calls_v7
        .globl test_args_v7
        .globl test_mapping_v7
        .globl test_service_v7
        .globl backstore_enabled
        .globl __test_exit
test_area_v7: .block 02000
test_uarea_v7: .block 025
test_cred_v7: .block 1
test_result_v7: .block 1
test_calls_v7: .block 1
test_args_v7: .block 5
test_mapping_v7: .block 1
test_service_v7: .block 1
backstore_enabled: .block 1
__test_exit: .block 1

        .text
        .globl test_dtfs_mount_v20261210_16
        .globl test_d6fs_mount_v20261210_16
        .globl test_d6fs_rawread_v20261210_16
        .globl test_bind_fs_v20261210_16
test_dtfs_mount_v20261210_16:
        jrst    sys_dtfs_mount_jump
test_d6fs_mount_v20261210_16:
        move    4,3
        move    3,2
        move    2,1
        jrst    sys_d6fs_mount_jump_v20261210_16
test_d6fs_rawread_v20261210_16:
        move    3,2
        move    2,1
        jrst    sys_d6fs_rawread_jump_v20261210_16
test_bind_fs_v20261210_16:
        movei   1,dtfs_sys_mount_v20261210_16
        hrrm    1,sys_dtfs_mount_jump
        movei   1,d6fs_sys_mount_v20261210_16
        hrrm    1,sys_d6fs_mount_jump_v20261210_16
        movei   1,d6fs_sys_rawread_v20261210_16
        hrrm    1,sys_d6fs_rawread_jump_v20261210_16
        popj    17,

; Controlled pathname and stat provider boundaries. The production
; lookup wrapper and VM hold/release are exercised, including failure.
        .globl file_lookup_path
file_lookup_path:
        move    3,(1)
        caie    3,0123
        jrst    kret_neg1
        move    3,[060102000007]
        movem   3,(2)
        jrst    kret_zero
        .globl vfs_stat
vfs_stat:
        move    1,test_stat_type_v20261210_16
        jumpl   1,kret_neg1
        movem   1,(2)
        move    1,test_owner_v21
        movem   1,4(2)
        jrst    kret_zero
        .globl fs_provider_reg_call
fs_provider_reg_call:
        movem   6,test_op_v20261210_16
        movem   7,test_provider_v20261210_16
        movei   0,5
        movem   0,test_service_v7
        pushj   17,test_record_v7
        cain    6,022
        movem   1,(4)                 ; provider uses nonnull root scratch
        jrst    test_return_v7
        .globl dtfs_mount_unit
dtfs_mount_unit:
        movei   0,6
        movem   0,test_service_v7
        pushj   17,test_record_v7
        movem   2,(4)
        jrst    test_return_v7
        .data
        .globl vfs_namespace_root
        .globl vfs_mount_limit
        .globl vfs_mount_root_base
        .globl vfs_mount_policy
        .globl test_stat_type_v20261210_16
        .globl test_op_v20261210_16
        .globl test_provider_v20261210_16
vfs_namespace_root: .word 060101000000
vfs_mount_limit: .word 1
vfs_mount_root_base: .word test_root_v20261210_16
test_root_v20261210_16: .word 060101000000
vfs_mount_policy: .word 1
test_stat_type_v20261210_16: .word 1
test_op_v20261210_16: .word 0
test_provider_v20261210_16: .word 0

        .text
        .globl native_sys_chmod
        .globl test_utime_v21
        .globl test_chown_v21
        .globl test_memfs_mount_v21
        .globl vfs_chmod
        .globl vfs_utime
        .globl vfs_chown
test_utime_v21:
        move    3,2
        move    2,1
        jrst    native_sys_utime
test_chown_v21:
        move    4,3
        move    3,2
        move    2,1
        jrst    native_sys_chown
test_memfs_mount_v21:
        move    4,3
        move    3,2
        move    2,1
        jrst    native_sys_memfs_mount
vfs_chmod:
        movei   0,7
        jrst    test_mutate_v21
vfs_utime:
        movei   0,010
        jrst    test_mutate_v21
vfs_chown:
        movei   0,011
test_mutate_v21:
        movem   0,test_service_v7
        pushj   17,test_record_v7
        jrst    test_return_v7
        .data
        .globl test_owner_v21
test_owner_v21: .word 1

        .text
        .globl test_map_first_v23
        .globl test_map_pair_v23
        .globl test_map_second_v23
        .globl test_record_map_v23
        .globl file_write_words
test_map_first_v23:
        movei   6,test_map_leaf_v23
        jrst    native_sys_map_call_v20261210_23
test_map_pair_v23:
        movei   6,test_map_leaf_v23
        jrst    native_sys_map_pair_call_v20261210_23
test_map_second_v23:
        movei   6,test_map_leaf_v23
        jrst    native_sys_map_second_call_v20261210_23
test_record_map_v23:
        move    6,1
        move    7,3
        jrst    native_sys_record_map_v172
file_write_words:
test_map_leaf_v23:
        pushj   17,test_record_v7
        setom   6                      ; target selector is scratch after call
        jrst    test_return_v7

        .text
        .globl test_read_mapped_v33
        .globl test_write_mapped_v33
        .globl test_tty_read_v33
        .globl test_pipe_read_v33
        .globl file_read_words
test_read_mapped_v33:
        move    6,1
        move    7,3
        jrst    native_sys_read_words_mapped
test_write_mapped_v33:
        move    6,1
        move    7,3
        jrst    native_sys_write_words_mapped
test_tty_read_v33:
        move    6,1
        move    7,3
        jrst    native_sys_tty_read_words
test_pipe_read_v33:
        move    6,1
        move    7,3
        jrst    native_sys_pipe_read_words
file_read_words:
        movei   0,012
        movem   0,test_service_v7
        pushj   17,test_record_v7
        move    1,test_result_v7
        jumple  1,read_return_v33
        ; Controlled provider moves the VM before returning a staged read.
        move    0,[012345670123]
        movem   0,(2)
        move    0,[-1]
        movem   0,1(2)
        skipn   test_remap_v33
        jrst    read_return_v33
        movei   0,test_area_v7+0100
        hrrm    0,vm_pdp6_apr
read_return_v33:
        setom   4
        setom   5
        setom   6
        setom   7
        popj    17,
        .bss
        .globl test_remap_v33
test_remap_v33: .block 1
