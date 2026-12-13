; Exercise the actual resident PROCINFO implementation, no kernel stubs
; in its code path. Simulate descriptor/startup layouts in bounded RAM.
        .text
        .globl main
main:
        movei 1,proc_test_table
        movem 1,proc_table
        movei 1,3
        movem 1,proc_slots
        movei 1,1
        movem 1,__test_case
        movei 1,0400400           ; parent1, UAREA, no transition
        hrli 1,proc_test_uarea
        movem 1,proc_test_table+6
        movei 1,proc_test_vm
        hrli 1,04000
        movem 1,proc_test_table+7
        movsi 1,0300000           ; SLEEP
        movem 1,proc_test_table+010
        movei 1,04000
        hrli 1,05000          ; floor 04000 + reservation/2 (01000)
        movem 1,proc_test_uarea+0507
        move 1,[1,,0]
        movem 1,proc_test_vm+02000
        movei 1,02002
        movem 1,proc_test_vm+02001
        movei 1,013               ; /SYSTEM/DSH, 11 chars
        movem 1,proc_test_vm+02002
        move 1,path_word1
        movem 1,proc_test_vm+02003
        move 1,path_word2
        movem 1,proc_test_vm+02004
        move 1,expected_dsh
        movem 1,expected_comm
        pushj 17,check_info
        ; Grow VM by three APR pages, original startup metadata stays.
        aos __test_case
        movei 1,proc_test_vm
        hrli 1,012000
        movem 1,proc_test_table+7
        movei 1,011023
        hrli 1,05000          ; floor 04000 + reservation/2 (01000)
        movem 1,proc_test_uarea+0507
        pushj 17,check_info
        ; Shrink after grow (still larger than the initial floor).
        aos __test_case
        movei 1,proc_test_vm
        hrli 1,06000
        movem 1,proc_test_table+7
        movei 1,04001
        hrli 1,05000          ; floor 04000 + reservation/2 (01000)
        movem 1,proc_test_uarea+0507
        pushj 17,check_info
        ; A smaller canonical reservation: floor 04000, span 0400.
        ; The argv record now starts at 03402, regardless of grown VM.
        aos __test_case
        movei 1,04001
        hrli 1,04200
        movem 1,proc_test_uarea+0507
        move 1,[1,,0]
        movem 1,proc_test_vm+03400
        movei 1,03402
        movem 1,proc_test_vm+03401
        movei 1,013
        movem 1,proc_test_vm+03402
        move 1,path_word1
        movem 1,proc_test_vm+03403
        move 1,path_word2
        movem 1,proc_test_vm+03404
        pushj 17,check_info
        movei 1,04001
        hrli 1,05000
        movem 1,proc_test_uarea+0507
        ; Invalid metadata: pointer below argv table, pointer at end,
        ; high-half pointer, record crossing initial end, excessive len,
        ; invalid argc/envc, empty basename, unavailable/transition owner.
        move 1,proc_comm_words+2
        movem 1,expected_comm
        aos __test_case
        movei 1,02001
        movem 1,proc_test_vm+02001
        pushj 17,check_info
        aos __test_case
        movei 1,04000
        movem 1,proc_test_vm+02001
        pushj 17,check_info
        aos __test_case
        move 1,[1,,02002]
        movem 1,proc_test_vm+02001
        pushj 17,check_info
        aos __test_case
        movei 1,03777
        movem 1,proc_test_vm+02001
        movei 1,1
        movem 1,proc_test_vm+03777
        pushj 17,check_info
        aos __test_case
        movei 1,02002
        movem 1,proc_test_vm+02001
        movei 1,0147
        movem 1,proc_test_vm+02002
        pushj 17,check_info
        aos __test_case
        move 1,[031,,0]
        movem 1,proc_test_vm+02000
        pushj 17,check_info
        aos __test_case
        move 1,[1,,021]
        movem 1,proc_test_vm+02000
        pushj 17,check_info
        aos __test_case
        move 1,[1,,0]
        movem 1,proc_test_vm+02000
        movei 1,1
        movem 1,proc_test_vm+02002
        move 1,[0170000000000]
        movem 1,proc_test_vm+02003
        pushj 17,check_info
        aos __test_case
        move 1,proc_test_table+6
        tro 1,0200000
        movem 1,proc_test_table+6
        pushj 17,check_info
        aos __test_case
        movei 1,0400
        hrli 1,proc_test_uarea
        movem 1,proc_test_table+6
        pushj 17,check_info
        aos __test_case
        movei 1,0400400
        hrli 1,proc_test_uarea
        movem 1,proc_test_table+6
        move 1,[06000,,0]
        movem 1,proc_test_table+7
        pushj 17,check_info
        aos __test_case
        setom proc_test_table+7
        movsi 1,0400000
        movem 1,proc_test_table+010
        pushj 17,check_info
        ; FREE slot rejected, guard unchanged.
        aos __test_case
        setzm proc_test_table+010
        movei 1,2
        movei 2,result
        pushj 17,sys_procinfo
        came 1,[-1]
        jrst fail
        movei 1,0
        popj 17,
check_info:
        movei 1,2
        movei 2,result
        pushj 17,sys_procinfo
        jumpe 1,check_fields
        jrst fail
check_fields:
        move 1,result
        caie 1,2
        jrst fail
        move 1,result+1
        caie 1,1
        jrst fail
        hlrz 1,proc_test_table+7
        cain 1,0777777
        setz 1,
        came 1,result+3
        jrst fail
        move 1,expected_comm
        came 1,result+4
        jrst fail
        move 1,result+5
        came 1,[012345670123]
        jrst fail
        popj 17,
fail:
        move 1,__test_case
        movem 1,__test_exit
        halt
        .globl __test_exit
        .globl proc_table
        .globl proc_slots
        .globl proc_high_slot
        .globl mm_core_words
        .globl file_table
        .globl proc_comm_words
        .data
proc_table: .word 0
proc_slots: .word 0
proc_high_slot: .word 3
mm_core_words: .word 0100000
file_table: .word 0
proc_comm_words: .word 0636741606045
        .word 0515651640000
        .word 0656345620000
result: .word 0
        .word 0
        .word 0
        .word 0
        .word 0
        .word 012345670123
expected_comm: .word 0
__test_case: .word 0
path_word1: .word 0176371636445
path_word2: .word 0551744635000
expected_dsh: .word 0446350000000
        .bss
__test_exit: .block 1
proc_test_table: .block 011
proc_test_uarea: .block 0510
proc_test_vm: .block 012000

; V17's optional physical mode references MM symbols; the legacy mode
; must not read them. Retain the original five-word result fixture.
        .bss
        .globl mm_extent_count
mm_extent_count: .block 1
        .globl mm_extents
mm_extents: .block 2
