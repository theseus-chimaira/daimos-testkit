; Native pressure fixture: enlarge private VM in one-APR-word quanta
; until real allocator pressure refuses growth. Hold on CTY for a
; read-only host monitor snapshot, then EXIT normally.
        .text
        .globl _start
_start:
        movei   10,04000
grow_v16:
        move    2,10
        uuo     077,052         ; BRK
        jumpl   1,hold_v16
        addi    10,02000
        caig    10,0140000      ; never request more than physical 48K
        jrst    grow_v16
hold_v16:
        movei   2,0136          ; caret marker, emitted only after BRK
        uuo     062,1
        movei   2,015
        uuo     062,1
        movei   2,012
        uuo     062,1
        uuo     061,0
        caie    1,0130          ; X releases the held allocation
        jrst    hold_v16
        setz    1,
        uuo     040,0
        halt    .
