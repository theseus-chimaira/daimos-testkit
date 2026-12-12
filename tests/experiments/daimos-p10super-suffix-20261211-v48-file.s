; Actual source slices; stub file lookup, promotion and event wakeup.
        .text
        .globl main
        .globl __test_exit
        .globl file_find
        .globl file_share_cursor_v142
        .globl proc_wakeup_event
        .globl kret_neg1
        .globl kconst_1_1
main:
        movem   17,saved_sp_v48
        movei   1,1
        movei   2,0400001
        pushj   17,file_dup2_share_v142
        caie    1,1
        jrst    fail_v48
        setom   share_result_v48
        movei   1,1
        movei   2,0400001
        pushj   17,file_dup2_share_v142
        came    1,[-1]
        jrst    fail_v48
        setzm   found_v48
        movei   1,1
        movei   2,0400001
        pushj   17,file_dup2_share_v142
        came    1,[-1]
        jrst    fail_v48
        move    1,share_calls_v48
        caie    1,2
        jrst    fail_v48
        came    17,saved_sp_v48
        jrst    fail_v48
        ; Execute the exact read-result code with its original save frame.
        movei   1,1
        pushj   17,read_wrapper_v48
        caie    1,0101
        jrst    fail_v48
        setz    1,
        pushj   17,read_wrapper_v48
        came    1,[-2]
        jrst    fail_v48
        move    1,[-4]
        pushj   17,read_wrapper_v48
        came    1,[-1]
        jrst    fail_v48
        move    1,cursor_v48
        caie    1,1
        jrst    fail_v48
        came    17,saved_sp_v48
        jrst    fail_v48
        setz    1,
        popj    17,
fail_v48:
        movei   1,1
        popj    17,
read_wrapper_v48:
        push    17,010
        push    17,011
        movei   010,descriptor_v48
        movei   011,cursor_v48
        push    17,[0101]
        jrst    file_readchar_result
file_find:
        move    1,found_v48
        popj    17,
file_share_cursor_v142:
        aos     share_calls_v48
        move    1,share_result_v48
        popj    17,
proc_wakeup_event:
        popj    17,
kret_neg1:
        seto    1,
        popj    17,
        .data
found_v48: .word descriptor_v48
kconst_1_1: .word 1,,1
        .bss
saved_sp_v48: .block 1
share_result_v48: .block 1
share_calls_v48: .block 1
descriptor_v48: .block 1
cursor_v48: .block 1
__test_exit: .block 1
