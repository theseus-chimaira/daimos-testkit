; Exercise the actual VFS mutation/write suffix with stubbed leaf calls.
; All values are octal, as in the original PDP-6 assembler source.
        .text
        .globl main
        .globl vfs_readonly
        .globl proc_swap_backing_busy
        .globl fs_provider_reg_call
        .globl pipe_write_words
        .globl kret_neg1
        .globl kconst_3_3
        .globl kconst_4_4
        .globl __test_exit
main:
        movem   17,saved_sp_v46
        movei   1,14
        movem   1,expected_op_v46
        pushj   17,args_v46
        pushj   17,vfs_chmod
        jumpn   1,fail_v46
        came    17,saved_sp_v46
        jrst    fail_v46
        movei   1,11
        movem   1,expected_op_v46
        pushj   17,args_v46
        pushj   17,vfs_unlink
        jumpn   1,fail_v46
        came    17,saved_sp_v46
        jrst    fail_v46
        movei   1,16
        movem   1,expected_op_v46
        pushj   17,args_v46
        pushj   17,vfs_write_words
        jumpn   1,fail_v46
        came    17,saved_sp_v46
        jrst    fail_v46
        movei   1,13
        movem   1,expected_op_v46
        pushj   17,args_v46
        pushj   17,vfs_truncate
        jumpn   1,fail_v46
        came    17,saved_sp_v46
        jrst    fail_v46
        movei   1,1
        movem   1,readonly_v46
        pushj   17,args_v46
        pushj   17,vfs_chmod
        came    1,[-1]
        jrst    fail_v46
        came    17,saved_sp_v46
        jrst    fail_v46
        pushj   17,args_v46
        pushj   17,vfs_write_words
        came    1,[-1]
        jrst    fail_v46
        came    17,saved_sp_v46
        jrst    fail_v46
        setzm   readonly_v46
        movei   1,1
        movem   1,busy_v46
        pushj   17,args_v46
        pushj   17,vfs_write_words
        came    1,[-1]
        jrst    fail_v46
        came    17,saved_sp_v46
        jrst    fail_v46
        move    1,provider_count_v46
        caie    1,4
        jrst    fail_v46
        move    1,swap_count_v46
        caie    1,3
        jrst    fail_v46
        skipn   bad_v46
        jrst    pass_v46
fail_v46:
        movei   1,1
        popj    17,
pass_v46:
        setz    1,
        popj    17,
args_v46:
        move    1,[060000000123]
        movei   2,021
        movei   3,032
        movei   4,043
        popj    17,
vfs_readonly:
        setz    2,
        setz    3,
        move    1,readonly_v46
        popj    17,
proc_swap_backing_busy:
        came    1,[060000000123]
        aos     bad_v46
        aos     swap_count_v46
        setz    2,
        setz    3,
        setz    4,
        move    1,busy_v46
        popj    17,
fs_provider_reg_call:
        came    1,[060000000123]
        jrst    provider_bad_v46
        caie    2,021
        jrst    provider_bad_v46
        caie    3,032
        jrst    provider_bad_v46
        caie    4,043
        jrst    provider_bad_v46
        came    6,expected_op_v46
        jrst    provider_bad_v46
        caie    7,6
        jrst    provider_bad_v46
        aos     provider_count_v46
        setz    1,
        popj    17,
pipe_write_words:
provider_bad_v46:
        aos     bad_v46
kret_neg1:
        seto    1,
        popj    17,
        .data
kconst_3_3: .word 3,,3
kconst_4_4: .word 4,,4
        .bss
saved_sp_v46: .block 1
expected_op_v46: .block 1
readonly_v46: .block 1
busy_v46: .block 1
provider_count_v46: .block 1
swap_count_v46: .block 1
bad_v46: .block 1
__test_exit: .block 1
