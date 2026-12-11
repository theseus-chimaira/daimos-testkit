; Real software-requested PI5 checks the queue at a boundary after
; unlink returns and posts a notification before commit in other cases.
; This fixture does not run the real scheduler or switch process stacks.
        .text
        .globl main,proc_wait_event,proc_wait_event_intr
        .globl proc_slots,proc_table,proc_current_slot,proc_current_ptr
        .globl proc_high_slot,proc_runq_head,proc_sched_kick,proc_rt_owner
        .globl file_table,kret_zero,kret_neg1,__test_exit
        .globl inject_before_v348,inject_after_v348
main:
        movei 1,ptable_v348
        movem 1,proc_table
        movei 1,6
        movem 1,proc_slots
        movem 1,proc_high_slot
        movei 1,3
        movem 1,proc_current_slot
        movei 1,ptable_v348+011
        movem 1,proc_current_ptr
        movei 1,control_v348+2
        movem 1,file_table
        move 1,[jsr pi5_v348]
        movem 1,052
        cono 0004,010000
        cono 0004,02204              ; PI5 enabled, PI6 deliberately off
        pushj 17,reset_v348
        movei 1,1
        movem 1,phase_v348
        movei 1,event_v348
        pushj 17,proc_wait_event
        jumpn 1,bad_v348
        move 1,ptable_v348+013
        came 1,[0320024,,event_v348]
        jrst bad_v348
        move 1,proc_runq_head
        caie 1,2
        jrst bad_v348
        ; PI5 must have observed SLEEP and an unlinked descriptor.
        ; The old implementation exposes RUN here, witnessed in errors.
        pushj 17,reset_v348
        movei 1,2
        movem 1,phase_v348
        movei 1,event_v348
        pushj 17,proc_wait_event
        jumpn 1,bad_v348
        move 1,proc_runq_head
        caie 1,3
        jrst bad_v348
        move 1,ptable_v348+013
        came 1,[0200024,,2]
        jrst bad_v348
        ; A real PI5 posts TERM after the first pending-bit check.
        pushj 17,reset_v348
        movei 1,3
        movem 1,phase_v348
        movei 1,event_v348
        pushj 17,proc_wait_event_intr
        came 1,[-1]
        jrst bad_v348
        move 1,proc_runq_head
        caie 1,3
        jrst term_fail_v348
        move 1,ptable_v348+013
        came 1,[0200024,,2]
        jrst term_fail_v348
        jrst pipe_test_v348
term_fail_v348:
        movei 1,2
        iorm 1,errors_v348
pipe_test_v348:
        pushj 17,reset_v348
        movei 1,4
        movem 1,phase_v348
        movei 1,event_v348
        pushj 17,proc_wait_event_intr
        came 1,[-1]
        jrst bad_v348
        move 1,proc_runq_head
        caie 1,3
        jrst pipe_fail_v348
        move 1,ptable_v348+013
        came 1,[0200024,,2]
        jrst pipe_fail_v348
        jrst gate_test_v348
pipe_fail_v348:
        movei 1,4
        iorm 1,errors_v348
gate_test_v348:
        pushj 17,reset_v348
        setzm phase_v348
        cono 0004,000400
        movei 1,event_v348
        pushj 17,proc_wait_event
        jumpn 1,bad_v348
        coni 0004,1
        trne 1,000200
        jrst bad_v348
        move 1,ptable_v348+013
        came 1,[0320024,,event_v348]
        jrst bad_v348
        move 1,pi_count_v348
        caie 1,4
        jrst bad_v348
        cono 0004,010000
        move 1,errors_v348
        popj 17,
bad_v348:
        cono 0004,010000
        movei 1,0100
        popj 17,
reset_v348:
        movei 1,3
        movem 1,proc_runq_head
        move 1,[0200024,,2]
        movem 1,ptable_v348+013
        move 1,[0200024,,1]
        movem 1,ptable_v348+010
        move 1,[0200024,,0]
        movem 1,ptable_v348+005
        setzm event_v348
        setzm control_v348
        setzm proc_sched_kick
        popj 17,
inject_before_v348:
        skipg phase_v348
        popj 17,
        push 17,1
        move 1,phase_v348
        caie 1,1
        cono 0004,04004
        pop 17,1
        popj 17,
inject_after_v348:
        push 17,1
        move 1,phase_v348
        cain 1,1
        cono 0004,04004
        pop 17,1
        popj 17,
pi5_v348:
        .word 0
        push 17,1
        aos pi_count_v348
        move 1,phase_v348
        caie 1,1
        jrst pi_post_v348
        move 1,ptable_v348+013
        came 1,[0320024,,event_v348]
        jrst pi_bad_v348
        move 1,proc_runq_head
        caie 1,2
        jrst pi_bad_v348
        jrst pi_done_v348
pi_bad_v348:
        movei 1,1
        iorm 1,errors_v348
        jrst pi_done_v348
pi_post_v348:
        caie 1,2
        jrst pi_signal_v348
        setom event_v348
        jrst pi_done_v348
pi_signal_v348:
        caie 1,3
        jrst pi_pipe_v348
        movsi 1,4
        iorm 1,control_v348
        jrst pi_done_v348
pi_pipe_v348:
        movei 1,1
        iorm 1,control_v348
pi_done_v348:
        pop 17,1
        jrst 012,@pi5_v348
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
proc_high_slot: .block 1
proc_current_slot: .block 1
proc_current_ptr: .block 1
proc_runq_head: .block 1
proc_sched_kick: .block 1
proc_rt_owner: .block 1
file_table: .block 1
ptable_v348: .block 022
control_v348: .block 3
phase_v348: .block 1
event_v348: .block 1
errors_v348: .block 1
pi_count_v348: .block 1

; V349 shared queue leaf references timer state in timer mode.
        .globl proc_timer_clock,proc_timer_next
proc_timer_clock: .block 1
proc_timer_next: .block 1
