; Real scheduler selection, VM_NONE may run only with a held executive PC.
        .text
        .globl main
main:
        setzm   mode
mode_loop:
        setzm   proc_rt_owner
        setzm   proc_sched_cursor
        move    1,mode
        caie    1,1
        jrst    check_ready_mode
        movei   1,1
        movem   1,proc_rt_owner
        jrst    setup
check_ready_mode:
        caie    1,2
        jrst    setup
        movei   1,01001
        movem   1,proc_sched_cursor
setup:
        ; One ordinary runnable slot. No actual user image exists.
        move    1,[uarea,,0400000]
        movem   1,ptable+3
        setom   ptable+4
        move    1,[0200024,,0]
        movem   1,ptable+5
        movei   1,01000
        movem   1,uarea+020
        setzm   uarea+024
        pushj   17,proc_sched_resched_select
        jumpn   1,fail_unheld
        movei   1,2
        movem   1,uarea+024
        pushj   17,reset_select
        caie    1,1
        jrst    fail_held
        ; The same hold must not authorize a user-mode PC or absent PC.
        movsi   1,010000
        hrri    1,01000
        movem   1,uarea+020
        pushj   17,reset_select
        jumpn   1,fail_user
        setzm   uarea+020
        pushj   17,reset_select
        jumpn   1,fail_no_pc
        ; Existing fatal-close executive continuation remains schedulable.
        movei   1,01000
        movem   1,uarea+020
        movei   1,4
        movem   1,uarea+024
        pushj   17,reset_select
        caie    1,1
        jrst    fail_fatal
        setzm   ptable+3
        pushj   17,reset_select
        jumpn   1,fail_owner
        aos     1,mode
        caig    1,2
        jrst    mode_loop
        setz    1,
        popj    17,
reset_select:
        setzm   proc_sched_cursor
        move    1,mode
        caie    1,2
        jrst    proc_sched_resched_select
        movei   1,01001
        movem   1,proc_sched_cursor
        jrst    proc_sched_resched_select
fail_unheld: movei 1,1
        popj    17,
fail_held: movei 1,2
        popj    17,
fail_user: movei 1,3
        popj    17,
fail_no_pc: movei 1,4
        popj    17,
fail_fatal: movei 1,5
        popj    17,
fail_owner: movei 1,6
        popj    17,
        .data
        .globl kconst_7_7
kconst_7_7: .word 7,,7
        .globl proc_sched_deferred_ticks
proc_sched_deferred_ticks: .word 0
        .globl proc_sched_age_phase
proc_sched_age_phase: .word 0
        .globl proc_finish_last_tick_v881
proc_finish_last_tick_v881: .word 0
        .globl proc_timer_clock
proc_timer_clock: .word 0
        .globl proc_current_slot
proc_current_slot: .word 0
        .globl proc_rt_owner
proc_rt_owner: .word 0
        .globl proc_sched_cursor
proc_sched_cursor: .word 0
        .globl proc_runq_head
proc_runq_head: .word 1
        .globl proc_swap_pressure_ticks
proc_swap_pressure_ticks: .word 0
        .globl proc_swap_records
proc_swap_records: .word records
records: .block 2
        .globl proc_high_slot
proc_high_slot: .word 2
        .globl proc_table
proc_table: .word ptable
ptable: .block 6
uarea: .block 0510
mode: .word 0

        .bss
        .globl __test_exit
__test_exit: .block 1
