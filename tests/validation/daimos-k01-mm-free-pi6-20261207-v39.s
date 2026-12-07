; Source-linked MM free: exact owner/pin refusal and PI6-only exclusion.
; The runner observes the real PI bits and injects a scheduler-side pin
; before lock acquisition and, in an unsafe mutant, at the delete edge.
        .text
        .globl main
main:
        cono    0004,02026             ; enable PI3, PI5, PI6
        cono    0004,000200            ; global PI on
        pushj   17,setup_v39
        movei   1,04000
        movei   2,1
        movei   3,7                    ; wrong owner
        pushj   17,mm_free
        came    1,[-4]
        jrst    fail1_v39
        pushj   17,unchanged_v39
        jumpn   1,fail1_v39

        pushj   17,setup_v39
        movei   1,04000
        movei   2,2                    ; wrong type
        movei   3,2
        pushj   17,mm_free
        came    1,[-4]
        jrst    fail2_v39
        pushj   17,unchanged_v39
        jumpn   1,fail2_v39

        pushj   17,setup_v39
        movei   1,06000                ; absent base
        movei   2,1
        movei   3,2
        pushj   17,mm_free
        came    1,[-4]
        jrst    fail3_v39
        pushj   17,unchanged_v39
        jumpn   1,fail3_v39

        pushj   17,setup_v39
        move    1,[021,,02]            ; two physical pins
        movem   1,mm_extents+3
        pushj   17,release_v39
        came    1,[-5]
        jrst    fail4_v39
        move    1,mm_extents+3
        came    1,[021,,02]
        jrst    fail4_v39
        move    1,[01,,02]
        movem   1,mm_extents+3
        pushj   17,unchanged_v39
        jumpn   1,fail4_v39

        pushj   17,setup_v39
        setom   inject_lock_v39
        pushj   17,release_v39
        came    1,[-5]
        jrst    fail5_v39
        move    1,mm_extents+3
        came    1,[011,,02]
        jrst    fail5_v39
        move    1,[01,,02]
        movem   1,mm_extents+3
        pushj   17,unchanged_v39
        jumpn   1,fail5_v39

        ; Successful middle deletion must shift both following entries.
        pushj   17,setup_v39
        setom   inject_delete_v39
        pushj   17,release_v39
        jumpn   1,fail6_v39
        pushj   17,deleted_v39
        jumpn   1,fail6_v39

        ; Nested lock: do not reenable PI6 if the caller disabled it.
        cono    0004,01002
        pushj   17,setup_v39
        pushj   17,release_v39
        jumpn   1,fail7_v39
        pushj   17,deleted_v39
        jumpn   1,fail7_v39

        ; A globally disabled caller keeps that gate closed on return.
        ; Individual PI6 state must still be restored exactly.
        cono    0004,02002
        cono    0004,000400
        pushj   17,setup_v39
        pushj   17,release_v39
        jumpn   1,fail8_v39
        pushj   17,deleted_v39
        jumpn   1,fail8_v39
        setz    1,
        popj    17,

release_v39:
        movei   1,04000
        movei   2,1
        movei   3,2
        jrst    mm_free

setup_v39:
        movei   1,4
        movem   1,mm_extent_count
        move    1,[table_v39,,mm_extents]
        blt     1,mm_extents+7
        setzm   inject_lock_v39
        setzm   inject_delete_v39
        setzm   injected_v39
        setzm   pi_bad_v39
        coni    0004,1
        andi    1,0226
        movem   1,expected_pi_v39
        trz     1,000002
        movem   1,expected_locked_v39
        popj    17,

unchanged_v39:
        move    1,mm_extent_count
        caie    1,4
        jrst    bad_table_v39
        setz    2,
unchanged_loop_v39:
        move    1,mm_extents(2)
        came    1,table_v39(2)
        jrst    bad_table_v39
        caie    2,7
        aoja    2,unchanged_loop_v39
        jrst    check_pi_v39

deleted_v39:
        move    1,mm_extent_count
        caie    1,3
        jrst    bad_table_v39
        move    1,mm_extents
        came    1,table_v39
        jrst    bad_table_v39
        move    1,mm_extents+1
        came    1,table_v39+1
        jrst    bad_table_v39
        movei   2,2
deleted_loop_v39:
        move    1,mm_extents(2)
        came    1,table_v39+2(2)
        jrst    bad_table_v39
        caie    2,5
        aoja    2,deleted_loop_v39
        skipn   injected_v39
        jrst    check_pi_v39
bad_table_v39:
        seto    1,
        popj    17,

check_pi_v39:
        skipn   pi_bad_v39
        jrst    check_restore_v39
        jrst    bad_table_v39
check_restore_v39:
        coni    0004,1
        andi    1,0226
        came    1,expected_pi_v39
        jrst    bad_table_v39
        setz    1,
        popj    17,

fail1_v39: movei 1,1
        popj 17,
fail2_v39: movei 1,2
        popj 17,
fail3_v39: movei 1,3
        popj 17,
fail4_v39: movei 1,4
        popj 17,
fail5_v39: movei 1,5
        popj 17,
fail6_v39: movei 1,6
        popj 17,
fail7_v39: movei 1,7
        popj 17,
fail8_v39: movei 1,010
        popj 17,

table_v39:
        .word 02000,,02000
        .word 01,,01
        .word 01000,,04000
        .word 01,,02
        .word 01000,,07000
        .word 03,,03
        .word 02000,,010000
        .word 04,,04

        .bss
        .globl mm_extent_count
        .globl mm_extents
        .globl inject_lock_v39
        .globl inject_delete_v39
        .globl injected_v39
        .globl pi_bad_v39
        .globl expected_locked_v39
        .globl __test_exit
mm_extent_count: .block 1
mm_extents: .block 010
inject_lock_v39: .block 1
inject_delete_v39: .block 1
injected_v39: .block 1
pi_bad_v39: .block 1
expected_pi_v39: .block 1
expected_locked_v39: .block 1
__test_exit: .block 1
