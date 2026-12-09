; Private design experiment, no production ABI change.
; Shared regular-file cursor: [offset36, reference count, unlocked event].
; A spare descriptor LH bit (040) selects this representation. The old
; two-word descriptor and canonical vnode stay intact. Ordinary FILEs
; need no allocation. MM_DYNAMIC owner 015 is provisional in this test.
        .text
        .globl  file_share_cursor_v142
        .globl  file_cursor_lock_v142
        .globl  file_cursor_unlock_v142
        .globl  file_cursor_drop_v142
        .globl  file_commit_refs_v142
        .globl  mm_alloc
        .globl  mm_free
        .globl  proc_wait_event_intr
        .globl  proc_wakeup_event
        .globl  pipe_add_refs
; AC1 = validated stable descriptor entry. Returns 0 on success.
; Promotion is a separate transaction: no target is closed first.
file_share_cursor_v142:
        move    2,(1)
        tlnn    2,030
        jrst    kret_zero              ; positionless/nonregular: no-op
        tlne    2,040
        jrst    kret_zero              ; already promoted
        push    17,010
        move    010,1
        push    17,[0]
        movei   5,(17)
        push    17,5
        movei   1,3
        movei   2,3
        movei   3,015
        setz    4,
        pushj   17,mm_alloc
        sub     17,kconst_1_1
        jumpn   1,fscr_promote_done
        move    2,(17)
        move    3,1(010)
        movem   3,(2)
        movei   3,1
        movem   3,1(2)
        setom   2(2)
        movem   2,1(010)
        movsi   3,040
        iorm    3,(010)
fscr_promote_done:
        sub     17,kconst_1_1
        pop     17,010
        popj    17,
; AC1=descriptor entry; return offset address, zero on interruption.
; Preserve AC5, the bulk READ/WRITE selector, across scheduler wait.
; No sleeping with provider lock already held. No pointer to user VM.
file_cursor_lock_v142:
        move    2,(1)
        tlne    2,040
        jrst    fscr_lock_shared
        addi    1,1
        popj    17,
fscr_lock_shared:
        push    17,010
        push    17,5
        move    010,1(1)
fscr_lock_retry:
        skipn   2(010)
        jrst    fscr_lock_wait
        setzm   2(010)
        move    1,010
        jrst    fscr_lock_done
fscr_lock_wait:
        movei   1,2(010)
        pushj   17,proc_wait_event_intr
        jumpe   1,fscr_lock_retry
        setz    1,
fscr_lock_done:
        pop     17,5
        pop     17,010
        popj    17,
; AC10 descriptor, AC11 offset pointer, AC1 return value. Preserve result.
file_cursor_unlock_v142:
        jumpe   011,fscr_unlock_done
        move    2,(010)
        tlnn    2,040
        popj    17,
        push    17,1
        movei   1,2(011)
        setom   (1)
        pushj   17,proc_wakeup_event
        pop     17,1
fscr_unlock_done:
        popj    17,
; AC1 descriptor; ordinary close has already synced. Nonfinal close
; cannot free the object even if another descriptor owns its lock.
; Final free refusal leaves reference and descriptor unchanged.
file_cursor_drop_v142:
        move    2,(1)
        tlnn    2,040
        jrst    kret_zero
        move    1,1(1)
        move    2,1(1)
        jumple  2,kret_neg1
        caie    2,1
        jrst    fscr_drop_nonfinal
        skipe   2(1)
        jrst    fscr_drop_last
        jrst    kret_neg1              ; impossible active last owner
fscr_drop_last:
        movei   2,3
        movei   3,015
        jrst    mm_free
fscr_drop_nonfinal:
        sos     1(1)
        jrst    kret_zero
; Child table is provisional until ALL maps validate. Publish shared
; refs only at the existing pipe-reference commit boundary.
file_commit_refs_v142:
        move    2,1
        movei   3,020
fscr_commit_loop:
        move    4,(2)
        tlnn    4,040
        jrst    fscr_commit_next
        move    4,1(2)
        aos     1(4)
fscr_commit_next:
        addi    2,2
        sojg    3,fscr_commit_loop
        jrst    pipe_add_refs
