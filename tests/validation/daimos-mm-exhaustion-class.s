; Two used extents in a 010000-word arena leave two separate 02000-word
; gaps. A 03000-word request is fragmented despite 04000 free words.
; At capacity two, a smaller fitting request exhausts descriptor slots.
        .text
        .globl main
main:
        movei   17,__stack-1
        hrli    17,-0400

        ; More words requested than all remaining gaps: -1 shortage.
        movei   1,05000
        pushj   17,alloc
        camn    1,[-1]
        jrst    fragmented
        jrst    fail_1
fragmented:
        movei   1,03000
        pushj   17,alloc
        camn    1,[-2]
        jrst    descriptors
        jrst    fail_2
descriptors:
        movei   1,01000
        pushj   17,alloc
        camn    1,[-3]
        jrst    retained
        jrst    fail_3
retained:
        move    1,mm_extent_count
        caie    1,2
        jrst    fail_4
        move    1,mm_extents
        camn    1,[02000,,02000]
        jrst    retained_second
        jrst    fail_5
retained_second:
        move    1,mm_extents+2
        camn    1,[02000,,06000]
        jrst    recover
        jrst    fail_6
recover:
        movei   1,3
        movem   1,mm_extent_capacity
        movei   1,01000
        pushj   17,alloc
        jumpn   1,fail_7
        move    1,__base
        caie    1,04000
        jrst    fail_8
        move    1,mm_extent_count
        caie    1,3
        jrst    fail_9
        move    1,mm_extents+2
        camn    1,[01000,,04000]
        jrst    final
        jrst    fail_10
final:
        move    1,mm_extents+4
        camn    1,[02000,,06000]
        jrst    success
        jrst    fail_11
success:
        setz    1,
        jrst    done
fail_1: movei 1,1
        jrst done
fail_2: movei 1,2
        jrst done
fail_3: movei 1,3
        jrst done
fail_4: movei 1,4
        jrst done
fail_5: movei 1,5
        jrst done
fail_6: movei 1,6
        jrst done
fail_7: movei 1,7
        jrst done
fail_8: movei 1,010
        jrst done
fail_9: movei 1,011
        jrst done
fail_10: movei 1,012
        jrst done
fail_11: movei 1,013
done:
        movem   1,__test_exit
        jrst    4,0

; Use the production six-argument allocator leaf without compaction,
; FS reclaim or swapping, so it reports the exact first failure cause.
alloc:
        movei   2,01000               ; alignment
        movei   3,1                   ; process type
        movei   4,2                   ; process owner
        movei   5,__base
        push    17,5                  ; sixth argument: &base
        push    17,[0]                ; fifth argument: LOW
        pushj   17,mm_alloc_aligned_noreclaim
        sub     17,[2,,2]
        popj    17,

        .data
        .globl mm_arena_count
mm_arena_count: .word 1
        .globl mm_arenas
mm_arenas: .word 010000,,02000
        .globl mm_extent_capacity
mm_extent_capacity: .word 2
        .globl mm_extent_count
mm_extent_count: .word 2
        .globl mm_extents
mm_extents: .word 02000,,02000
        .word 01,,2
        .word 02000,,06000
        .word 01,,3
        .block 4
__base: .word 0
        .bss
__stack: .block 0400
        .globl __test_exit
__test_exit: .block 1
