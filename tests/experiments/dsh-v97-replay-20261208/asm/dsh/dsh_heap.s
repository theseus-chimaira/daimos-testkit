	.abi native71
	.text
dsh_heap_get:
	push 017,010
	push 017,011
	push 017,012
	move 010,2
	movei 4,0
	cail 1,1
	cail 1,0777776
	jrst %L1
	move 011,1
	addi 011,1
%L3:
	movei 2,dsh_heap_free_list
	skipn 1,dsh_heap_free_list
	jrst %L26
%L16:
	move 4,(1)
	camge 4,011
	jrst %L8
	move 3,4
	sub 3,011
	cail 3,0
	cail 3,2
	trna
	jrst %L9
	move 4,1
	add 4,011
	movem 3,(4)
	move 6,1(1)
	movem 6,1(4)
	movem 4,(2)
	jrst %L28
%L9:
	move 6,1(1)
	movem 6,(2)
	jrst %L27
%L8:
	move 2,1
	addi 2,1
	skipe 1,1(1)
	jrst %L16
%L26:
	movei 1,0
	pushj 17,dsys_brk
	move 012,1
	camn 1,[-1]
	jrst %L18
	movei 4,0777777
	sub 4,1
	camg 011,4
	jrst %L17
%L18:
	movei 4,0
	jrst %L1
%L17:
	movn 4,1
	andi 4,01777
	camg 011,4
	jrst %L19
	movei 4,0
	cain 010,1
	jrst %L1
	jumpn 010,%L19
	pushj 17,dsh_history_discard
	movei 010,2
	jrst %L3
%L19:
	move 010,012
	add 010,011
	move 1,010
	pushj 17,dsys_brk
	movei 4,0
	came 1,010
	jrst %L1
	move 1,012
%L28:
	movem 011,(1)
%L27:
	move 4,1
	addi 4,1
%L1:
	move 1,4
	pop 017,012
	pop 017,011
	pop 017,010
	popj 17,

	.globl	dsh_heap_alloc
dsh_heap_alloc:
	movei 2,0
	jrst dsh_heap_get


	.globl	dsh_heap_grow
dsh_heap_grow:
	add 017,[6,,6]
	movei 0,0777773(017)
	hrli 0,010
	blt 0,(017)
	movei 015,0
	jumpe 1,%L53
	jumpe 2,%L53
	cail 2,0
	cail 2,0777776
	jrst %L53
	move 013,1
	subi 013,1
	move 012,2
	addi 012,1
	movei 4,1
	camg 012,0777777(1)
	jrst %L31
%L36:
	movei 014,dsh_heap_free_list
	move 4,013
	add 4,(013)
	move 3,4
	skipn 011,dsh_heap_free_list
	jrst %L42
	move 4,011
	caml 4,3
	jrst %L42
%L47:
	move 014,011
	addi 014,1
	skipn 011,1(011)
	jrst %L42
	move 4,011
	camge 4,3
	jrst %L47
%L42:
	move 010,(013)
	jumpe 011,%L48
	move 4,011
	came 4,3
	jrst %L48
	add 010,(011)
	jrst %L50
%L48:
	movei 011,0
%L50:
	caml 010,012
	jrst %L51
	movei 1,0
	pushj 17,dsys_brk
	move 3,012
	sub 3,010
	add 010,013
	move 4,010
	came 1,4
	jrst %L53
	movei 4,0777777
	sub 4,1
	camg 3,4
	jrst %L52
%L53:
	movei 4,0
	jrst %L31
%L52:
	jumpn 015,%L57
	movn 4,1
	andi 4,01777
	camg 3,4
	jrst %L57
	movei 015,1
	pushj 17,dsh_history_discard
	jrst %L36
%L57:
	move 010,1
	add 010,3
	move 1,010
	pushj 17,dsys_brk
	movei 4,0
	came 1,010
	jrst %L31
	move 010,012
%L51:
	move 3,010
	sub 3,012
	jumpe 011,%L59
	cail 3,0
	cail 3,2
	trna
	jrst %L60
	move 4,013
	add 4,012
	move 011,1(011)
	movem 011,1(4)
	movem 3,(4)
	movem 4,(014)
	move 010,012
	jrst %L59
%L60:
	move 011,1(011)
	movem 011,(014)
%L59:
	movem 010,(013)
	movei 4,1
%L31:
	move 1,4
	movei 0,010
	hrli 0,0777773(017)
	blt 0,015
	sub 017,[6,,6]
	popj 17,

	.globl	dsh_heap_trim
dsh_heap_trim:
	move 3,1
	jumpe 1,%L66
	jumpe 2,%L66
	cail 2,0
	cail 2,0777776
	popj 17,
	subi 1,1
	addi 2,1
	caml 2,0777777(3)
	popj 17,
	move 4,0777777(3)
	sub 4,2
	cail 4,0
	cail 4,2
	trna
	popj 17,
	add 1,2
	movem 4,(1)
	movem 2,0777777(3)
	addi 1,1
	jrst dsh_heap_free
%L66:
	popj 17,

	.globl	dsh_heap_free
dsh_heap_free:
	push 017,010
	push 017,011
	push 017,012
	jumpe 1,%L77
	move 011,1
	subi 011,1
	movei 2,0
	movei 012,dsh_heap_free_list
	move 6,012
	skipn 3,dsh_heap_free_list
	jrst %L82
	move 4,3
	move 1,011
	caml 4,1
	jrst %L82
%L88:
	move 2,3
	move 6,012
	move 012,3
	addi 012,1
	skipn 3,1(3)
	jrst %L82
	move 4,3
	camge 4,1
	jrst %L88
%L82:
	movem 3,1(011)
	jumpe 3,%L89
	move 4,011
	add 4,(011)
	came 4,3
	jrst %L89
	move 7,(3)
	addm 7,(011)
	move 3,1(3)
	movem 3,1(011)
%L89:
	jumpe 2,%L93
	move 4,2
	add 4,(2)
	came 4,011
	jrst %L93
	move 7,(011)
	addm 7,(2)
	move 011,1(011)
	movem 011,1(2)
	move 011,2
	move 012,6
	jrst %L97
%L93:
	movem 011,(012)
%L97:
	skipe 1(011)
	jrst %L77
	move 010,011
	add 010,(011)
	movei 1,0
	pushj 17,dsys_brk
	came 010,1
	jrst %L77
	move 010,011
	move 1,010
	pushj 17,dsys_brk
	camn 1,010
	setzm (012)
%L77:
	pop 017,012
	pop 017,011
	pop 017,010
	popj 17,

	.bss
dsh_heap_free_list:
	.space	4
