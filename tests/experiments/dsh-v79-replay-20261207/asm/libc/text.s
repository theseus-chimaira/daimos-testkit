	.abi native71
	.text
	.globl	u_text_open_fd
u_text_open_fd:
	jumpe 1,%L3
	jumpge 2,%L2
%L3:
	seto 1,
	jrst %L1
%L2:
	movem 2,(1)
	setzm 1(1)
	setzb 1,2(1)
%L1:
	popj 17,

u_text_next_word:
	push 017,010
	push 017,011
	move 010,1
	move 011,2
	move 6,1(1)
	came 6,2(1)
	jrst %L5
	move 2,1
	addi 2,3
	move 1,(1)
	movei 3,020
	pushj 17,dsys_read_words
	move 4,1
	jumple 1,%L4
	setzm 1(010)
	movem 1,2(010)
%L5:
	move 4,1(010)
	add 4,010
	move 4,3(4)
	movem 4,(011)
	aos 1(010)
	movei 4,1
%L4:
	move 1,4
	pop 017,011
	pop 017,010
	popj 17,

	.globl	u_text_getpacked
u_text_getpacked:
	add 017,[011,,011]
	movem 016,0777770(017)
	movei 0,0777771(017)
	hrli 0,010
	blt 0,0777776(017)
	setzb 010,011
	move 015,1
	move 016,2
	move 014,3
	jumpe 1,%L48
	skipge (1)
	jrst %L48
	jumpe 2,%L48
	jumpe 3,%L48
	movei 2,0777777(017)
	pushj 17,u_text_next_word
	seto 4,
	jumpe 1,%L11
	caie 1,1
	jrst %L48
	movei 3,0777777(017)
	move 4,(3)
	lsh 4,-036
	caie 4,1
	jrst %L48
	move 013,(3)
	tlz 013,0777700
	addi 013,5
	move 011,013
	move 010,013
	lsh 010,-43
	tlz 011,0400000
	divi 010,6
	subi 013,5
	move 012,010
	tlc 012,0400000
	tlc 014,0400000
	camg 012,014
	jrst %L19
	subi 010,1
	camn 010,[-1]
	jrst %L48
%L26:
	move 1,015
	movei 2,(017)
	pushj 17,u_text_next_word
	hrroi 4,0777776
	caie 1,1
	jrst %L11
	subi 010,1
	came 010,[-1]
	jrst %L26
%L48:
	hrroi 4,0777776
	jrst %L11
%L19:
	movei 011,0
	camge 012,[-0377777777777]
	jrst %L44
	move 010,016
%L34:
	move 1,015
	move 2,010
	pushj 17,u_text_next_word
	caie 1,1
	jrst %L48
	addi 010,1
	aos 4,011
	tlc 4,0400000
	camge 4,012
	jrst %L34
%L44:
	move 4,011
	tlc 4,0400000
	caml 4,014
	jrst %L46
	move 2,011
	add 2,016
%L40:
	setzm (2)
	addi 2,1
	aos 4,011
	tlc 4,0400000
	camge 4,014
	jrst %L40
%L46:
	move 4,013
%L11:
	move 1,4
	move 016,0777770(017)
	movei 0,010
	hrli 0,0777771(017)
	blt 0,015
	sub 017,[011,,011]
	popj 17,

	.globl	u_text_gets6
u_text_gets6:
	push 017,010
	move 010,2
	jumpe 2,%L51
	cail 3,0
	cail 3,2
	jrst %L50
%L51:
	hrroi 1,0777776
	jrst %L49
%L50:
	addi 2,1
	subi 3,1
	pushj 17,u_text_getpacked
	jumpl 1,%L49
	movem 1,(010)
%L49:
	pop 017,010
	popj 17,

	.globl	u_text_close
u_text_close:
	push 017,010
	move 010,1
	jumpe 1,%L53
	skipge 1,(1)
	jrst %L53
	pushj 17,dsys_close
	setom (010)
	setzm 1(010)
	setzm 2(010)
%L53:
	pop 017,010
	popj 17,

