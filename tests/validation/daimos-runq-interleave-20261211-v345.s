; Replay V344's stale-head interleaving in the real queue leaves.
; Injection is a nested call preserving the interrupted registers,
; not an emulated physical PI request.  Both bodies use the same test.
        .text
        .globl main
        .globl inject_remove_v345
        .globl proc_slots
        .globl proc_table
        .globl proc_runq_head
        .globl __test_exit
main:
        movei 1,proc_desc
        movem 1,proc_table
        movei 1,6
        movem 1,proc_slots
        movei 1,3
        movem 1,proc_runq_head
        move 1,[0200000,,0]
        movem 1,proc_desc+013         ; slot 3 sched
        move 1,[0360000,,01000]
        movem 1,proc_desc+021         ; slot 5 asleep
        setom inject_once_v345
        movei 1,3
        movei 2,0222
        movei 3,0333
        movei 4,0444
        pushj 17,proc_runq_remove
        caie 1,3
        jrst bad_abi_v345
        caie 2,0222
        jrst bad_abi_v345
        caie 3,0333
        jrst bad_abi_v345
        caie 4,0444
        jrst bad_abi_v345
        move 1,proc_runq_head
        caie 1,5
        jrst lost_head_v345
        move 1,proc_desc+021
        came 1,[0200000,,0]
        jrst bad_link_v345
        ; Duplicate insertion must not make slot 5 point to itself.
        movei 1,5
        pushj 17,proc_runq_add
        move 1,proc_desc+021
        came 1,[0200000,,0]
        jrst bad_link_v345
        ; Repeat a genuine removal with PI disabled and enabled.
        cono 0004,000400
        movei 1,5
        pushj 17,proc_runq_remove
        coni 0004,1
        trne 1,000200
        jrst bad_gate_v345
        skipn proc_runq_head
        jrst gate_on_v345
        jrst bad_link_v345
gate_on_v345:
        cono 0004,000200
        movei 1,5
        pushj 17,proc_runq_add
        coni 0004,1
        trnn 1,000200
        jrst bad_gate_v345
        movei 1,5
        pushj 17,proc_runq_remove
        coni 0004,1
        trnn 1,000200
        jrst bad_gate_v345
        cono 0004,000400
        skipn proc_runq_head
        jrst ok_v345
        jrst bad_link_v345
ok_v345:
        setz 1,
        popj 17,
lost_head_v345:
        movei 1,1
        popj 17,
bad_link_v345:
        movei 1,2
        popj 17,
bad_abi_v345:
        movei 1,3
        popj 17,
bad_gate_v345:
        cono 0004,000400
        movei 1,4
        popj 17,

inject_remove_v345:
        skipn inject_once_v345
        popj 17,
        setzm inject_once_v345
        push 17,0
        push 17,1
        push 17,5
        push 17,6
        push 17,7
        move 1,[0200000,,0]
        movem 1,proc_desc+021
        movei 1,5
        pushj 17,proc_runq_add
        pop 17,7
        pop 17,6
        pop 17,5
        pop 17,1
        pop 17,0
        popj 17,

        .bss
proc_slots: .block 1
proc_table: .block 1
proc_runq_head: .block 1
inject_once_v345: .block 1
proc_desc: .block 022
__test_exit: .block 1

; V348: shared unlink leaf references the event-wait control base.
; Unused by this fixture (ordinary unlink mode).
        .globl file_table
file_table: .block 1

; V349 shared queue leaf references timer state in timer mode.
        .globl proc_timer_clock,proc_timer_next
proc_timer_clock: .block 1
proc_timer_next: .block 1
