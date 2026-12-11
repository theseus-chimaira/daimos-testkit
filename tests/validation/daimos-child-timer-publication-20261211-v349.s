; Real PI5 boundary observations of CHILD and tagged timer publication.
; Scheduler dispatch is deliberately excluded. All numbers are octal.
        .text
        .globl main,proc_wait_child,proc_sleep_ticks,proc_sleep_user_v130
        .globl proc_slots,proc_table,proc_current_slot,proc_current_ptr
        .globl proc_runq_head,proc_sched_kick,proc_timer_clock,proc_timer_next
        .globl file_table,kret_zero,kret_neg1,__test_exit
        .globl inject_before_v349,inject_after_v349
main:
        movei 1,ptable_v349
        movem 1,proc_table
        movei 1,6
        movem 1,proc_slots
        movei 1,3
        movem 1,proc_current_slot
        movei 1,ptable_v349+011
        movem 1,proc_current_ptr
        movei 1,control_v349+2
        movem 1,file_table
        move 1,[jsr pi5_v349]
        movem 1,052
        cono 0004,010000
        cono 0004,02204              ; PI5 on; no real PI6 dispatch
        pushj 17,reset_v349
        movei 1,1
        movem 1,phase_v349
        pushj 17,proc_wait_child
        jumpn 1,bad_v349
        move 1,ptable_v349+013
        came 1,[0340024,,0]
        jrst bad_v349
        move 1,proc_runq_head
        caie 1,2
        jrst bad_v349
        pushj 17,reset_v349
        movei 1,2
        movem 1,phase_v349
        pushj 17,proc_wait_child
        came 1,[-1]
        jrst bad_v349
        pushj 17,still_run_v349
        jumpe 1,timer_v349
        movei 1,2
        iorm 1,errors_v349
timer_v349:
        pushj 17,reset_v349
        movei 1,3
        movem 1,phase_v349
        movei 1,3
        pushj 17,proc_sleep_ticks
        jumpn 1,bad_v349
        move 1,ptable_v349+013
        came 1,[0320024,,0400001]
        jrst bad_v349
        move 1,proc_timer_next
        came 1,[0400000,,1]
        jrst bad_v349
        pushj 17,reset_v349
        movei 1,4
        movem 1,phase_v349
        movei 1,3
        pushj 17,proc_sleep_user_v130
        came 1,[-1]
        jrst bad_v349
        pushj 17,still_run_v349
        skipn proc_timer_next
        jumpe 1,positive_v349
        movei 1,010
        iorm 1,errors_v349
positive_v349:
        pushj 17,reset_v349
        ; Internal retry timers remain noninterruptible at publication.
        movsi 1,4
        movem 1,control_v349
        move 1,[0400000,,0]
        movem 1,proc_timer_next        ; an earlier future frontier
        movei 1,3
        pushj 17,proc_sleep_ticks
        jumpn 1,bad_v349
        move 1,ptable_v349+013
        came 1,[0320024,,0400001]
        jrst bad_v349
        move 1,proc_timer_next
        came 1,[0400000,,0]
        jrst bad_v349
        pushj 17,reset_v349
        move 1,[0200000,,0377775]      ; already due: do not replace
        movem 1,proc_timer_next
        movei 1,3
        pushj 17,proc_sleep_ticks
        jumpn 1,bad_v349
        move 1,proc_timer_next
        came 1,[0200000,,0377775]
        jrst bad_v349
        pushj 17,reset_v349
        move 1,[0400000,,5]            ; later frontier: replace
        movem 1,proc_timer_next
        cono 0004,000400
        movei 1,3
        pushj 17,proc_sleep_user_v130
        jumpn 1,bad_v349
        coni 0004,1
        trne 1,000200
        jrst bad_v349
        move 1,proc_timer_next
        came 1,[0400000,,1]
        jrst bad_v349
        move 1,ptable_v349+013
        came 1,[0320024,,0400001]
        jrst bad_v349
        move 1,pi_count_v349
        caie 1,4
        jrst bad_v349
        cono 0004,010000
        move 1,errors_v349
        popj 17,
bad_v349:
        cono 0004,010000
        movei 1,0100
        popj 17,
still_run_v349:
        move 1,proc_runq_head
        caie 1,3
        jrst not_run_v349
        move 1,ptable_v349+013
        came 1,[0200024,,2]
        jrst not_run_v349
        setz 1,
        popj 17,
not_run_v349:
        movei 1,1
        popj 17,
reset_v349:
        movei 1,3
        movem 1,proc_runq_head
        move 1,[0200024,,2]
        movem 1,ptable_v349+013
        move 1,[0200024,,1]
        movem 1,ptable_v349+010
        move 1,[0200024,,0]
        movem 1,ptable_v349+005
        movei 1,0377776
        movem 1,proc_timer_clock
        setzm control_v349
        setzm proc_timer_next
        setzm proc_sched_kick
        setzm phase_v349
        popj 17,
inject_before_v349:
        push 17,1
        move 1,phase_v349
        cain 1,2
        cono 0004,04004
        cain 1,4
        cono 0004,04004
        pop 17,1
        popj 17,
inject_after_v349:
        push 17,1
        move 1,phase_v349
        cain 1,1
        cono 0004,04004
        cain 1,3
        cono 0004,04004
        pop 17,1
        popj 17,
pi5_v349:
        .word 0
        push 17,1
        aos pi_count_v349
        move 1,phase_v349
        caie 1,1
        jrst pi_timer_v349
        move 1,ptable_v349+013
        came 1,[0340024,,0]
        jrst pi_child_bad_v349
        move 1,proc_runq_head
        caie 1,2
        jrst pi_child_bad_v349
        jrst pi_done_v349
pi_child_bad_v349:
        movei 1,1
        iorm 1,errors_v349
        jrst pi_done_v349
pi_timer_v349:
        caie 1,3
        jrst pi_signal_v349
        move 1,ptable_v349+013
        came 1,[0320024,,0400001]
        jrst pi_timer_bad_v349
        move 1,proc_timer_next
        came 1,[0400000,,1]
        jrst pi_timer_bad_v349
        move 1,proc_runq_head
        caie 1,2
        jrst pi_timer_bad_v349
        jrst pi_done_v349
pi_timer_bad_v349:
        movei 1,4
        iorm 1,errors_v349
        jrst pi_done_v349
pi_signal_v349:
        movsi 1,4
        iorm 1,control_v349
pi_done_v349:
        pop 17,1
        jrst 012,@pi5_v349
kret_zero:
        setz 1,
        popj 17,
kret_neg1:
        seto 1,
        popj 17,
        .bss
__test_exit: .block 1
proc_table: .block 1
proc_slots: .block 1
proc_current_slot: .block 1
proc_current_ptr: .block 1
proc_runq_head: .block 1
proc_sched_kick: .block 1
proc_timer_clock: .block 1
proc_timer_next: .block 1
file_table: .block 1
ptable_v349: .block 022
control_v349: .block 3
phase_v349: .block 1
errors_v349: .block 1
pi_count_v349: .block 1
