; Production PI6 admission and clock leaves, with counting save/dispatch
; endpoints. Real software PI6 for executive tests; synthetic saved PC
; for user-mode and coincident-clock cases. No context switch is simulated.
        .text
        .globl main,proc_sched_resched_current,proc_sched_resume_v350
        .globl clk_pi_service,clk_pi_kick,clk_pi_tick
        .globl proc_save_kernel,proc_save_user,proc_sched_restore_selected
        .globl proc_sched_resched_select,proc_sched_tick_select,proc_timer_service
        .globl proc_idle_loop,proc_idle_loop_end,storage_clock_tick,clk_pi_fault
        .globl proc_table,proc_current_slot,proc_sched_cursor,proc_sched_kick
        .globl proc_timer_clock,proc_timer_next,proc_swap_pressure_ticks
        .globl proc_sched_deferred_ticks,proc_rt_owner,mach_stack_state_v1
        .globl pdp10_pi_level6,clk_tick_count,clk_pi_saved_ac2,clk_pi_saved_ac3
        .globl __test_exit
main:
        movei 1,table_v350
        movem 1,proc_table
        move 1,[jsr pdp10_pi_level6]
        movem 1,054
        cono 0004,010000
        cono 0004,02202
        pushj 17,reset_v350
        setom proc_sched_kick
        cono 0004,04002                ; ordinary RUN executive PC
        skipe kernel_v350
        jrst ordinary_bad_v350
        skipn proc_sched_kick
        jrst ordinary_bad_v350
        jrst explicit_v350
ordinary_bad_v350:
        movei 1,1
        iorm 1,errors_v350
explicit_v350:
        pushj 17,reset_v350
        pushj 17,proc_sched_resched_current
        move 1,kernel_v350
        caie 1,1
        jrst bad_v350
        skipn proc_sched_kick
        jrst sleep_v350
        jrst bad_v350
sleep_v350:
        pushj 17,reset_v350
        move 1,[0340024,,0]
        movem 1,table_v350+5
        setom proc_sched_kick
        cono 0004,04002
        move 1,kernel_v350
        caie 1,1
        jrst bad_v350
        pushj 17,reset_v350
        move 1,[0600024,,0]
        movem 1,table_v350+5
        setom proc_sched_kick
        cono 0004,04002
        move 1,kernel_v350
        caie 1,1
        jrst bad_v350
        pushj 17,reset_v350
        ; Logical stack at executive PC must never suspend.
        movei 1,0100
        movem 1,mach_stack_state_v1
        setom proc_sched_kick
        cono 0004,04002
        skipe kernel_v350
        jrst bad_v350
        ; No request at all: do not schedule on spurious software PI6.
        pushj 17,reset_v350
        cono 0004,04002
        skipe kernel_v350
        jrst bad_v350
        ; Native user-return mode classification with a synthetic saved PC.
        pushj 17,reset_v350
        cono 0004,000400
        move 1,[010000,,01000]
        movem 1,pdp10_pi_level6
        movei 1,0100
        movem 1,mach_stack_state_v1
        setom proc_sched_kick
        pushj 17,clk_pi_kick
        move 1,user_v350
        caie 1,1
        jrst user_bad_v350
        skipe kernel_v350
        jrst user_bad_v350
        jrst clock_explicit_v350
user_bad_v350:
        movei 1,2
        iorm 1,errors_v350
clock_explicit_v350:
        pushj 17,reset_v350
        movei 1,proc_sched_resume_v350
        movem 1,pdp10_pi_level6
        setom proc_sched_kick
        pushj 17,clk_pi_tick
        move 1,kernel_v350
        caie 1,1
        jrst clock_explicit_bad_v350
        jrst clock_user_v350
clock_explicit_bad_v350:
        movei 1,4
        iorm 1,errors_v350
clock_user_v350:
        pushj 17,reset_v350
        move 1,[010000,,01000]
        movem 1,pdp10_pi_level6
        movei 1,0100
        movem 1,mach_stack_state_v1
        setom proc_sched_kick
        pushj 17,clk_pi_tick
        move 1,user_v350
        caie 1,1
        jrst clock_user_bad_v350
        jrst clock_ordinary_v350
clock_user_bad_v350:
        movei 1,010
        iorm 1,errors_v350
clock_ordinary_v350:
        pushj 17,reset_v350
        movei 1,main
        movem 1,pdp10_pi_level6
        setom proc_sched_kick
        pushj 17,clk_pi_tick
        skipe kernel_v350
        jrst bad_v350
        skipn proc_sched_kick
        jrst clock_ordinary_bad_v350
        jrst positive_v350
clock_ordinary_bad_v350:
        movei 1,020
        iorm 1,errors_v350
positive_v350:
        ; A real tick still must not quantum-preempt a running RT owner.
        pushj 17,reset_v350
        movei 1,1
        movem 1,proc_rt_owner
        move 1,[010000,,01000]
        movem 1,pdp10_pi_level6
        setom proc_sched_kick
        pushj 17,clk_pi_tick
        skipe user_v350
        jrst bad_v350
        ; Slot zero is dispatchable only in the real idle range.
        pushj 17,reset_v350
        setzm proc_current_slot
        movei 1,main
        movem 1,pdp10_pi_level6
        setom proc_sched_kick
        pushj 17,clk_pi_kick
        skipe selected_v350
        jrst bad_v350
        movei 1,proc_idle_loop
        movem 1,pdp10_pi_level6
        setom proc_sched_kick
        pushj 17,clk_pi_kick
        move 1,selected_v350
        caie 1,1
        jrst bad_v350
        move 1,pi_count_v350
        caie 1,6
        jrst bad_v350
        cono 0004,010000
        move 1,errors_v350
        popj 17,
bad_v350:
        cono 0004,010000
        movei 1,0100
        popj 17,
reset_v350:
        movei 1,1
        movem 1,proc_current_slot
        movem 1,proc_sched_cursor
        move 1,[0200024,,0]
        movem 1,table_v350+5
        setzm proc_sched_kick
        setzm mach_stack_state_v1
        setzm proc_sched_deferred_ticks
        setzm proc_rt_owner
        setzm proc_timer_next
        setzm proc_timer_clock
        setzm kernel_v350
        setzm user_v350
        setzm selected_v350
        popj 17,
pdp10_pi_level6:
        .word 0
        push 17,1
        push 17,2
        push 17,3
        aos pi_count_v350
        ; Isolate software requests from the host-timed APR clock flag.
        ; The clock source branch is exercised separately below main.
        pushj 17,clk_pi_kick
        pop 17,3
        pop 17,2
        pop 17,1
        jrst 012,@pdp10_pi_level6
proc_save_kernel:
        aos kernel_v350
        popj 17,
proc_save_user:
        aos user_v350
        popj 17,
proc_sched_resched_select:
proc_sched_tick_select:
        aos selected_v350
        popj 17,
proc_sched_restore_selected:
proc_timer_service:
storage_clock_tick:
        popj 17,
clk_pi_fault:
        jrst bad_v350
proc_idle_loop:
        jrst proc_idle_loop
proc_idle_loop_end:
        .bss
__test_exit: .block 1
proc_table: .block 1
proc_current_slot: .block 1
proc_sched_cursor: .block 1
proc_sched_kick: .block 1
proc_timer_clock: .block 1
proc_timer_next: .block 1
proc_swap_pressure_ticks: .block 1
proc_sched_deferred_ticks: .block 1
proc_rt_owner: .block 1
mach_stack_state_v1: .block 1
clk_tick_count: .block 1
clk_pi_saved_ac2: .block 1
clk_pi_saved_ac3: .block 1
table_v350: .block 6
kernel_v350: .block 1
user_v350: .block 1
selected_v350: .block 1
pi_count_v350: .block 1
errors_v350: .block 1
