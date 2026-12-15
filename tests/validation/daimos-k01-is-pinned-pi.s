; Real PDP-6 mm_is_pinned returns one atomic advisory MM snapshot.
; The instrumented MM leaf changes the descriptor after lookup only
; when PI remains globally enabled; an unsafe implementation is caught.
        .text
        .globl main
main:
        cono    0004,000200
        pushj   17,reset
        setom   inject
        movei   1,02000
        pushj   17,mm_is_pinned
        jumpn   1,fail1
        skipn   injected
        jrst    check_unpinned
        jrst    fail2
check_unpinned:
        move    1,mm_extents+1
        came    1,[01,,02]
        jrst    fail3
        coni    0004,1
        trnn    1,000200
        jrst    fail4

        ; A pinned extent remains pinned under a stable read.
        move    1,[011,,02]
        movem   1,mm_extents+1
        movei   1,02000
        pushj   17,mm_is_pinned
        caie    1,1
        jrst    fail5

        ; Missing base still returns false without observing a slot.
        movei   1,03000
        pushj   17,mm_is_pinned
        jumpn   1,fail6

        ; A caller with PI already disabled must not be reenabled.
        cono    0004,000400
        movei   1,02000
        pushj   17,mm_is_pinned
        caie    1,1
        jrst    fail7
        coni    0004,1
        trne    1,000200
        jrst    fail8
        setz    1,
        popj    17,

reset:
        movei   1,1
        movem   1,mm_extent_count
        move    1,[02000,,02000]
        movem   1,mm_extents
        move    1,[01,,02]
        movem   1,mm_extents+1
        setzm   inject
        setzm   injected
        popj    17,

fail1: movei 1,1
        popj 17,
fail2: movei 1,2
        popj 17,
fail3: movei 1,3
        popj 17,
fail4: movei 1,4
        popj 17,
fail5: movei 1,5
        popj 17,
fail6: movei 1,6
        popj 17,
fail7: movei 1,7
        popj 17,
fail8: movei 1,010
        popj 17,

        .bss
        .globl mm_extent_count
        .globl mm_extents
        .globl inject
        .globl injected
        .globl __test_exit
mm_extent_count: .block 1
mm_extents: .block 4
inject: .block 1
injected: .block 1
__test_exit: .block 1
