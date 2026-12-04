; Exercise actual PDP-6/KA10 software-requested PI nesting. The logical
; stack deliberately names writable canaries in physical memory. A failure
; must be detected even when the interrupted PC is in executive mode.
        .text
        .globl main
        .globl __test_exit
        .globl mach_kernel_sp
        .globl mach_stack_state_v1
        .globl pdp10_pi_level5
        .globl pdp10_pi_level6
        .globl pdp10_pi_level5_dispatch_jump
        .globl pdp10_pi_level6_dispatch_jump
        .globl pdp10_pi_handler_return
main:
        movem   17,main_sp_v1
        movei   1,kstack_v1-1
        movem   1,mach_kernel_sp
        move    1,[jsr pdp10_pi_level5]
        movem   1,052
        move    1,[jsr pdp10_pi_level6]
        movem   1,054
        move    1,[jrst nested_pi_v1]
        movem   1,pdp10_pi_level5_dispatch_jump
        move    1,[jrst outer_pi_v1]
        movem   1,pdp10_pi_level6_dispatch_jump
        cono    0004,010000
        cono    0004,02206             ; enable PI5 and PI6
        move    1,[123456,,654321]
        movem   1,logical_stack_v1
        move    1,[-010,,logical_stack_v1-1]
        movem   1,logical_sp_v1
        movei   1,1
        movem   1,phase_v1
        movem   1,mach_stack_state_v1
        move    17,logical_sp_v1
        cono    0004,04002             ; executive PC, logical AC17
        move    1,17
        came    1,logical_sp_v1
        jrst    failed_v1
        move    1,mach_stack_state_v1
        caie    1,1
        jrst    failed_v1
        move    1,logical_stack_v1
        came    1,[123456,,654321]
        jrst    failed_v1
        move    17,main_sp_v1
        setzm   mach_stack_state_v1
        movei   1,2
        movem   1,phase_v1
        cono    0004,04002             ; ordinary executive stack
        move    1,17
        came    1,main_sp_v1
        jrst    failed_v1
        skipn   mach_stack_state_v1
        jrst    check_counts_v1
        jrst    failed_v1
check_counts_v1:
        move    1,outer_count_v1
        caie    1,2
        jrst    failed_v1
        move    1,nested_physical_count_v1
        caie    1,2
        jrst    failed_v1
        move    1,nested_logical_count_v1
        came    1,expected_nested_v1
        jrst    failed_v1
        skipn   error_v1
        jrst    success_v1
failed_v1:
        move    17,main_sp_v1
        cono    0004,010000
        movei   1,1
        popj    17,
success_v1:
        cono    0004,010000
        setz    1,
        popj    17,

outer_pi_v1:
        aos     outer_count_v1
        move    1,phase_v1
        caie    1,1
        jrst    outer_physical_v1
        move    1,17
        came    1,mach_kernel_sp
        aos     error_v1
        move    1,mach_stack_state_v1
        caie    1,0100                ; saved PI6 logical bit only
        aos     error_v1
        jrst    outer_nested_v1
outer_physical_v1:
        move    1,17
        came    1,main_sp_v1
        aos     error_v1
        skipn   mach_stack_state_v1
        jrst    outer_nested_v1
        aos     error_v1
outer_nested_v1:
        push    17,3                   ; preserve live lower-priority frame
        movem   17,outer_sp_v1
        cono    0004,04004             ; nested higher PI5
        pop     17,3
        jrst    pdp10_pi_handler_return

nested_pi_v1:
        move    1,mach_stack_state_v1
        trne    1,1
        aos     error_v1
        trne    1,040                 ; saved PI5 logical ownership
        jrst    nested_logical_v1
        aos     nested_physical_count_v1
        move    1,17
        came    1,outer_sp_v1
        aos     error_v1
        jrst    nested_done_v1
nested_logical_v1:
        aos     nested_logical_count_v1
        move    1,17
        came    1,mach_kernel_sp
        aos     error_v1
nested_done_v1:
        push    17,3
        pop     17,3
        jrst    pdp10_pi_handler_return

        .data
        .globl expected_nested_v1
expected_nested_v1:
        .word 0
        .bss
__test_exit: .block 1
mach_kernel_sp: .block 1
main_sp_v1: .block 1
logical_sp_v1: .block 1
phase_v1: .block 1
outer_sp_v1: .block 1
outer_count_v1: .block 1
nested_physical_count_v1: .block 1
nested_logical_count_v1: .block 1
error_v1: .block 1
kstack_v1: .block 040
logical_stack_v1: .block 040
