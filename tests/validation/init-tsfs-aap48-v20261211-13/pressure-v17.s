; Host-controlled, bounded BRK pressure. P marks a completed step
; (including the initial query); G requests exactly one more quantum,
; X releases the allocation. E marks a returned error, not fatal OOM.
; No stack or C runtime. Ordinary unmodified native syscall ABI.
        .text
        .globl _start
_start:
        setz    2,
        uuo     077,052
        jumpl   1,refused_v17
        move    10,1
        addi    10,01777
        andi    10,0776000
ready_v17:
        movei   2,0120          ; P
        jrst    mark_v17
refused_v17:
        movei   2,0105          ; E
mark_v17:
        uuo     062,1
        movei   2,015
        uuo     062,1
        movei   2,012
        uuo     062,1
input_v17:
        uuo     061,0
        caie    1,0107          ; G
        jrst    exit_check_v17
        addi    10,02000
        move    2,10
        uuo     077,052
        came    1,10
        jrst    refused_v17
        jrst    ready_v17
exit_check_v17:
        caie    1,0130          ; X
        jrst    input_v17
        setz    1,
        uuo     040,0
        halt    .
