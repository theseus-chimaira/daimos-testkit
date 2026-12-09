#!/usr/bin/env python3
"""Private prototype. Do not write to the production repository."""
from pathlib import Path
import sys
repo,dest=map(Path,sys.argv[1:]);dest.mkdir(parents=True,exist_ok=True)
p=repo/'system/kernel/proc/proc_pdp6.s';s=p.read_text();a='''proc_control_range_v130:
        caile   1,041''';assert s.count(a)==1
s=s.replace(a,'''proc_control_range_v130:
        cain   1,056
        jrst    proc_tree_term_v151
        caile   1,041''')
# A distinct deferred-only entry preserves existing register-frame contract.
a='''proc_event_fatal_other_defer_term_v926:
        hlrz    1,(012)''';assert s.count(a)==1
s=s.replace(a,'''proc_tree_queue_v151:
        push    17,010
        push    17,011
        push    17,012
        move    010,1
        movei   011,1                  ; mandatory TERM
        move    012,2                  ; validated descriptor
proc_event_fatal_other_defer_term_v926:
        hlrz    1,(012)''')
s+='''
        .text
; V151 experimental connected-subtree TERM. No remote close or sleep.
; AC2 direct child root, caller must own root as a child (not just UID0).
; Two scans: validate every member before queuing any event. Parent walks
; are bounded by proc_high_slot; no new permanent memory or stack array.
proc_tree_term_v151:
        push    17,010
        push    17,011
        push    17,012
        push    17,013
        push    17,014
        move    010,2
        jumpe   010,proc_tree_bad_v151
        caml    010,proc_high_slot
        jrst    proc_tree_bad_v151
        move    1,010
        pushj   17,proc_slot_ptr
        move    2,(1)
        lsh     2,-010
        andi    2,0377
        came    2,proc_current_slot
        jrst    proc_tree_bad_v151
        move    1,2(1)
        and     1,[0300000000000]
        jumpe   1,proc_tree_bad_v151
        setz    014,                  ; preflight pass
        move    1,proc_current_ptr
        hlrz    1,(1)
        move    013,PROC_FDCTL_OFFSET(1)
proc_tree_scan_start_v151:
        movei   011,1
        move    012,proc_table
        addi    012,PROC_WORDS
proc_tree_scan_v151:
        caml    011,proc_high_slot
        jrst    proc_tree_pass_done_v151
        ; FREE and ZOMBIE carry no live execution. SIDL/transition must
        ; be detected by the preflight, not silently skipped.
        move    1,2(012)
        lsh     1,-041
        jumpe   1,proc_tree_next_v151
        caie    1,4
        jrst    proc_tree_walk_start_v151
        jrst    proc_tree_next_v151
proc_tree_walk_start_v151:
        move    1,011
        move    7,proc_high_slot
proc_tree_walk_v151:
        came    1,010
        jrst    proc_tree_parent_v151
        jrst    proc_tree_member_v151
proc_tree_parent_v151:
        jumpe   1,proc_tree_next_v151
        caml    1,proc_high_slot
        jrst    proc_tree_bad_v151
        move    2,1
        lsh     2,1
        add     2,1
        add     2,proc_table
        move    1,(2)
        lsh     1,-010
        andi    1,0377
        sojg    7,proc_tree_walk_v151
        jrst    proc_tree_bad_v151      ; corrupt ancestry cycle
proc_tree_member_v151:
        jumpn   014,proc_tree_mark_v151
        move    1,2(012)
        lsh     1,-041
        caie    1,2
        cain   1,3
        jrst    proc_tree_state_ok_v151
        cain    1,6
        jrst    proc_tree_state_ok_v151
        jrst    proc_tree_bad_v151
proc_tree_state_ok_v151:
        move    4,(012)
        trne    4,PROC_TRANSITION_RH
        jrst    proc_tree_bad_v151
        trnn    4,0400000
        jrst    proc_tree_bad_v151
        hlrz    4,4
        jumpe   4,proc_tree_bad_v151
        move    5,PROC_FDCTL_OFFSET(4)
        trne    5,PROC_FATAL_CLOSE_BIT
        jrst    proc_tree_bad_v151
        xor     5,013
        tdne    5,[01774000]
        jrst    proc_tree_bad_v151
        pushj   17,proc_event_uid_check
        jumpn   1,proc_tree_bad_v151
        jrst    proc_tree_next_v151
proc_tree_mark_v151:
        move    1,011
        move    2,012
        pushj   17,proc_tree_queue_v151
proc_tree_next_v151:
        addi    012,PROC_WORDS
        aoja    011,proc_tree_scan_v151
proc_tree_pass_done_v151:
        aoj     014,
        caige   014,2
        jrst    proc_tree_scan_start_v151
        setz    1,
        jrst    proc_tree_return_v151
proc_tree_bad_v151:
        seto    1,
proc_tree_return_v151:
        pop     17,014
        pop     17,013
        pop     17,012
        pop     17,011
        pop     17,010
        popj    17,
'''
(dest/'proc_pdp6.s').write_text(s)
p=repo/'system/kernel/proc/syscall.h';s=p.read_text();a='#define SYS_PROCCTL_EVENTMASK    055U';assert s.count(a)==1;s=s.replace(a,a+'\n/* Experimental V151: queue TERM on a connected direct-child subtree. */\n#define SYS_PROCCTL_TREE_TERM    056U');(dest/'syscall.h').write_text(s)
