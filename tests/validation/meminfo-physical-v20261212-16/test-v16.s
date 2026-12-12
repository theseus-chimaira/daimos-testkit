; Native MEMINFO accounting regression, linked against the entire syscall.
; All descriptors and counters are synthetic. No guest or host state is read.
        .text
        .globl main
main:
        movei   1,info
        pushj   17,sys_meminfo
        jumpn   1,fail_call
        move    1,info+2
        caie    1,04510        ; 2048 resident + 328 u-area
        jrst    fail_resident
        move    1,info+5
        caie    1,2            ; live process and zombie, no FREE slot
        jrst    fail_slots
        move    1,info+6
        caie    1,3
        jrst    fail_slots
        move    1,info+7
        caie    1,1
        jrst    fail_files
        move    1,info+010
        caie    1,020
        jrst    fail_files
        skipn   info+3
        skipe   info+4
        jrst    fail_memfs
        ; Packed state: the logical VM size stays 2048. Only 1024
        ; physical user words remain. Pins must not affect the count.
        move    1,[02000,,050000]
        movem   1,mm_extents
        move    1,[014,,1]     ; pin count 1, type PACKED_PROCESS=4
        movem   1,mm_extents+1
        move    1,[04000,,0]
        movem   1,processes+1
        movei   1,info
        pushj   17,sys_meminfo
        jumpn   1,fail_call
        move    1,info+2
        caie    1,02510        ; 1024 packed + 328 u-area
        jrst    fail_packed
        ; Restore transient: separate physical destination and source.
        move    1,[04000,,060000]
        movem   1,mm_extents+6
        move    1,[011,,1]     ; pinned resident destination
        movem   1,mm_extents+7
        movei   1,4
        movem   1,mm_extent_count
        movei   1,info
        pushj   17,sys_meminfo
        jumpn   1,fail_call
        move    1,info+2
        caie    1,06510        ; both user extents + one u-area
        jrst    fail_restore
        ; No user extent: disk-swapped/zero-tail shape. Neither a
        ; zombie's all-ones VM nor a logical nonresident VM is RAM.
        setzm   mm_extent_count
        movei   1,info
        pushj   17,sys_meminfo
        jumpn   1,fail_call
        move    1,info+2
        caie    1,0510
        jrst    fail_empty
        setz    1,
        popj    17,
fail_call:     movei 1,1
        popj 17,
fail_resident: movei 1,2
        popj 17,
fail_slots:    movei 1,3
        popj 17,
fail_files:    movei 1,4
        popj 17,
fail_memfs:    movei 1,5
        popj 17,
fail_packed:   movei 1,6
        popj 17,
fail_restore:  movei 1,7
        popj 17,
fail_empty:    movei 1,010
        popj 17,

        .data
        .globl mm_core_words
mm_core_words: .word 0200000
        .globl mm_extent_count
mm_extent_count: .word 3
        .globl mm_extents
mm_extents:
        .word 04000,,050000
        .word 011,,1
        .word 0200,,054000
        .word 2,,1             ; MODULE, same numeric owner, excluded
        .word 0510,,054200
        .word 3,,01001         ; U-area is counted via process metadata
        .word 0
        .word 0
        .globl proc_table
proc_table: .word processes
        .globl proc_high_slot
proc_high_slot: .word 3
        .globl proc_slots
proc_slots: .word 3
        .globl proc_comm_words
proc_comm_words: .word 0
processes:
        .word 0400000
        .word 04000,,050000
        .word 0200000,,0
        .word 0
        .word -1
        .word 0500000,,0
        .word 0
        .word -1
        .word 0
        .globl file_table
file_table: .word files
files: .word 1
        .block 037
        .bss
info: .block 011
        .globl __test_exit
__test_exit: .block 1
