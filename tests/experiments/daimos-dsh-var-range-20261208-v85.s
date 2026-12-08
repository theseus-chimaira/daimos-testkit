; Private DSH range lookup: AC1 state, AC2 counted input,
; AC3 first, AC4 end (exclusive). Valid names are nonempty.
; Expansion owns the variable scratch for this operation. No live
; value is borrowed across lookup; the common getter consumes the
; name before replacing scratch with the resulting value.
        .text
        .globl dsh_var_get_range
 dsh_var_get_range:
        jumpl   3,dvr_miss_v85
        caile   4,0100
         jrst   dvr_miss_v85
        hrrz    6,(2)
        camle   4,6
         jrst   dvr_miss_v85
        sub     4,3
        jumple  4,dvr_miss_v85
        movem   4,dsh_var_scratch
        move    7,4
        ; Only the last word can contain unused bits. The byte loop
        ; overwrites every significant digit, so clear that word first.
        move    5,4
        addi    5,5
        idivi   5,6
        setzm   dsh_var_scratch(5)
        idivi   3,6
        addi    2,1(3)
        imuli   4,6
        movn    4,4
        addi    4,044
        lsh     4,014
        iori    4,0600
        hrl     2,4
        movei   5,dsh_var_scratch+1
        hrli    5,0440600
 dvr_loop_v85:
        ildb    0,2
        idpb    0,5
        sojg    7,dvr_loop_v85
        movei   2,dsh_var_scratch
        jrst    dsh_var_get
 dvr_miss_v85:
        setz    1,
        popj    17,
