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

	.globl	dsh_s6_eq_text
dsh_s6_eq_text:
	add 017,[4,,4]
	movei 0,0777775(017)
	hrli 0,010
	blt 0,(017)
	move 012,1
	move 011,2
	jumpe 1,%L32
	jumpn 2,%L19
%L32:
	movei 1,0
	jrst %L18
%L19:
	movei 013,0
	skipl 6,(1)
	cail 6,1
	trna
	jrst %L30
%L28:
	ldb 4,011
	ibp 011
	movei 1,0
	jumpe 4,%L18
	move 010,4
	cail 4,0141
	cail 4,0173
	jrst %L26
	subi 010,040
%L26:
	move 1,012
	move 2,013
	pushj 17,dsh_s6_get
	came 1,010
	jrst %L32
	aos 3,013
	tlc 3,0400000
	move 4,(012)
	tlc 4,0400000
	camge 3,4
	jrst %L28
%L30:
	ldb 011,011
	skipe 011
	tdza 1,1
	movei 1,1
%L18:
	movei 0,010
	hrli 0,0777775(017)
	blt 0,013
	sub 017,[4,,4]
	popj 17,

	.globl	dsh_s6_put
dsh_s6_put:
	push 017,010
	push 017,011
	push 017,012
	move 012,1
	move 010,2
	jumpe 2,%L35
	move 4,(2)
	tlc 4,0400000
	camg 4,[-0377777777676]
	jrst %L34
%L35:
	seto 1,
	jrst %L33
%L44:
	movei 1,1
	jrst %L33
%L34:
	movei 011,0
	camge 4,[-0377777777777]
	jrst %L43
%L41:
	move 1,010
	move 2,011
	pushj 17,dsh_s6_get
	move 2,1
	move 1,012
	pushj 17,u_putc
	jumpn 1,%L44
	aos 3,011
	tlc 3,0400000
	move 4,(010)
	tlc 4,0400000
	camge 3,4
	jrst %L41
%L43:
	movei 1,0
%L33:
	pop 017,012
	pop 017,011
	pop 017,010
	popj 17,

