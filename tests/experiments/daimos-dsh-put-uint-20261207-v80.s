; Preserve u_put_uint's output and first-error return contract.
; Three local words contain the shared counted decimal representation.
        .text
        .globl u_put_uint
u_put_uint:
        push 17,010
        push 17,011
        push 17,012
        add 17,[3,,3]
        move 010,1
        movei 1,-2(17)
        pushj 17,u_uint_s6
        move 011,-2(17)
        movei 012,-1(17)
        hrli 012,0440600
pu_loop_v80:
        ildb 2,012
        addi 2,040
        move 1,010
        pushj 17,u_putc
        jumpn 1,pu_error_v80
        sojg 011,pu_loop_v80
        jrst pu_done_v80
pu_error_v80:
        movei 1,1
pu_done_v80:
        sub 17,[3,,3]
        pop 17,012
        pop 17,011
        pop 17,010
        popj 17,
