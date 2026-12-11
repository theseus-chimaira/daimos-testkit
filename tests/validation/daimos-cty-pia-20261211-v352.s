; Actual device PI wiring: ready survives PIA=0, but its request must not.
; All constants octal. Keep all other PI levels disabled.
        .text
        .globl main,__test_exit
main:
        move 1,[jsr pi4_v352]
        movem 1,050
        cono 0004,010000
        cono 0120,014                 ; output ready, assigned PI4
        cono 0120,0                   ; disable while READY is still true
        coni 0120,1
        trnn 1,010
        jrst bad_v352
        cono 0004,02210              ; enable global PI and PI4
        jfcl
        jfcl
        skipn count_v352
        jrst input_v352
        movei 1,1
        iorm 1,errors_v352
input_v352:
        cono 0004,000400
        setzm count_v352
        cono 0120,0204               ; clear output ready, select PI4
        cono 0120,044                ; input ready, assigned PI4
        cono 0120,0
        coni 0120,1
        trnn 1,040
        jrst bad_v352
        cono 0004,000200
        jfcl
        jfcl
        skipn count_v352
        jrst positive_v352
        movei 1,2
        iorm 1,errors_v352
positive_v352:
        ; Reassignment with ready status must actually assert PI4 again.
        cono 0004,000400
        setzm count_v352
        cono 0120,014
        cono 0120,0
        cono 0120,4
        cono 0004,000200
        jfcl
        jfcl
        move 1,count_v352
        caie 1,1
        jrst bad_v352
        cono 0004,010000
        move 1,errors_v352
        popj 17,
bad_v352:
        cono 0004,010000
        movei 1,0100
        popj 17,
pi4_v352:
        .word 0
        push 17,1
        aos count_v352
        cono 0120,01204              ; clear both ready flags, PI4 assigned
        pop 17,1
        jrst 012,@pi4_v352
        .bss
count_v352: .block 1
errors_v352: .block 1
__test_exit: .block 1
