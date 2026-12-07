        .text
; Historical v25 implementation, no longer linked into DSH.
; Compact a private fixed argv suffix to actual-length counted records
; followed by native pointers. Preflight ensures space for the index and
; at least three reclaimable words. Every BLT goes towards lower addresses;
; it can never overwrite the next unread fixed record. No heap call here.
        .globl dsh_s6_compact_argv_v25
dsh_s6_compact_argv_v25:
        jumpe 1,s6_argv_zero_v25
        jumple 2,s6_argv_zero_v25
        caile 2,030
         jrst s6_argv_zero_v25
        move 3,1
        move 4,2
        setz 5,
s6_argv_count_v25:
        move 6,(3)
        jumpl 6,s6_argv_zero_v25
        caile 6,0100
         jrst s6_argv_zero_v25
        addi 6,5
        idivi 6,6
        addi 5,1(6)
        addi 3,014
        sojn 4,s6_argv_count_v25
        add 5,2
        addi 5,2
        move 4,2
        imuli 4,014
        caml 5,4
         jrst s6_argv_zero_v25
        move 3,1
        move 4,1
        move 5,2
s6_argv_copy_v25:
        move 6,(3)
        addi 6,5
        idivi 6,6
        hrl 7,3
        hrri 7,(4)
        add 6,4
        blt 7,(6)
        movei 4,1(6)
        addi 3,014
        sojn 5,s6_argv_copy_v25
        move 3,1
        move 1,4
s6_argv_index_v25:
        movem 3,(4)
        move 6,(3)
        addi 6,5
        idivi 6,6
        addi 3,1(6)
        addi 4,1
        sojn 2,s6_argv_index_v25
        popj 17,

s6_argv_zero_v25:
        setz 1,
        popj 17,
