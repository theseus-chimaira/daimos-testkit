        .text
        .globl main
        .globl __test_exit
; Simulated physical allocation bitmap. One word per block in the fixture
; only: 0 free, 1 used, -1 transfer failure. Production selector is linked
; unchanged. Verify caller registers, no mutation and exact result.
main:
        movei 1,1
        movem 1,case_no
        movei 1,table
        movem 1,case_ptr
next_case:
        move 7,case_ptr
        move 1,(7)
        jumpe 1,success
        movem 1,reader+3
        move 1,1(7)
        movem 1,reader
        move 1,2(7)
        movem 1,map_ptr
        move 1,3(7)
        movei 2,result_start
        movei 3,result_count
        movei 010,01010
        movei 011,01111
        movei 012,01212
        movei 013,01313
        movei 014,01414
        movei 015,01515
        movei 016,01616
        pushj 17,d6fs_provider_alloc_run
        move 7,case_ptr
        came 1,4(7)
        jrst failure
        caie 010,01010
        jrst failure
        caie 011,01111
        jrst failure
        caie 012,01212
        jrst failure
        caie 013,01313
        jrst failure
        caie 014,01414
        jrst failure
        caie 015,01515
        jrst failure
        caie 016,01616
        jrst failure
        jumpn 1,advance_case
        move 1,result_start
        came 1,5(7)
        jrst failure
        move 1,result_count
        came 1,6(7)
        jrst failure
advance_case:
        aos case_no
        movei 7,7(7)
        movem 7,case_ptr
        jrst next_case
success:
        setz 1,
        popj 17,
failure:
        move 1,case_no
        popj 17,
        .globl d6fs_freemap_state
d6fs_freemap_state:
        caie 1,reader
        jrst bad_read
        caml 2,reader+3
        jrst bad_read
        add 2,map_ptr
        move 1,(2)
        popj 17,
bad_read:
        jrst 4,0
        .globl kret_neg1
kret_neg1:
        seto 1,
        popj 17,
        .data
        .globl kconst_7_7
kconst_7_7: .word 7,,7
        .globl kconst_5_5
kconst_5_5: .word 5,,5
        .globl d6fs_active_reader
d6fs_active_reader: .word reader
; total,cursor,map,max,status,start,count (all numbers octal)
table:
        .word 014
        .word 0
        .word map_a
        .word 4
        .word 0
        .word 4
        .word 4
        .word 014
        .word 0
        .word map_a
        .word 7
        .word 0
        .word 4
        .word 6
        .word 014
        .word 5
        .word map_a
        .word 6
        .word 0
        .word 4
        .word 6
        .word 014
        .word 5
        .word map_a
        .word 7
        .word 0
        .word 4
        .word 6
        .word 010
        .word 6
        .word map_b
        .word 4
        .word 0
        .word 0
        .word 3
        .word 010
        .word 6
        .word map_b
        .word 2
        .word 0
        .word 6
        .word 2
        .word 010
        .word 0
        .word map_b
        .word 4
        .word 0
        .word 0
        .word 3
        .word 010
        .word 3
        .word map_c
        .word 011
        .word 0
        .word 0
        .word 010
        .word 010
        .word 0
        .word map_d
        .word 1
        .word -1
        .word 0
        .word 0
        .word 010
        .word 0
        .word map_e
        .word 4
        .word -1
        .word 0
        .word 0
        .word 010
        .word 0
        .word map_c
        .word 0
        .word -1
        .word 0
        .word 0
        .word 010
        .word 010
        .word map_c
        .word 1
        .word -1
        .word 0
        .word 0
        .word 0
map_a: .word 0
        .word 0
        .word 1
        .word 1
        .word 0
        .word 0
        .word 0
        .word 0
        .word 0
        .word 0
        .word 1
        .word 0
map_b: .word 0
        .word 0
        .word 0
        .word 1
        .word 1
        .word 1
        .word 0
        .word 0
map_c: .word 0
        .word 0
        .word 0
        .word 0
        .word 0
        .word 0
        .word 0
        .word 0
map_d: .word 1
        .word 1
        .word 1
        .word 1
        .word 1
        .word 1
        .word 1
        .word 1
map_e: .word 0
        .word 1
        .word -1
        .word 0
        .word 0
        .word 0
        .word 0
        .word 0
        .bss
reader: .block 4
case_no: .block 1
case_ptr: .block 1
map_ptr: .block 1
result_start: .block 1
result_count: .block 1
__test_exit: .block 1
