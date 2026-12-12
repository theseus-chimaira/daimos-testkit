; Actual PID/group admission and WAIT report publication. Event application
; is a controlled boundary; private-stack finalizers are tested elsewhere.
        .text
        .globl main
main:
        movei 1,2
        movei 2,1
        setz 3,
        pushj 17,proc_event_send
        jumpn 1,bad1
        move 1,calls
        caie 1,1
        jrst bad1
        move 1,last
        caie 1,2
        jrst bad1
        ; Same UID/domain, different session: PID permitted, group excluded.
        movei 1,3
        dpb 1,[POINT 8,child+024,32]
        setzm calls
        movei 1,2
        movei 2,1
        setz 3,
        pushj 17,proc_event_send
        jumpn 1,bad2
        movei 1,7
        movei 2,1
        movei 3,1
        pushj 17,proc_event_send
        jumpn 1,bad2
        move 1,calls
        caie 1,2
        jrst bad2
        move 1,last
        caie 1,1
        jrst bad2
        ; Restore session, reject foreign UID and domain independently.
        movei 1,1
        dpb 1,[POINT 8,child+024,32]
        movei 1,2
        dpb 1,[POINT 9,child+066,17]
        movei 1,2
        movei 2,1
        setz 3,
        pushj 17,proc_event_send
        came 1,[-1]
        jrst bad3
        movei 1,1
        dpb 1,[POINT 9,child+066,17]
        movei 1,2
        dpb 1,[POINT 8,child+024,24]
        movei 1,2
        movei 2,1
        setz 3,
        pushj 17,proc_event_send
        came 1,[-1]
        jrst bad3
        movei 1,1
        dpb 1,[POINT 8,child+024,24]
        ; Stable flag without an actual u-area must refuse before UID read.
        movei 1,0400407
        movem 1,table+6
        movei 1,2
        movei 2,1
        setz 3,
        pushj 17,proc_event_send
        came 1,[-1]
        jrst bad4
        move 1,[child,,0400407]
        movem 1,table+6
        ; Group self is deferred: child first, then caller.
        setzm calls
        movei 1,7
        movei 2,1
        movei 3,1
        pushj 17,proc_event_send
        jumpn 1,bad5
        move 1,calls
        caie 1,2
        jrst bad5
        move 1,first
        caie 1,2
        jrst bad5
        move 1,last
        caie 1,1
        jrst bad5
        ; WAIT returns STOPPED once, then CONTINUED once, preserving other bits.
        movsi 1,02400
        iorm 1,child+024
        movei 1,2
        movei 2,status
        movei 3,1
        pushj 17,proc_wait_status
        caie 1,2
        jrst bad6
        move 1,status
        came 1,[2,,3]
        jrst bad6
        move 1,child+024
        tlne 1,06000
        jrst bad6
        tlnn 1,0400
        jrst bad6
        movei 1,2
        movei 2,status
        movei 3,1
        pushj 17,proc_wait_status
        jumpn 1,bad6
        movsi 1,04000
        iorm 1,child+024
        movei 1,0407
        movei 2,status
        movei 3,1
        pushj 17,proc_wait_status
        caie 1,2
        jrst bad7
        move 1,status
        came 1,[3,,4]
        jrst bad7
        ; Transition owns a pending report, never consume it in WAIT.
        movsi 1,02000
        iorm 1,child+024
        movei 1,0200000
        iorm 1,table+6
        movei 1,2
        movei 2,status
        movei 3,1
        pushj 17,proc_wait_status
        jumpn 1,bad8
        move 1,child+024
        tlnn 1,02000
        jrst bad8
        ; Packed hierarchy: full session/domain/TTY, unrelated bits stay.
        move 1,[034001123450]
        movem 1,parent+024
        move 1,[007776000007]
        movem 1,child+024
        move 1,[child,,0400407]
        movem 1,table+6
        movei 1,2
        setz 2,
        setz 3,
        pushj 17,proc_child_hierarchy
        jumpn 1,bad9
        move 1,child+024
        came 1,[037777123457]
        jrst bad9
        movei 1,table+6
        pushj 17,proc_scope_id
        came 1,[112345]
        jrst bad9
        movei 1,2
        movei 2,1
        setz 3,
        pushj 17,proc_child_hierarchy
        jumpn 1,bad9
        hrrz 1,table+6
        caie 1,0400402
        jrst bad9
        ; Join a live group, then a zombie group with matching session.
        movei 1,2
        movei 2,2
        movei 3,7
        pushj 17,proc_child_hierarchy
        jumpn 1,bad9
        hrrz 1,table+6
        caie 1,0400407
        jrst bad9
        move 1,[0400000,,112345]
        movem 1,table+5
        movei 1,table+3
        pushj 17,proc_scope_id
        came 1,[112345]
        jrst bad9
        movei 1,2
        movei 2,2
        movei 3,7
        pushj 17,proc_child_hierarchy
        jumpn 1,bad9
        move 1,[0400000,,112346]
        movem 1,table+5
        ; Exclude child itself as candidate by giving it group 2.
        movei 1,2
        dpb 1,[POINT 8,table+6,35]
        movei 1,2
        movei 2,2
        movei 3,7
        pushj 17,proc_child_hierarchy
        came 1,[-1]
        jrst bad9
        ; CHLD wakes a sleeping WAIT_CHILD but not an unrelated wait.
        move 1,[0340000,,0123]
        movem 1,table+5
        setzm parent+024
        movei 1,1
        pushj 17,proc_notify_parent
        move 1,table+5
        came 1,[0200000,,0]
        jrst bad10
        move 1,proc_runq_head
        caie 1,1
        jrst bad10
        move 1,parent+024
        tlne 1,0200
        jrst notify_stop_v25
        jrst bad10
notify_stop_v25:
        setzm proc_runq_head
        setzm parent+024
        move 1,[0640000,,0123]
        movem 1,table+5
        movei 1,1
        pushj 17,proc_notify_parent
        move 1,table+5
        came 1,[0600000,,0]
        jrst bad10
        skipn proc_runq_head
        jrst notify_event_v25
        jrst bad10
notify_event_v25:
        move 1,[0320000,,0123]
        movem 1,table+5
        movei 1,1
        pushj 17,proc_notify_parent
        move 1,table+5
        came 1,[0320000,,0123]
        jrst bad10
        ; Three runnable slots: duplicate enqueue is harmless, remove
        ; middle, missing, head and tail without disturbing scheduler LH.
        movei 1,4
        movem 1,proc_high_slot
        movem 1,proc_slots
        setzm proc_runq_head
        move 1,[0201700,,0]
        movem 1,table+5
        movem 1,table+010
        movem 1,table+013
        movei 1,1
        pushj 17,proc_runq_add
        movei 1,2
        pushj 17,proc_runq_add
        movei 1,3
        pushj 17,proc_runq_add
        movei 1,2
        pushj 17,proc_runq_add
        move 1,proc_runq_head
        caie 1,3
        jrst bad11_v29
        move 1,table+013
        came 1,[0201700,,2]
        jrst bad11_v29
        movei 1,2
        pushj 17,proc_runq_remove
        move 1,table+013
        came 1,[0201700,,1]
        jrst bad11_v29
        movei 1,2
        pushj 17,proc_runq_remove
        move 1,table+013
        came 1,[0201700,,1]
        jrst bad11_v29
        movei 1,3
        pushj 17,proc_runq_remove
        move 1,proc_runq_head
        caie 1,1
        jrst bad11_v29
        movei 1,1
        pushj 17,proc_runq_remove
        skipn proc_runq_head
        jrst wake_test_v29
        jrst bad11_v29
wake_test_v29:
        ; One sleeping and one stopped waiter on the same event; third
        ; waiter on a different event. Only RUN is enqueued.
        move 1,[0337700,,0123]
        movem 1,table+5
        move 1,[0637700,,0123]
        movem 1,table+010
        move 1,[0337700,,0124]
        movem 1,table+013
        movei 1,0123
        move 0,[012345670123]
        movei 2,22
        movei 3,33
        movei 4,44
        movei 5,55
        movei 6,66
        movei 7,77
        pushj 17,proc_wakeup_event
        came 0,[012345670123]
        jrst bad12_v29
        caie 1,0123
        jrst bad12_v29
        caie 2,22
        jrst bad12_v29
        caie 3,33
        jrst bad12_v29
        caie 4,44
        jrst bad12_v29
        caie 5,55
        jrst bad12_v29
        caie 6,66
        jrst bad12_v29
        caie 7,77
        jrst bad12_v29
        move 1,table+5
        came 1,[0200000,,0]
        jrst bad12_v29
        move 1,table+010
        came 1,[0600000,,0]
        jrst bad12_v29
        move 1,table+013
        came 1,[0337700,,0124]
        jrst bad12_v29
        move 1,proc_runq_head
        caie 1,1
        jrst bad12_v29
        ; INIT adopts a zombie of slot 2. Only the packed parent byte
        ; changes; exit status, group, scope and non-parent bits survive.
        move 1,[parent,,0400007]
        movem 1,table+3
        move 1,[0200000,,0]
        movem 1,table+5
        setzm parent+024
        move 1,[012345,,001017]
        movem 1,table+011
        move 1,[0400000,,012345]
        movem 1,table+013
        movei 1,2
        pushj 17,proc_adopt_children_pdp6
        move 1,table+011
        came 1,[012345,,000417]
        jrst bad13_v29
        move 1,table+013
        came 1,[0400000,,012345]
        jrst bad13_v29
        move 1,parent+024
        tlne 1,0200
        jrst reap_v29
        jrst bad13_v29
reap_v29:
        movei 1,3
        movei 2,status
        movei 3,1
        pushj 17,proc_wait_status
        caie 1,3
        jrst bad13_v29
        move 1,status
        came 1,[1,,012345]
        jrst bad13_v29
        skipn table+011
        jrst orphan_v29
        jrst bad13_v29
orphan_v29:
        ; INIT cannot adopt its own children. Reap an orphan zombie,
        ; retain a live child's other identity bits with parent cleared.
        movei 1,4
        movem 1,proc_high_slot
        move 1,[child,,0400407]
        movem 1,table+6
        move 1,[0200000,,0]
        movem 1,table+010
        move 1,[0777,,000417]
        movem 1,table+011
        move 1,[0400000,,012345]
        movem 1,table+013
        movei 1,1
        pushj 17,proc_adopt_children_pdp6
        move 1,table+6
        came 1,[child,,0400007]
        jrst bad13_v29
        skipe table+011
        jrst bad13_v29
        skipe table+013
        jrst bad13_v29
orphan_vm_v29:
        move 1,table+012
        came 1,[-1]
        jrst bad13_v29
        move 1,proc_high_slot
        caie 1,3
        jrst bad13_v29
        setz 1,
        popj 17,
bad1: movei 1,1
        popj 17,
bad2: movei 1,2
        popj 17,
bad3: movei 1,3
        popj 17,
bad4: movei 1,4
        popj 17,
bad5: movei 1,5
        popj 17,
bad6: movei 1,6
        popj 17,
bad7: movei 1,7
        popj 17,
bad8: movei 1,010
        popj 17,
bad9: movei 1,011
        popj 17,
bad10: movei 1,012
        popj 17,
bad11_v29: movei 1,013
        popj 17,
bad12_v29: movei 1,014
        popj 17,
bad13_v29: movei 1,015
        popj 17,
        .globl proc_event_apply_user_v130
proc_event_apply_user_v130:
        skipn calls
        movem 1,first
        aos calls
        movem 1,last
        setz 1,
        popj 17,
        .globl proc_wait_child
proc_wait_child:
        halt .
        .data
        .globl proc_table
        .globl proc_current_ptr
        .globl proc_current_slot
        .globl proc_high_slot
        .globl proc_slots
proc_table: .word table
proc_current_ptr: .word table+3
proc_current_slot: .word 1
proc_high_slot: .word 3
proc_slots: .word 3
        .globl proc_runq_head
proc_runq_head: .word 0
        .globl proc_rt_owner
        .globl proc_sched_kick
proc_rt_owner: .word 0
proc_sched_kick: .word 0
        .globl file_table,proc_timer_clock,proc_timer_next
file_table: .word parent+026
proc_timer_clock: .word 0
proc_timer_next: .word 0
table: .block 3
        .word parent,,0400007
        .word 0
        .word 0200000,,0
        .word child,,0400407
        .word 0
        .word 0200000,,0
        .block 3
parent: .block 024
        .word 04010
        .block 066-025
        .word 1,,0
child: .block 024
        .word 04010
        .block 066-025
        .word 1,,0
calls: .word 0
first: .word 0
last: .word 0
status: .word 0
        .bss
        .globl __test_exit
__test_exit: .block 1
