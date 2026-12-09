#!/usr/bin/env python3
"""Private opt-in structured lifetime candidate from regular sources."""
from pathlib import Path
import sys
repo,dest=map(Path,sys.argv[1:]);dest.mkdir(parents=True,exist_ok=True)
def edit(name,fn):
 p=repo/'system/kernel/proc'/name;s=p.read_text();(dest/name).write_text(fn(s))
def rep(s,a,b):
 assert s.count(a)==1,a
 return s.replace(a,b)
def run(s):
 s=rep(s,'        move    2,1(010)\n        move    3,2(010)\n        pushj   17,proc_child_hierarchy', '''        move    2,1(010)
        ; Only modes 0..2 with optional explicit scoped bit 4.
        tdne    2,[-010]
        jrst    proc_run_hierarchy_bad
        andi    2,3
        move    3,2(010)
        pushj   17,proc_child_hierarchy''')
 s=rep(s,'        tlz     4,0377000              ; no inherited exec identity or catch mask\n        movem   4,PROC_CRED_OFFSET(014)', '''        tlz     4,0377000              ; retain scope, not exec ID/catch
        move    5,1(010)
        trne    5,4
        tlo     4,0400000              ; inherited irreversible lifetime bit
        movem   4,PROC_CRED_OFFSET(014)''')
 s=rep(s,'proc_run_map_done:\n        movei   1,PROC_FILE_TABLE_OFFSET(014)', '''proc_run_map_done:
        ; RUN may have slept. Do not publish under an uncaught fatal owner.
        ; All mapped FILE words remain borrowed until the commit below.
        move    2,file_table
        ldb     3,[POINT 3,040(2),3]
        lsh     3,023
        setca   3,
        and     3,-2(2)
        tlne    3,016
        jrst    proc_run_claimed_bad
        trne    3,1
        jrst    proc_run_claimed_bad
        movei   1,PROC_FILE_TABLE_OFFSET(014)''')
 return s
edit('proc_run.s',run)
def proc(s):
 # Scoped parent holds its stable u-area and slot until all direct children
 # have finished. Descendant invariant follows transitively from RUN.
 s=rep(s,'proc_finish_uarea_retry_v881:\n        move    1,10', '''proc_finish_uarea_retry_v881:
        hlrz    3,(12)
        move    4,PROC_CRED_OFFSET(3)
        jumpl   4,proc_finish_scope_v152
proc_finish_scope_ready_v152:
        move    1,10''')
 s=rep(s,'proc_finish_check_parent_v1768:\n','''proc_finish_scope_v152:
        move    1,10
        pushj   17,proc_scope_drain_v152
        jumpn   1,proc_finish_defer_uarea_v881
        jrst    proc_finish_scope_ready_v152
proc_finish_check_parent_v1768:
''')
 s=rep(s,'        jumpn   1,proc_finish_zombie\n        ; Match orphan adoption:', '''        jumpn   1,proc_finish_zombie
        ; A scoped parent may be in terminal or swap transition, but its
        ; stable slot cannot be released before its direct children.
        ; Keep the zombie linked for its finalizer (or later WAIT).
        move    1,13
        caml    1,proc_high_slot
        jrst    proc_finish_default_adopt_v152
        pushj   17,proc_slot_ptr
        move    2,(1)
        trnn    2,0400000
        jrst    proc_finish_default_adopt_v152
        hlrz    2,2
        jumpe   2,proc_finish_default_adopt_v152
        skipge  PROC_CRED_OFFSET(2)
        jrst    proc_finish_zombie
proc_finish_default_adopt_v152:
        ; Match orphan adoption:''')
 a='proc_event_fatal_other_defer_term_v926:\n        hlrz    1,(012)';s=rep(s,a,'''proc_scope_queue_v152:
        push    17,010
        push    17,011
        push    17,012
        move    010,1
        movei   011,1                  ; mandatory TERM
        move    012,2
'''+a)
 s+='''
        .text
; AC1 = exiting scoped owner. Runs only after VM destruction, before
; u-area release. Non-sleeping scan; never remotely close a child's FILE.
; All children inherited scope at RUN publication. A zombie therefore
; represents a fully finished subtree. A SIDL discard retains the slot
; until its own exact rollback succeeds. Return 1 while any live child
; remains, to reuse the existing post-VM finalizer retry clock.
proc_scope_drain_v152:
        push    17,010
        push    17,011
        push    17,012
        push    17,013
        move    010,1
        movei   011,1
        move    012,proc_table
        addi    012,PROC_WORDS
        setz    013,
proc_scope_scan_v152:
        caml    011,proc_high_slot
        jrst    proc_scope_done_v152
        move    1,2(012)
        lsh     1,-041
        jumpe   1,proc_scope_next_v152
        move    2,(012)
        lsh     2,-010
        andi    2,0377
        came    2,010
        jrst    proc_scope_next_v152
        cain    1,4
        jrst    proc_scope_reap_v152
        movei   013,1
        ; Unpublished or transitioning children must retain ownership.
        cain    1,1
        jrst    proc_scope_next_v152
        move    2,(012)
        trne    2,PROC_TRANSITION_RH
        jrst    proc_scope_next_v152
        trnn    2,0400000
        jrst    proc_scope_next_v152
        hlrz    2,2
        jumpe   2,proc_scope_next_v152
        move    3,PROC_FDCTL_OFFSET(2)
        trne    3,PROC_FATAL_CLOSE_BIT
        jrst    proc_scope_next_v152
        move    1,011
        move    2,012
        pushj   17,proc_scope_queue_v152
        jrst    proc_scope_next_v152
proc_scope_reap_v152:
        setzm   (012)
        setom   1(012)
        setzm   2(012)
proc_scope_next_v152:
        addi    012,PROC_WORDS
        aoja    011,proc_scope_scan_v152
proc_scope_done_v152:
        pushj   17,proc_trim_high
        move    1,013
        pop     17,013
        pop     17,012
        pop     17,011
        pop     17,010
        popj    17,
'''
 return s
edit('proc_pdp6.s',proc)
edit('syscall.h',lambda s:rep(s,'#define SYS_RUN_PGRP_JOIN       2U','#define SYS_RUN_PGRP_JOIN       2U\n/* Explicit structured lifetime; inherited by descendants, survives EXEC. */\n#define SYS_RUN_SCOPED          4U'))
edit('proc.h',lambda s:rep(s,'#define PROC_CRED_OFFSET         0066UL','#define PROC_CRED_OFFSET         0066UL\n#define PROC_CRED_SCOPED         ((kword_t)1UL << 35U)'))
