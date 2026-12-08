	.abi native71
	.text
keys%0:
	.long	44660948994
	.long	41603825667
	.long	59737819461
	.long	57693870853
	.long	39285424131
	.long	38148132868
	.long	37138373509
	.long	41490055170
	.long	39455444996
	.long	40592879620
	.long	40509636611
	.long	36214669315
	.long	39443234818
	.long	40480165892
	.long	44795166722
	.long	50194284547
	.long	51304726530
	.long	56515551236
	.long	59736776708
dsh_keyword:
	caie 1,1
	jrst %L13
	move 4,2
	tlc 4,0400000
	camg 4,[-0377777777777]
	jrst %L13
	camle 4,[-0377777777773]
	jrst %L13
	ior 2,3
	movei 4,0
	trne 3,077
	jrst %L13
%L9:
	move 1,4
	addi 1,1
	move 6,keys%0(4)
	camn 6,2
	jrst %L1
	move 4,1
	cail 1,0
	cail 1,023
	trna
	jrst %L9
%L13:
	movei 1,0
%L1:
	popj 17,


	.globl	dsh_record_kw
dsh_record_kw:
	move 4,1
	hrrz 2,(1)
	cail 2,2
	cail 2,6
	jrst %L17
	ldb 1,[POINT 5,(1),17]
	move 3,1(4)
	jrst dsh_keyword
%L17:
	movei 1,0
	popj 17,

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
