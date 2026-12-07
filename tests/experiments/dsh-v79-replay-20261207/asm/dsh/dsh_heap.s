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
	move 012,1
	addi 012,2
%L3:
	movei 6,dsh_heap_free_list
	skipn 1,dsh_heap_free_list
	jrst %L26
%L16:
	move 2,(1)
	move 3,2
	tlc 3,0400000
	move 4,012
	tlc 4,0400000
	camge 3,4
	jrst %L8
	move 3,2
	sub 3,012
	cail 3,0
	cail 3,3
	trna
	jrst %L9
	move 4,1
	add 4,012
	movem 3,(4)
	move 7,1(1)
	movem 7,1(4)
	movem 4,(6)
	movem 012,(1)
	jrst %L27
%L9:
	move 7,1(1)
	movem 7,(6)
	jrst %L27
%L8:
	move 6,1
	addi 6,1
	skipe 1,1(1)
	jrst %L16
%L26:
	movei 1,0
	pushj 17,dsys_brk
	move 011,1
	camn 1,[-1]
	jrst %L18
	movei 4,0777777
	sub 4,1
	move 3,012
	tlc 3,0400000
	tlc 4,0400000
	camg 3,4
	jrst %L17
%L18:
	movei 4,0
	jrst %L1
%L17:
	movn 4,1
	andi 4,01777
	tlc 4,0400000
	camg 3,4
	jrst %L19
	movei 4,0
	cain 010,1
	jrst %L1
	jumpn 010,%L19
	pushj 17,dsh_history_discard
	movei 010,2
	jrst %L3
%L19:
	move 010,011
	add 010,012
	move 1,010
	pushj 17,dsys_brk
	movei 4,0
	came 1,010
	jrst %L1
	move 1,011
	movem 012,(011)
	setzm 1(011)
%L27:
	move 4,1
	addi 4,2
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
	add 017,[7,,7]
	movem 016,0777772(017)
	movei 0,0777773(017)
	hrli 0,010
	blt 0,(017)
	movei 016,0
	jumpe 1,%L52
	jumpe 2,%L52
	cail 2,0
	cail 2,0777776
	jrst %L52
	move 013,1
	subi 013,2
	move 012,2
	addi 012,2
	move 015,012
	tlc 015,0400000
	move 4,0777776(1)
	tlc 4,0400000
	movei 3,1
	camg 015,4
	jrst %L30
%L35:
	movei 014,dsh_heap_free_list
	move 4,013
	add 4,(013)
	move 2,4
	skipn 011,dsh_heap_free_list
	jrst %L41
	move 4,011
	tlc 4,0400000
	move 3,2
	tlc 3,0400000
	caml 4,3
	jrst %L41
%L46:
	move 014,011
	addi 014,1
	skipn 011,1(011)
	jrst %L41
	move 4,011
	tlc 4,0400000
	camge 4,3
	jrst %L46
%L41:
	move 010,(013)
	jumpe 011,%L47
	move 4,011
	came 4,2
	jrst %L47
	add 010,(011)
	jrst %L49
%L47:
	movei 011,0
%L49:
	move 4,010
	tlc 4,0400000
	caml 4,015
	jrst %L50
	movei 1,0
	pushj 17,dsys_brk
	move 2,012
	sub 2,010
	add 010,013
	move 4,010
	came 1,4
	jrst %L52
	movei 4,0777777
	sub 4,1
	move 3,2
	tlc 3,0400000
	tlc 4,0400000
	camg 3,4
	jrst %L51
%L52:
	movei 3,0
	jrst %L30
%L51:
	jumpn 016,%L56
	movn 4,1
	andi 4,01777
	tlc 4,0400000
	camg 3,4
	jrst %L56
	movei 016,1
	pushj 17,dsh_history_discard
	jrst %L35
%L56:
	move 010,1
	add 010,2
	move 1,010
	pushj 17,dsys_brk
	movei 3,0
	came 1,010
	jrst %L30
	move 010,012
%L50:
	move 3,010
	sub 3,012
	jumpe 011,%L58
	cail 3,0
	cail 3,3
	trna
	jrst %L59
	move 4,013
	add 4,012
	move 011,1(011)
	movem 011,1(4)
	movem 3,(4)
	movem 4,(014)
	move 010,012
	jrst %L58
%L59:
	move 011,1(011)
	movem 011,(014)
%L58:
	movem 010,(013)
	movei 3,1
%L30:
	move 1,3
	move 016,0777772(017)
	movei 0,010
	hrli 0,0777773(017)
	blt 0,015
	sub 017,[7,,7]
	popj 17,

	.globl	dsh_heap_trim
dsh_heap_trim:
	move 7,1
	jumpe 1,%L65
	jumpe 2,%L65
	cail 2,0
	cail 2,0777776
	popj 17,
	subi 1,2
	addi 2,2
	move 3,2
	tlc 3,0400000
	move 6,0777776(7)
	move 4,6
	tlc 4,0400000
	caml 3,4
	popj 17,
	move 4,6
	sub 4,2
	cail 4,0
	cail 4,3
	trna
	popj 17,
	add 1,2
	movem 4,(1)
	movem 2,0777776(7)
	addi 1,2
	jrst dsh_heap_free
%L65:
	popj 17,

	.globl	dsh_heap_free
dsh_heap_free:
	push 017,010
	push 017,011
	push 017,012
	jumpe 1,%L76
	move 011,1
	subi 011,2
	movei 2,0
	movei 012,dsh_heap_free_list
	move 1,012
	skipn 3,dsh_heap_free_list
	jrst %L81
	caml 3,011
	jrst %L81
%L85:
	move 2,3
	move 1,012
	move 012,3
	addi 012,1
	skipn 3,1(3)
	jrst %L81
	camge 3,011
	jrst %L85
%L81:
	movem 3,1(011)
	jumpe 3,%L86
	move 4,011
	add 4,(011)
	came 4,3
	jrst %L86
	move 6,(3)
	addm 6,(011)
	move 3,1(3)
	movem 3,1(011)
%L86:
	jumpe 2,%L90
	move 4,2
	add 4,(2)
	came 4,011
	jrst %L90
	move 6,(011)
	addm 6,(2)
	move 011,1(011)
	movem 011,1(2)
	move 011,2
	move 012,1
	jrst %L94
%L90:
	movem 011,(012)
%L94:
	skipe 1(011)
	jrst %L76
	move 010,011
	add 010,(011)
	movei 1,0
	pushj 17,dsys_brk
	came 010,1
	jrst %L76
	move 010,011
	move 1,010
	pushj 17,dsys_brk
	camn 1,010
	setzm (012)
%L76:
	pop 017,012
	pop 017,011
	pop 017,010
	popj 17,

	.bss
dsh_heap_free_list:
	.space	4
