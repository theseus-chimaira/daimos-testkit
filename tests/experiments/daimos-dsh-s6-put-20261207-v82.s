; Fixed DSH SIXBIT object. Retain the old 66-character storage bound;
; dsh_s6_get returns -1 for positions 64 and 65, even in a malformed
; object. Reproduce that output and first-error behavior exactly.
        .text
        .globl dsh_s6_put
dsh_s6_put:
        jumpe 2,dsh_put_bad_v82
        move 3,(2)
        jumpl 3,dsh_put_bad_v82
        caig 3,0100
         jrst u_put_s6
        caile 3,0102
         jrst dsh_put_bad_v82
        ; Exceptional lengths are outside the valid 64-character DSH
        ; contract. Use the same character getter as the old routine.
        push 17,010
        push 17,011
        push 17,012
        move 010,1
        move 011,2
        setz 012,
dsh_put_loop_v82:
        move 1,011
        move 2,012
        pushj 17,dsh_s6_get
        move 2,1
        move 1,010
        pushj 17,u_putc
        jumpn 1,dsh_put_fail_v82
        aoj 012,
        camge 012,(011)
         jrst dsh_put_loop_v82
        jrst dsh_put_ret_v82
dsh_put_fail_v82:
        movei 1,1
dsh_put_ret_v82:
        pop 17,012
        pop 17,011
        pop 17,010
        popj 17,
dsh_put_bad_v82:
        seto 1,
        popj 17,
