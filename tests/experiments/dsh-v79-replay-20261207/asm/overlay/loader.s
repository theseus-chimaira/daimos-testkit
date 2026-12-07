	.abi native71
	.text
overlay_read_v1:
	add 017,[4,,4]
	movei 0,0777775(017)
	hrli 0,010
	blt 0,(017)
	move 013,1
	move 011,2
	move 010,3
	jumpe 3,%L10
%L8:
	move 2,010
	tlc 2,0400000
	move 3,[-0377777777600]
	movei 4,0200
	camg 2,3
	skipa 012,010
	move 012,4
	move 1,013
	move 2,011
	move 3,012
	pushj 17,dsys_read_words
	jumple 1,%L6
	move 3,1
	tlc 3,0400000
	move 4,012
	tlc 4,0400000
	camg 3,4
	jrst %L5
%L6:
	seto 1,
	jrst %L1
%L5:
	add 011,1
	sub 010,1
	jumpn 010,%L8
%L10:
	movei 1,0
%L1:
	movei 0,010
	hrli 0,0777775(017)
	blt 0,013
	sub 017,[4,,4]
	popj 17,

overlay_checksum_v1:
	move 4,1
	movei 1,1
	subi 2,1
	camn 2,[-1]
	jrst %L17
%L15:
	rot 1,5
	xor 1,(4)
	addi 1,010001
	addi 4,1
	subi 2,1
	came 2,[-1]
	jrst %L15
%L17:
	popj 17,

overlay_layout_v1:
	jumpe 1,%L22
	jumpe 2,%L22
	move 6,(1)
	came 6,[-0332011235756]
	jrst %L22
	hlrz 6,2(1)
	hlrz 7,3(1)
	cail 7,1
	cail 7,021
	jrst %L22
	jumpe 3,%L22
	hrrz 4,2(1)
	came 3,4
	jrst %L22
	move 4,6
	tlc 4,0400000
	camg 4,[-0377777777761]
	jrst %L22
	camle 4,[-0377777740001]
	jrst %L22
	movei 4,040000
	sub 4,6
	tlc 3,0400000
	tlc 4,0400000
	camle 3,4
	jrst %L22
	move 4,2
	caie 6,(4)
	jrst %L22
	hrrz 3,3(1)
	move 4,7
	lsh 4,2
	addi 4,4
	tlc 3,0400000
	tlc 4,0400000
	movei 1,0
	camg 3,4
%L22:
	seto 1,
	popj 17,

overlay_header_v1:
	add 017,[5,,5]
	movem 010,0777774(017)
	move 010,2
	movei 2,0777775(017)
	movei 3,4
	pushj 17,overlay_read_v1
	seto 4,
	jumpn 1,%L24
	jrst %L25
%L37:
	seto 4,
	jrst %L24
%L25:
	movei 1,0
	movei 3,0777775(017)
	move 2,010
%L34:
	move 4,(3)
	addi 3,1
	came 4,(2)
	jrst %L37
	addi 2,1
	addi 1,1
	cail 1,0
	cail 1,4
	trna
	jrst %L34
	movei 4,0
%L24:
	move 1,4
	move 010,0777774(017)
	sub 017,[5,,5]
	popj 17,

	.globl	das_overlay_open_chain_v32
das_overlay_open_chain_v32:
	add 017,[5,,5]
	movei 0,0777774(017)
	hrli 0,010
	blt 0,(017)
	move 010,1
	move 014,2
	move 013,3
	move 2,4
	move 011,0777771(017)
	skipe 4(1)
	jrst %L47
	skipl 2(1)
	jrst %L47
	setzm 3(1)
	movem 3,(010)
	movem 4,1(010)
	move 1,3
	move 3,0777772(017)
	pushj 17,overlay_layout_v1
	seto 2,
	jumpn 1,%L38
	hrrz 012,3(013)
	movei 4,0777777
	andcm 4,3(013)
	move 3,011
	tlc 3,0400000
	tlc 4,0400000
	camle 3,4
	jrst %L38
	add 012,011
	movem 012,7(010)
	setzm 6(010)
	move 1,014
	movei 2,0
	pushj 17,dsys_open
	move 011,1
	seto 2,
	jumpl 1,%L38
	move 2,013
	pushj 17,overlay_header_v1
	jumpn 1,%L46
	move 1,011
	movei 2,0
	movei 3,2
	pushj 17,dsys_seek
	came 1,012
	jrst %L46
	movem 011,2(010)
	movem 012,5(010)
	movei 2,0
	jrst %L38
%L46:
	move 1,011
	pushj 17,dsys_close
%L47:
	seto 2,
%L38:
	move 1,2
	movei 0,010
	hrli 0,0777774(017)
	blt 0,014
	sub 017,[5,,5]
	popj 17,

	.globl	das_overlay_next_v32
das_overlay_next_v32:
	add 017,[5,,5]
	movei 0,0777774(017)
	hrli 0,010
	blt 0,(017)
	move 010,1
	move 012,2
	move 014,3
	move 3,4
	skipe 4(1)
	jrst %L52
	skipge 013,2(1)
	jrst %L52
	skipe 6(1)
	jrst %L52
	skipn 3(1)
	jrst %L52
	move 1,2
	move 2,014
	pushj 17,overlay_layout_v1
	jumpn 1,%L52
	move 4,(010)
	hrrz 4,3(4)
	move 011,5(010)
	came 011,4
	jrst %L52
	move 3,011
	tlc 3,0400000
	move 2,7(010)
	move 4,2
	tlc 4,0400000
	caml 3,4
	jrst %L52
	hrrz 3,3(012)
	move 4,2
	sub 4,011
	camn 3,4
	jrst %L51
%L52:
	seto 4,
	jrst %L48
%L51:
	movsi 6,1
	movem 6,5(010)
	move 1,013
	move 2,012
	pushj 17,overlay_header_v1
	seto 4,
	jumpn 1,%L48
	movem 012,(010)
	movem 014,1(010)
	movem 011,6(010)
	movei 6,4
	movem 6,5(010)
	setzb 4,3(010)
%L48:
	move 1,4
	movei 0,010
	hrli 0,0777774(017)
	blt 0,014
	sub 017,[5,,5]
	popj 17,

	.globl	das_overlay_close_v1
das_overlay_close_v1:
	skipe 4(1)
	jrst %L56
	skipge 4,2(1)
	jrst %L56
	setom 2(1)
	setzm 3(1)
	move 1,4
	jrst dsys_close
%L56:
	seto 1,
	popj 17,

overlay_replace_v1:
	add 017,[011,,011]
	movei 0,0777770(017)
	hrli 0,010
	blt 0,0777774(017)
	move 011,1
	move 6,(1)
	seto 7,
	skipge 1,2(1)
	jrst %L57
	hlrz 4,3(6)
	move 3,2
	tlc 3,0400000
	tlc 4,0400000
	caml 3,4
	jrst %L57
	move 014,2
	addi 014,1
	movei 7,0
	move 5,3(011)
	camn 5,014
	jrst %L57
	move 012,2
	lsh 012,2
	addi 012,4
	add 012,6
	hrrz 2,3(6)
	move 013,1(012)
	move 3,(012)
	tlc 3,0400000
	camg 3,[-0377777777771]
	jrst %L81
	move 4,2
	tlc 4,0400000
	caml 3,4
	jrst %L81
	jumpe 013,%L81
	hrrz 4,2(6)
	move 3,013
	tlc 3,0400000
	tlc 4,0400000
	camle 3,4
	jrst %L81
	move 4,2
	sub 4,(012)
	tlc 4,0400000
	camle 3,4
	jrst %L81
	move 4,2(012)
	tlc 4,0400000
	caml 4,3
	jrst %L81
	move 010,(012)
	subi 010,4
	move 2,5(011)
	movsi 6,1
	movem 6,5(011)
	camn 2,010
	jrst %L64
	move 2,010
	add 2,6(011)
	movei 3,0
	pushj 17,dsys_seek
	move 4,010
	add 4,6(011)
	seto 7,
	came 1,4
	jrst %L57
%L64:
	move 1,2(011)
	movei 2,0777775(017)
	movei 3,4
	pushj 17,overlay_read_v1
	seto 7,
	jumpn 1,%L57
	movei 2,0
	movei 1,0777775(017)
	move 3,012
%L74:
	move 4,(1)
	addi 1,1
	came 4,(3)
	jrst %L81
	addi 3,1
	addi 2,1
	cail 2,0
	cail 2,4
	trna
	jrst %L74
	setzm 3(011)
	move 1,2(011)
	move 2,1(011)
	move 3,013
	pushj 17,overlay_read_v1
	jumpn 1,%L81
	move 1,1(011)
	move 2,013
	pushj 17,overlay_checksum_v1
	camn 1,3(012)
	jrst %L75
%L81:
	seto 7,
	jrst %L57
%L75:
	add 013,(012)
	movem 013,5(011)
	movem 014,3(011)
	movei 7,0
%L57:
	move 1,7
	movei 0,010
	hrli 0,0777770(017)
	blt 0,014
	sub 017,[011,,011]
	popj 17,

overlay_load_v1:
	skipn 4(1)
	jrst overlay_replace_v1
	seto 1,
	popj 17,

overlay_invoke_v1:
	lsh 2,2
	add 2,(1)
	move 4,1(1)
	add 4,6(2)
	move 1,3
	pushj 17,(4)
	popj 17,

	.globl	das_overlay_call_v1
das_overlay_call_v1:
	add 017,[4,,4]
	movei 0,0777775(017)
	hrli 0,010
	blt 0,(017)
	move 010,1
	move 012,2
	move 013,3
	move 011,4
	jumpe 4,%L91
	pushj 17,overlay_load_v1
	jumpe 1,%L90
%L91:
	seto 1,
	jrst %L89
%L90:
	movei 6,1
	movem 6,4(010)
	move 1,010
	move 2,012
	move 3,013
	pushj 17,overlay_invoke_v1
	movem 1,(011)
	setzb 1,4(010)
%L89:
	movei 0,010
	hrli 0,0777775(017)
	blt 0,013
	sub 017,[4,,4]
	popj 17,

	.globl	das_overlay_child_v1
das_overlay_child_v1:
	add 017,[7,,7]
	movem 016,0777772(017)
	movei 0,0777773(017)
	hrli 0,010
	blt 0,(017)
	move 010,1
	move 013,2
	move 014,3
	move 015,4
	move 6,4(1)
	caie 6,1
	jrst %L94
	skipe 3(1)
	jumpn 4,%L93
%L94:
	seto 4,
	jrst %L92
%L93:
	move 012,3(1)
	subi 012,1
	seto 4,
	camn 2,012
	jrst %L92
	movei 6,2
	movem 6,4(1)
	movei 016,0
	pushj 17,overlay_replace_v1
	move 011,1
	jumpn 1,%L96
	move 1,010
	move 2,013
	move 3,014
	pushj 17,overlay_invoke_v1
	move 016,1
%L96:
	move 1,010
	move 2,012
	pushj 17,overlay_replace_v1
	jumpe 1,%L97
	movei 1,2
	movei 2,0117
	pushj 17,dsys_writechar
	movei 1,2
	movei 2,0126
	pushj 17,dsys_writechar
	movei 1,2
	movei 2,0114
	pushj 17,dsys_writechar
	movei 1,2
	movei 2,012
	pushj 17,dsys_writechar
%L98:
	movei 1,0176
	pushj 17,dsys_exit
	jrst %L98
%L97:
	movei 6,1
	movem 6,4(010)
	jumpn 011,%L101
	movem 016,(015)
%L101:
	move 4,011
%L92:
	move 1,4
	move 016,0777772(017)
	movei 0,010
	hrli 0,0777773(017)
	blt 0,015
	sub 017,[7,,7]
	popj 17,

