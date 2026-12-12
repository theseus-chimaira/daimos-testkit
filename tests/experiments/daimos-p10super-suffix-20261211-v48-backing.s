; Exercise original and folded root-write completion using real patch slot.
        .text
        .globl main
        .globl mfsdev_d6set_reads
        .globl mfsdev_d6set_writes
        .globl mfsdev_storage_errors
        .globl __test_exit
main:
        movem   17,saved_sp_v48
        movei   1,root_stub_v48
        hrrm    1,fs_backing_root_write_jump
        movei   2,7
        movei   3,buffer_v48
        pushj   17,fs_backing_root_write
        jumpn   1,fail_v48
        move    2,mfsdev_d6set_writes
        caie    2,1
        jrst    fail_v48
        skipn   mfsdev_storage_errors+4
        jrst    try_error_v48
        jrst    fail_v48
try_error_v48:
        setom   result_v48
        movei   2,7
        movei   3,buffer_v48
        pushj   17,fs_backing_root_write
        came    1,[-1]
        jrst    fail_v48
        move    2,mfsdev_d6set_writes
        caie    2,1
        jrst    fail_v48
        move    2,mfsdev_storage_errors+4
        caie    2,1
        jrst    fail_v48
        came    17,saved_sp_v48
        jrst    fail_v48
        skipn   mfsdev_d6set_reads
        jrst    pass_v48
fail_v48:
        movei   1,1
        popj    17,
pass_v48:
        setz    1,
        popj    17,
root_stub_v48:
        caie    1,7
        jrst    fail_v48
        caie    2,buffer_v48
        jrst    fail_v48
        move    1,result_v48
        popj    17,
        .bss
saved_sp_v48: .block 1
result_v48: .block 1
buffer_v48: .block 0200
mfsdev_d6set_reads: .block 1
mfsdev_d6set_writes: .block 1
mfsdev_storage_errors: .block 5
__test_exit: .block 1
