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

u_text_packed:
	add 017,[012,,012]
	movem 016,0777767(017)
	movei 0,0777770(017)
	hrli 0,010
	blt 0,0777775(017)
	setzb 010,011
	move 014,1
	move 015,2
	move 016,3
	move 013,4
	jumpl 2,%L41
	jumpe 3,%L41
	jumpe 4,%L41
	jumpe 1,%L14
	movei 2,0777776(017)
	pushj 17,u_text_next_word
	jrst %L15
%L14:
	move 1,2
	movei 2,0777776(017)
	movei 3,1
	pushj 17,dsys_read_words
%L15:
	seto 4,
	jumpe 1,%L11
	caie 1,1
	jrst %L41
	movei 3,0777776(017)
	move 4,(3)
	lsh 4,-036
	caie 4,1
	jrst %L41
	move 3,(3)
	tlz 3,0777700
	movem 3,(017)
	move 010,3
	addi 010,5
	move 6,010
	move 7,6
	ash 6,-43
	divi 6,6
	move 010,6
	move 011,7
	move 012,6
	move 4,6
	tlc 4,0400000
	tlc 013,0400000
	camg 4,013
	jrst %L23
	subi 012,1
	jumple 6,%L41
%L34:
	jumpe 014,%L27
	move 1,014
	movei 2,0777777(017)
	pushj 17,u_text_next_word
	jrst %L28
%L27:
	move 1,015
	movei 2,0777777(017)
	movei 3,1
	pushj 17,dsys_read_words
%L28:
	caie 1,1
	jrst %L41
	move 4,012
	subi 012,1
	jumpg 4,%L34
	jrst %L41
%L23:
	move 011,016
	jumple 010,%L51
%L43:
	jumpe 014,%L38
	move 1,014
	move 2,011
	pushj 17,u_text_next_word
	jrst %L39
%L38:
	move 1,015
	move 2,011
	move 3,012
	pushj 17,dsys_read_words
%L39:
	jumple 1,%L41
	camg 1,012
	jrst %L40
%L41:
	hrroi 4,0777776
	jrst %L11
%L40:
	add 011,1
	sub 012,1
	jumpg 012,%L43
%L51:
	move 4,010
	addi 010,1
	tlc 4,0400000
	caml 4,013
	jrst %L53
%L47:
	setzm (011)
	addi 011,1
	move 4,010
	addi 010,1
	tlc 4,0400000
	camge 4,013
	jrst %L47
%L53:
	move 4,(017)
%L11:
	move 1,4
	move 016,0777767(017)
	movei 0,010
	hrli 0,0777770(017)
	blt 0,015
	sub 017,[012,,012]
	popj 17,

	.globl	u_text_getpacked
u_text_getpacked:
	move 7,2
	move 4,3
	jumpe 1,%L56
	move 2,(1)
	move 3,7
	jrst u_text_packed
%L56:
	hrroi 1,0777776
	popj 17,

	.globl	u_text_getpacked_fd
u_text_getpacked_fd:
	move 6,1
	move 7,2
	move 4,3
	movei 1,0
	move 2,6
	move 3,7
	jrst u_text_packed

	.globl	u_text_gets6
u_text_gets6:
	push 017,010
	move 010,2
	jumpe 2,%L60
	cail 3,0
	cail 3,2
	jrst %L59
%L60:
	hrroi 1,0777776
	jrst %L58
%L59:
	addi 2,1
	subi 3,1
	pushj 17,u_text_getpacked
	jumpl 1,%L58
	movem 1,(010)
%L58:
	pop 017,010
	popj 17,

	.globl	u_text_close
u_text_close:
	push 017,010
	move 010,1
	jumpe 1,%L62
	skipge 1,(1)
	jrst %L62
	pushj 17,dsys_close
	setom (010)
	setzm 1(010)
	setzm 2(010)
%L62:
	pop 017,010
	popj 17,

