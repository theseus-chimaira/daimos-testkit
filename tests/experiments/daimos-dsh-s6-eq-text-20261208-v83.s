; Compare the fixed DSH SIXBIT object to a native 9-bit C string.
; AC1 object, AC2 byte pointer. ASCII a..z fold to uppercase only.
; Every valid length is <=64, and longer malformed objects could
; never match the former getter-based implementation.
        .text
        .globl dsh_s6_eq_text
dsh_s6_eq_text:
        jumpe 1,eqtext_no_v83
        jumpe 2,eqtext_no_v83
        move 3,(1)
        jumpl 3,eqtext_no_v83
        caile 3,0100
         jrst eqtext_no_v83
        jumpe 3,eqtext_end_v83
        addi 1,1
        hrli 1,0440600
eqtext_loop_v83:
        ldb 4,2
        jumpe 4,eqtext_no_v83
        cail 4,0141
         caile 4,0172
          jrst eqtext_upper_v83
        subi 4,040
eqtext_upper_v83:
        ildb 5,1
        addi 5,040
        came 4,5
         jrst eqtext_no_v83
        ibp 2
        sojg 3,eqtext_loop_v83
eqtext_end_v83:
        ldb 4,2
        skipe 4
         jrst eqtext_no_v83
        movei 1,1
        popj 17,
eqtext_no_v83:
        setz 1,
        popj 17,
