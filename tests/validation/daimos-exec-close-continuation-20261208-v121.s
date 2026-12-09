; Actual EXEC dispatcher and selective FILE close loop are linked here.
; Provider boundary simulates a sleep overwriting saved AC0..AC4 and a
; close refusal. Verify the private stack carries the new startup vector.
        .text
        .globl main
main:
        setzm   mode
        pushj   17,setup
        move    1,[1,,5]
        movem   1,launch
        setzm   launch+1
        movei   2,launch
        pushj   17,invoke
        skipn   entered
        jrst    fail1
        skipe   calls
        jrst    fail1
        skipn   files+6
        jrst    fail1
        pushj   17,setup
        move    1,[2,,5]
        movem   1,launch
        move    1,[0100050,,0]         ; FD 15, 5 (absent), 3
        ; 16-bit mask: octal 0100050
        movem   1,launch+1
        movei   2,launch
        pushj   17,invoke
        skipn   entered
        jrst    fail2
        skipn   vector_ok
        jrst    fail3
        move    1,calls
        caie    1,2
        jrst    fail4
        skipe   files+6
        jrst    fail4
        skipe   files+036
        jrst    fail4
        skipn   files+010
        jrst    fail4
        skipe   hold_bit
        jrst    fail4
        ; A refusal after commit must not enter the new user context.
        pushj   17,setup
        movei   1,1
        movem   1,mode
        movei   2,launch
        pushj   17,invoke
        skipe   entered
        jrst    fail5
        skipn   fatal
        jrst    fail5
        skipn   files+6
        jrst    fail5
        skipe   hold_bit
        jrst    fail5
        ; Ordinary precommit failure leaves all selected FILEs live.
        pushj   17,setup
        movei   1,2
        movem   1,mode
        movei   2,launch
        pushj   17,invoke
        camn    1,[-1]
        jrst    precheck
        jrst    fail6
precheck:
        skipe   calls
        jrst    fail6
        skipe   entered
        jrst    fail6
        skipe   fatal
        jrst    fail6
        skipn   files+6
        jrst    fail6
        skipn   files+036
        jrst    fail6
        setz    1,
        popj    17,
invoke:
        movem   17,expected_sp
        pushj   17,native_sys_exec
        came    17,expected_sp
        jrst    stack_bad
        popj    17,
stack_bad:
        movei   1,7
        movem   1,__test_exit
        jrst    4,0
setup:
        setzm   mode
        setzm   entered
        setzm   fatal
        setzm   vector_ok
        setzm   calls
        setzm   hold_bit
        setzm   files+012             ; FD 5 deliberately absent
        movei   1,1
        movem   1,files+6
        movem   1,files+010
        movem   1,files+036
        popj    17,
fail1: movei 1,1
        popj 17,
fail2: movei 1,2
        popj 17,
fail3: movei 1,3
        popj 17,
fail4: movei 1,4
        popj 17,
fail5: movei 1,5
        popj 17,
fail6: movei 1,6
        popj 17,

        .globl native_sys_map_one
native_sys_map_one:
        move    1,2
        setz    3,
        movei   4,launch+5
        popj    17,
        .globl exec_replace_current
exec_replace_current:
        move    4,mode
        caie    4,2
        jrst    replacement_ok
        seto    1,
        popj    17,
replacement_ok:
        movei   4,0111
        movem   4,(3)
        movei   4,0222
        movem   4,1(3)
        movei   4,3
        movem   4,2(3)
        movei   4,0444
        movem   4,3(3)
        movei   4,0555
        movem   4,4(3)
        setz    1,
        popj    17,
        .globl file_close_entry_v865
file_close_entry_v865:
        aos     calls
        skipn   hold_bit
        jrst    provider_bad
        ; Saved executive context can overwrite the u-area result vector.
        setom   uarea
        setom   uarea+1
        setom   uarea+2
        setom   uarea+3
        setom   uarea+4
        skipn   mode
        jrst    provider_ok
provider_bad:
        seto    1,
        popj    17,
provider_ok:
        setzm   (1)
        setz    1,
        popj    17,
        .globl vm_user_mapping_hold
vm_user_mapping_hold:
        setom   hold_bit
        popj    17,
        .globl vm_user_mapping_release
vm_user_mapping_release:
        setzm   hold_bit
        popj    17,
        .globl native_sys_mapped_return
native_sys_mapped_return:
        popj    17,
        .globl proc_fatal_close_current_v879
proc_fatal_close_current_v879:
        aos     fatal
        popj    17,
        .globl proc_exec_enter
proc_exec_enter:
        aos     entered
        caie    1,0111
        popj    17,
        caie    2,0222
        popj    17,
        caie    3,3
        popj    17,
        caie    4,0444
        popj    17,
        caie    5,0555
        popj    17,
        aos     vector_ok
        popj    17,
        .globl kret_neg1
kret_neg1:
        seto    1,
        popj    17,
        .data
        .globl file_table
file_table: .word files
uarea: .block 026
files: .block 040
launch: .block 5
mode: .word 0
entered: .word 0
fatal: .word 0
vector_ok: .word 0
calls: .word 0
hold_bit: .word 0
expected_sp: .word 0
        .bss
        .globl __test_exit
__test_exit: .block 1
