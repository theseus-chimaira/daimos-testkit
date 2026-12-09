#!/usr/bin/env python3
"""Extend exact V152 structured lifetime with explicit direct-child cancel."""
from pathlib import Path
import subprocess,sys
repo,dest=map(Path,sys.argv[1:]);dest.mkdir(parents=True,exist_ok=True)
base=Path(__file__).resolve().parent.parent/'proc-scoped-lifetime-20261208-v152'/'patch.py'
subprocess.run([sys.executable,str(base),str(repo),str(dest)],check=True)
p=dest/'syscall.h';s=p.read_text();a='#define SYS_PROCCTL_EVENTMASK    055U';assert s.count(a)==1
p.write_text(s.replace(a,a+'''\n/* Cancel only an explicitly scoped direct child. -2 means retry. */
#define SYS_PROCCTL_SCOPE_CANCEL 056U
#define SYS_SCOPE_CANCEL_BUSY    (-2)'''))
p=dest/'proc_pdp6.s';s=p.read_text();a='proc_control_range_v130:\n        caile   1,041';assert s.count(a)==1
s=s.replace(a,'''proc_control_range_v130:
        cain    1,056
        jrst    proc_scope_cancel_v153
        caile   1,041''')
s+='''
        .text
; Explicit lifetime cancellation, not generic event delivery. Authority
; is the exact direct-parent relation plus the irreversible scoped bit
; established at RUN. Ordinary PID/PGRP permissions are unchanged.
; A scoped child cannot detach that lifetime by changing domain/UID.
; Return 0 when queued or already terminal, -2 for temporary transition,
; -1 for invalid/unowned/unmarked live child. No remote FILE close.
proc_scope_cancel_v153:
        jumpe   2,kret_neg1
        caml    2,proc_high_slot
        jrst    kret_neg1
        move    7,2
        move    1,2
        pushj   17,proc_slot_ptr
        move    6,1
        move    3,(6)
        lsh     3,-010
        andi    3,0377
        came    3,proc_current_slot
        jrst    kret_neg1
        move    3,2(6)
        lsh     3,-041
        jumpe   3,kret_neg1
        cain    3,4
        jrst    kret_zero             ; already reaped resources
        cain    3,1
        jrst    kret_neg1             ; unpublished RUN, not caller's PID
        move    4,(6)
        trnn    4,0400000
        jrst    kret_neg1
        hlrz    5,4
        jumpe   5,kret_neg1
        skipge  PROC_CRED_OFFSET(5)
        jrst    proc_scope_cancel_owned_v153
        jrst    kret_neg1
proc_scope_cancel_owned_v153:
        move    3,PROC_FDCTL_OFFSET(5)
        trne    3,PROC_FATAL_CLOSE_BIT
        jrst    kret_zero
        trnn    4,PROC_TRANSITION_RH
        jrst    proc_scope_cancel_queue_v153
        move    3,PROC_FINALIZE_OFFSET(5)
        tlnn    3,PROC_FINALIZE_MARK_LH
        jrst    proc_scope_cancel_busy_v153
        jrst    kret_zero             ; terminal finalizer already owns EXIT
proc_scope_cancel_busy_v153:
        movni   1,2
        popj    17,
proc_scope_cancel_queue_v153:
        move    1,7
        move    2,6
        jrst    proc_scope_queue_v152
'''
p.write_text(s)
