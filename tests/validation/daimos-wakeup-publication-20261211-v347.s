; V347: source-leaf regression for already-woken and nested wakeup races.
; The injection preserves interrupted registers, not a physical PI replay.
        .text
        .globl main,proc_wait_raced,proc_wakeup_event,inject_wakeup_v347
        .globl proc_slots,proc_table,proc_high_slot,proc_current_slot
        .globl proc_runq_head,proc_rt_owner,proc_sched_kick,kret_zero
        .globl __test_exit
main:
        movei 1,proc_desc_v347
        movem 1,proc_table
        movei 1,6
        movem 1,proc_slots
        movem 1,proc_high_slot
        movei 1,3
        movem 1,proc_current_slot
        pushj 17,reset_v347
        ; Slot 3 has already been woken and linked in front of 2 -> 1.
        movei 1,3
        movem 1,proc_runq_head
        move 1,[0200024,,2]
        movem 1,proc_desc_v347+013
        movei 1,event_v347
        movei 2,proc_desc_v347+011
        pushj 17,proc_wait_raced
        move 1,proc_desc_v347+013
        came 1,[0200024,,2]
        jrst fail_raced_v347
        jrst nested_v347
fail_raced_v347:
        movei 1,1
        iorm 1,failures_v347
nested_v347:
        pushj 17,reset_v347
        move 1,[0360024,,event_v347]
        movem 1,proc_desc_v347+013
        setom inject_once_v347
        movei 1,event_v347
        pushj 17,proc_wakeup_event
        move 1,proc_runq_head
        caie 1,3
        jrst fail_nested_v347
        move 1,proc_desc_v347+013
        came 1,[0200024,,2]
        jrst fail_nested_v347
        jrst positive_v347
fail_nested_v347:
        movei 1,2
        iorm 1,failures_v347
positive_v347:
        pushj 17,reset_v347
        ; A stopped EVENT waiter loses only its wait; INTR becomes RUN.
        move 1,[0360024,,event_v347]
        movem 1,proc_desc_v347+013
        move 1,[0620024,,event_v347]
        movem 1,proc_desc_v347+016
        move 1,[0320024,,other_event_v347]
        movem 1,proc_desc_v347+021
        cono 0004,000400
        movei 1,event_v347
        pushj 17,proc_wakeup_event
        coni 0004,1
        trne 1,000200
        jrst fail_positive_v347
        cono 0004,000200
        movei 1,event_v347
        pushj 17,proc_wakeup_event       ; repeated notification is harmless
        coni 0004,1
        trnn 1,000200
        jrst fail_positive_v347
        cono 0004,000400
        move 1,proc_runq_head
        caie 1,3
        jrst fail_positive_v347
        move 1,proc_desc_v347+013
        came 1,[0200024,,2]
        jrst fail_positive_v347
        move 1,proc_desc_v347+010
        came 1,[0200024,,1]
        jrst fail_positive_v347
        move 1,proc_desc_v347+005
        came 1,[0200024,,0]
        jrst fail_positive_v347
        move 1,proc_desc_v347+016
        came 1,[0600024,,0]
        jrst fail_positive_v347
        move 1,proc_desc_v347+021
        came 1,[0320024,,other_event_v347]
        jrst fail_positive_v347
        jrst done_v347
fail_positive_v347:
        cono 0004,000400
        movei 1,4
        iorm 1,failures_v347
done_v347:
        move 1,failures_v347
        popj 17,
reset_v347:
        setzm inject_once_v347
        movei 1,2
        movem 1,proc_runq_head
        move 1,[0200024,,0]
        movem 1,proc_desc_v347+005
        move 1,[0200024,,1]
        movem 1,proc_desc_v347+010
        setzm proc_desc_v347+013
        setzm proc_desc_v347+016
        setzm proc_desc_v347+021
        popj 17,
; Interrupt-equivalent nested invocation before outer publication.
inject_wakeup_v347:
        skipn inject_once_v347
        popj 17,
        setzm inject_once_v347
        push 17,0
        push 17,1
        push 17,2
        push 17,3
        push 17,4
        push 17,5
        push 17,6
        push 17,7
        movei 1,event_v347
        pushj 17,proc_wakeup_event
        pop 17,7
        pop 17,6
        pop 17,5
        pop 17,4
        pop 17,3
        pop 17,2
        pop 17,1
        pop 17,0
        popj 17,
kret_zero:
        setz 1,
        popj 17,
        .bss
proc_slots: .block 1
proc_table: .block 1
proc_high_slot: .block 1
proc_current_slot: .block 1
proc_runq_head: .block 1
proc_rt_owner: .block 1
proc_sched_kick: .block 1
event_v347: .block 1
other_event_v347: .block 1
inject_once_v347: .block 1
failures_v347: .block 1
proc_desc_v347: .block 022
__test_exit: .block 1
