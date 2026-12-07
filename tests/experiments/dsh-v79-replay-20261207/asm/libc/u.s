	.abi native71
	.data
	.align	2
u_text_sink_fd:
	.long	68719476735
	.text
	.globl	u_write_words_all
u_write_words_all:
	add 017,[6,,6]
	movei 0,0777773(017)
	hrli 0,010
	blt 0,(017)
	move 015,1
	move 014,2
	move 012,3
	jumpl 1,%L18
	jumpn 2,%L2
	jumpe 3,%L22
	jrst %L18
%L2:
	jumpe 3,%L22
	pushj 17,dsys_write_words
	movei 4,0
	camn 1,012
	jrst %L1
	jumple 1,%L18
	move 4,1
	tlc 4,0400000
	move 011,012
	tlc 011,0400000
	camle 4,011
	jrst %L18
	move 010,1
	caml 4,011
	jrst %L22
%L19:
	move 2,014
	add 2,010
	move 013,012
	sub 013,010
	move 1,015
	move 3,013
	pushj 17,dsys_write_words
	jumple 1,%L18
	move 3,1
	tlc 3,0400000
	move 4,013
	tlc 4,0400000
	camg 3,4
	jrst %L17
%L18:
	seto 4,
	jrst %L1
%L17:
	add 010,1
	move 4,010
	tlc 4,0400000
	camge 4,011
	jrst %L19
%L22:
	movei 4,0
%L1:
	move 1,4
	movei 0,010
	hrli 0,0777773(017)
	blt 0,015
	sub 017,[6,,6]
	popj 17,

u_text_sink_emit:
	setzb 4,5
	movei 3,1
	skipge u_text_sink_fd
	jrst %L23
	skipe u_text_sink_chars
	jrst %L25
	movei 3,0
	jumpe 1,%L23
%L25:
	move 6,u_text_sink_chars
	tlo 6,010000
	movem 6,u_text_sink_record
	move 3,u_text_sink_chars
	addi 3,5
	move 5,3
	move 4,3
	lsh 4,-43
	tlz 5,0400000
	divi 4,6
	move 3,4
	addi 3,1
	move 1,u_text_sink_fd
	movei 2,u_text_sink_record
	pushj 17,u_write_words_all
	movei 3,1
	jumpn 1,%L23
	setzm u_text_sink_chars
%L35:
	setzm u_text_sink_record(3)
	addi 3,1
	cail 3,0
	cail 3,054
	trna
	jrst %L35
	movei 3,0
%L23:
	move 1,3
	popj 17,

	.globl	u_text_sink_attach
u_text_sink_attach:
	jumpl 1,%L40
	skipge u_text_sink_fd
	jrst %L39
%L40:
	seto 1,
	jrst %L38
%L39:
	movem 1,u_text_sink_fd
	setzb 4,u_text_sink_chars
%L45:
	setzm u_text_sink_record(4)
	addi 4,1
	cail 4,0
	cail 4,054
	trna
	jrst %L45
	movei 1,0
%L38:
	popj 17,


	.globl	u_text_sink_detach
u_text_sink_detach:
	movei 1,0
	skipge u_text_sink_fd
	jrst %L49
	pushj 17,u_text_sink_emit
	setom u_text_sink_fd
	skipe 1
	tdza 1,1
	movei 1,1
	subi 1,1
%L49:
	popj 17,

	.globl	u_putc
u_putc:
	push 017,010
	push 017,011
	setzb 010,011
	camn 1,u_text_sink_fd
	jrst %L54
	pushj 17,dsys_writechar
	skipe 1
	movei 1,1
	jrst %L53
%L54:
	movei 1,0
	cain 2,015
	jrst %L53
	caie 2,012
	jrst %L56
	movei 1,1
	pop 017,011
	pop 017,010
	jrst u_text_sink_emit
%L56:
	subi 2,040
	cail 2,0
	cail 2,0100
	jrst %L58
	move 4,u_text_sink_chars
	cail 4,0
	cail 4,0402
	trna
	jrst %L57
%L58:
	movei 1,1
	jrst %L53
%L57:
	aos u_text_sink_chars
	move 011,4
	move 010,4
	lsh 010,-43
	tlz 011,0400000
	divi 010,6
	move 6,011
	muli 6,6
	trne 6,1
	tloa 7,0400000
	tlz 7,0400000
	movei 4,036
	sub 4,7
	lsh 2,0(4)
	iorm 2,u_text_sink_record+1(010)
	movei 1,0
%L53:
	pop 017,011
	pop 017,010
	popj 17,

	.globl	u_puts
u_puts:
	push 017,010
	push 017,011
	push 017,012
	move 012,1
	move 010,2
	movei 4,1
	movei 011,0
	jumpn 2,%L61
	jrst %L59
%L75:
	move 2,7
	add 6,010
	move 4,010
	hrr 4,6
	jumpe 7,%L74
	hllz 3,4
%L73:
	ibp 3
	sojn 2,%L73	; decrement_and_branch_until_zero
	add 4,3
	hll 4,3
%L74:
	ldb 2,4
	move 1,012
	pushj 17,u_putc
	movei 4,1
	jumpn 1,%L59
	addi 011,1
%L61:
	move 1,011
	andi 1,3
	move 7,1
	move 6,011
	ash 6,-2	; ashrsi3_pointer
	move 4,010
	add 4,6
	move 2,010
	hrr 2,4
	jumpe 1,%L67
	hllz 3,2
%L66:
	ibp 3
	sojn 1,%L66	; decrement_and_branch_until_zero
	move 4,2
	add 4,3
	hll 4,3
	move 2,4
%L67:
	ldb 2,2
	jumpn 2,%L75
	movei 4,0
%L59:
	move 1,4
	pop 017,012
	pop 017,011
	pop 017,010
	popj 17,

	.globl	u_crlf
u_crlf:
	push 017,010
	push 017,011
	move 010,1
	movei 011,0
	movei 2,015
	pushj 17,u_putc
	jumpn 1,%L79
	move 1,010
	movei 2,012
	pushj 17,u_putc
	jumpe 1,%L78
%L79:
	movei 011,1
%L78:
	move 1,011
	pop 017,011
	pop 017,010
	popj 17,

	.globl	u_put_uint
u_put_uint:
	add 017,[011,,011]
	movei 0,0777770(017)
	hrli 0,010
	blt 0,0777774(017)
	setzb 010,011
	move 014,1
	movei 012,0
	jumpn 2,%L89
	movei 2,060
	pushj 17,u_putc
	move 4,1
	jrst %L80
%L89:
	movei 013,0777775(017)
	tlo 013,0331100
	move 7,012
	andi 7,3
	move 4,012
	ash 4,-2	; ashrsi3_pointer
	add 4,013
	move 6,013
	hrr 6,4
	jumpe 7,%L88
	hllz 1,6
%L87:
	ibp 1
	sojn 7,%L87	; decrement_and_branch_until_zero
	move 4,6
	add 4,1
	hll 4,1
	move 6,4
%L88:
	move 011,2
	move 010,2
	lsh 010,-43
	tlz 011,0400000
	divi 010,012
	move 4,011
	addi 4,060
	dpb 4,6
	addi 012,1
	skipn 2,010
	jrst %L83
	cail 012,0
	cail 012,020
	trna
	jrst %L89
%L83:
	jumpe 012,%L103
%L100:
	sos 1,012
	andi 1,3
	move 4,012
	ash 4,-2	; ashrsi3_pointer
	add 4,013
	move 2,013
	hrr 2,4
	jumpe 1,%L99
	hllz 3,2
%L98:
	ibp 3
	sojn 1,%L98	; decrement_and_branch_until_zero
	move 4,2
	add 4,3
	hll 4,3
	move 2,4
%L99:
	ldb 2,2
	move 1,014
	pushj 17,u_putc
	movei 4,1
	jumpn 1,%L80
	jumpn 012,%L100
%L103:
	movei 4,0
%L80:
	move 1,4
	movei 0,010
	hrli 0,0777770(017)
	blt 0,014
	sub 017,[011,,011]
	popj 17,

	.globl	u_put_octal
u_put_octal:
	add 017,[4,,4]
	movei 0,0777775(017)
	hrli 0,010
	blt 0,(017)
	move 013,1
	move 012,2
	move 011,3
	movei 1,1
	cail 3,1
	cail 3,015
	jrst %L105
	jrst %L106
%L114:
	movei 1,1
	jrst %L105
%L106:
	jumpe 3,%L113
	move 010,3
	lsh 010,1
	add 010,3
	subi 010,3
%L111:
	movn 4,010
	move 2,012
	lsh 2,0(4)
	andi 2,7
	addi 2,060
	move 1,013
	pushj 17,u_putc
	jumpn 1,%L114
	subi 010,3
	sojn 011,%L111	; decrement_and_branch_until_zero
%L113:
	movei 1,0
%L105:
	movei 0,010
	hrli 0,0777775(017)
	blt 0,013
	sub 017,[4,,4]
	popj 17,


	.bss
u_text_sink_chars:
	.space	4
u_text_sink_record:
	.space	176
