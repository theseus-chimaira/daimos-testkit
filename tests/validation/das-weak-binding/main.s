.text
.global start
.entry start
start:
    HALT
    MOVEI 1,hook
    .word hook
    .word absent
    POINT 9,absent,8
    POINT 9,slot,8
    .word implementation
implementation:
    POPJ 17,
.equ hook,implementation
.weak hook,absent,slot
.data
slot:
    .word 07000000000
