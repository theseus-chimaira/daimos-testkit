; Execute the real monitor UUO entry/return with identity APR mapping.
; The instrumented entry requests a real PI6 in the vulnerable windows.
        .text
        .globl main
        .globl __test_exit
        .globl mach_kernel_sp
        .globl mach_user_sp
        .globl mach_stack_state_v1
        .globl mach_syscall_save
        .globl pdp10_pi_level6
        .globl pdp10_pi_level6_dispatch_jump
        .globl pdp10_pi_handler_return
        .globl exec_native_syscall
        .globl proc_fatal_close_current_v879
        .globl file_table
main:
        movem   17,main_sp_v1
        movei   1,kstack_v1-1
        movem   1,mach_kernel_sp
        move    1,[jsr mach_syscall_save]
        movem   1,041
        move    1,[jsr pdp10_pi_level6]
        movem   1,054
        move    1,[jrst tick_v1]
        movem   1,pdp10_pi_level6_dispatch_jump
        move    1,[020000,,0]
        movem   1,apr_v1
        datao   0000,apr_v1
        cono    0004,010000
        cono    0004,02202
        move    1,[123456,,654321]
        movem   1,user_stack_v1
        movei   1,1
        movem   1,mach_stack_state_v1
        move    17,[-010,,user_stack_v1-1]
        jrst    1,user_v1
user_v1:
        movei   2,0456
        .word   040000000123           ; syscall selector 0, argument 0123
        caie    1,07654
        aos     error_v1
        move    1,17
        came    1,[-010,,user_stack_v1-1]
        aos     error_v1
        move    1,user_stack_v1
        came    1,[123456,,654321]
        aos     error_v1
        .word   041000000000           ; test-only return to executive harness
        jrst    .

exec_native_syscall:
        move    6,17
        sub     6,[2,,2]               ; remove both halves of two pushes
        came    6,mach_kernel_sp
        aos     error_v1
        skipn   mach_stack_state_v1
        jrst    check_selector_v1
        aos     error_v1
check_selector_v1:
        jumpn   5,finish_v1
        caie    1,0123
        aos     error_v1
        caie    2,0456
        aos     error_v1
        movei   1,07654
        popj    17,
finish_v1:
        move    1,tick_count_v1
        came    1,expected_ticks_v1
        aos     error_v1
        move    17,main_sp_v1
        cono    0004,010000
        move    1,error_v1
        popj    17,
        .globl proc_sched_resched_current
proc_sched_resched_current:
        aos error_v1
        popj 17,
proc_fatal_close_current_v879:
        aos     error_v1
        jrst    finish_v1

tick_v1:
        aos     tick_count_v1
        move    1,17
        came    1,mach_kernel_sp
        aos     error_v1
        move    1,mach_stack_state_v1
        caie    1,0100
        aos     error_v1
        push    17,3
        pop     17,3
        jrst    pdp10_pi_handler_return

        .data
expected_ticks_v1: .word 0
        .bss
__test_exit: .block 1
mach_kernel_sp: .block 1
mach_user_sp: .block 1
file_table: .block 1
main_sp_v1: .block 1
apr_v1: .block 1
error_v1: .block 1
tick_count_v1: .block 1
kstack_v1: .block 040
user_stack_v1: .block 040
