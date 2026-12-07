	.abi native71
	.text
dsh_split_env:
	add 017,[012,,012]
	movem 016,0777767(017)
	movei 0,0777770(017)
	hrli 0,010
	blt 0,0777775(017)
	setzb 012,013
	setzb 010,011
	movem 1,0777776(017)
	movem 2,0777777(017)
	movem 3,(017)
	hrrz 014,(1)
	tlc 014,0400000
	seto 1,
	camle 014,[-0377777777632]
	jrst %L1
	jrst %L2
%L20:
	seto 1,
	jrst %L1
%L2:
	move 1,0777777(017)
	pushj 17,dsh_s6_clear
	move 1,(017)
	pushj 17,dsh_s6_clear
	setzb 016,015
	camge 014,[-0377777777777]
	jrst %L19
%L14:
	move 013,015
	move 012,015
	lsh 012,-43
	tlz 013,0400000
	divi 012,6
	move 4,0777776(017)
	add 4,012
	move 010,013
	muli 010,6
	trne 010,1
	tloa 011,0400000
	tlz 011,0400000
	move 2,1(4)
	move 4,011
	subi 4,036
	lsh 2,0(4)
	andi 2,077
	addi 2,040
	move 1,(017)
	jumpn 016,%L13
	move 1,0777777(017)
	caie 2,075
	jrst %L13
	movei 016,1
	jrst %L5
%L13:
	pushj 17,dsh_s6_append
	jumpn 1,%L20
%L5:
	aos 4,015
	tlc 4,0400000
	camge 4,014
	jrst %L14
%L19:
	skipe 1,016
	movei 1,1
	subi 1,1
%L1:
	move 016,0777767(017)
	movei 0,010
	hrli 0,0777770(017)
	blt 0,015
	sub 017,[012,,012]
	popj 17,

	.globl	dsh_state_init
dsh_state_init:
	add 017,[035,,035]
	movei 0,0777744(017)
	hrli 0,010
	blt 0,0777750(017)
	move 010,1
	move 014,2
	move 013,3
	move 012,4
	movei 011,0
	move 4,1
%L26:
	setzm (4)
	addi 4,1
	addi 011,1
	cail 011,0
	cail 011,0100
	trna
	jrst %L26
	movei 011,0
	move 4,010
	addi 4,0100
%L31:
	setzm (4)
	addi 4,1
	addi 011,1
	cail 011,0
	cail 011,010
	trna
	jrst %L31
	movei 011,0
	move 4,010
	addi 4,0110
%L36:
	setzm (4)
	addi 4,1
	addi 011,1
	cail 011,0
	cail 011,4
	trna
	jrst %L36
	move 011,010
	addi 011,0114
	move 1,011
	pushj 17,dsh_s6_clear
	movem 011,0130(010)
	setzm 0131(010)
	setzm 0132(010)
	setzm 0133(010)
	setzm 0134(010)
	setzm 0135(010)
	setzm 0136(010)
	setzm 0137(010)
	setzm 0140(010)
	setzm 0141(010)
	setzm 0142(010)
	setzm 0143(010)
	setzm 0144(010)
	setzm 0145(010)
	jumple 014,%L41
	jumpe 013,%L41
	move 1,011
	move 2,(013)
	pushj 17,dsh_s6_from_counted
%L41:
	setzb 1,2
	pushj 17,dsys_procctl
	jumple 1,%L46
	movem 1,0135(010)
%L46:
	movei 1,010
	movei 2,0
	pushj 17,dsys_procctl
	cail 1,2
	cail 1,027
	jrst %L47
	movei 6,1
	movem 6,0136(010)
%L47:
	jumpe 012,%L21
	movei 011,0
	skipn (012)
	jrst %L21
%L72:
	movei 013,0777751(017)
	movei 014,0777765(017)
	move 1,(012)
	move 2,013
	move 3,014
	pushj 17,dsh_split_env
	jumpn 1,%L51
	move 1,010
	move 2,013
	move 3,014
	movei 4,1
	pushj 17,dsh_var_set
%L51:
	addi 012,1
	addi 011,1
	skipn (012)
	jrst %L21
	cail 011,0
	cail 011,0100
	trna
	jrst %L72
%L21:
	movei 0,010
	hrli 0,0777744(017)
	blt 0,014
	sub 017,[035,,035]
	popj 17,

dsh_line_from_counted:
	add 017,[5,,5]
	movei 0,0777774(017)
	hrli 0,010
	blt 0,(017)
	setzb 011,012
	move 013,1
	move 014,2
	jumpe 1,%L82
	jumpn 2,%L81
%L82:
	seto 4,
	jrst %L80
%L81:
	hrrz 010,(2)
	seto 4,
	cail 010,0
	cail 010,0265
	jrst %L80
	pushj 17,dsh_line_clear
	movem 010,(013)
	addi 010,5
	move 012,010
	move 011,010
	lsh 011,-43
	tlz 012,0400000
	divi 011,6
	movei 3,0
	move 6,011
	tlc 6,0400000
	camge 6,[-0377777777777]
	jrst %L91
	move 1,013
	addi 1,1
	move 2,014
	addi 2,1
%L89:
	move 7,(2)
	movem 7,(1)
	addi 2,1
	addi 1,1
	aos 4,3
	tlc 4,0400000
	camge 4,6
	jrst %L89
%L91:
	movei 4,0
%L80:
	move 1,4
	movei 0,010
	hrli 0,0777774(017)
	blt 0,014
	sub 017,[5,,5]
	popj 17,

dsh_validate_counted_args:
	move 4,1
	tlc 3,0400000
	seto 1,
	camle 3,[-0377777777750]
	jrst %L92
	movei 6,0
	camge 3,[-0377777777777]
	jrst %L104
	move 1,2
	add 1,4
%L102:
	move 4,(1)
	addi 1,1
	jumpe 4,%L99
	hrrz 4,(4)
	cail 4,0
	cail 4,0101
	trna
	jrst %L96
%L99:
	seto 1,
	jrst %L92
%L96:
	aos 4,6
	tlc 4,0400000
	camge 4,3
	jrst %L102
%L104:
	movei 1,0
%L92:
	popj 17,

%LLC0:
	.word	055111122055
	.word	0126066062000
%LLC1:
	.word	055114000000
%LLC2:
	.word	055103000000
%LLC3:
	.word	055123000000
	.globl	dsh_start_classify
dsh_start_classify:
	add 017,[5,,5]
	movei 0,0777774(017)
	hrli 0,010
	blt 0,(017)
	move 014,1
	move 010,2
	move 012,3
	move 013,4
	setzm (2)
	setzm 1(2)
	setzm 2(2)
	caig 3,1
	jrst %L106
	jumpe 4,%L174
	move 011,2
	addi 011,3
	move 1,011
	move 2,1(4)
	pushj 17,dsh_s6_from_counted
	jumpn 1,%L174
	move 1,011
	move 2,[POINT 9,%LLC0,8]
	pushj 17,dsh_s6_eq_text
	jumpe 1,%L113
	movei 4,2
	caie 012,2
	jrst %L105
	movei 6,4
	movem 6,(010)
	jrst %L180
%L113:
	move 1,011
	move 2,[POINT 9,%LLC1,8]
	pushj 17,dsh_s6_eq_text
	jumpe 1,%L126
	movei 4,2
	caie 012,2
	jrst %L105
	movei 6,1
	movem 6,2(010)
	jrst %L106
%L126:
	move 1,011
	move 2,[POINT 9,%LLC2,8]
	pushj 17,dsh_s6_eq_text
	jumpn 1,%L140
	move 1,011
	move 2,[POINT 9,%LLC3,8]
	pushj 17,dsh_s6_eq_text
	jumpe 1,%L139
%L140:
	move 1,011
	move 2,[POINT 9,%LLC3,8]
	pushj 17,dsh_s6_eq_text
	skipe 1
	tdza 1,1
	movei 1,1
	movei 4,2
	sub 4,1
	movem 4,(010)
	caig 012,2
	jrst %L174
	move 1,014
	move 2,2(013)
	pushj 17,dsh_line_from_counted
	jumpn 1,%L174
	subi 012,3
	move 1,013
	movei 2,3
	move 3,012
	pushj 17,dsh_validate_counted_args
	movei 4,0
	jumpe 1,%L105
%L174:
	movei 4,2
	jrst %L105
%L139:
	movei 6,3
	movem 6,(010)
	subi 012,2
	move 1,013
	movei 2,2
	move 3,012
	pushj 17,dsh_validate_counted_args
	skipe 4,1
	movei 4,1
	lsh 4,1
	jrst %L105
%L106:
	movei 1,030
	movei 2,0
	pushj 17,dsys_procctl
	skipge 1
	tdza 1,1
	movei 1,1
	movem 1,1(010)
%L180:
	movei 4,0
%L105:
	move 1,4
	movei 0,010
	hrli 0,0777774(017)
	blt 0,014
	sub 017,[5,,5]
	popj 17,

	.globl	dsh_start_apply
dsh_start_apply:
	add 017,[4,,4]
	movei 0,0777775(017)
	hrli 0,010
	blt 0,(017)
	move 011,1
	move 010,2
	move 012,3
	move 013,4
	move 2,3
	move 3,4
	move 4,0777773(017)
	pushj 17,dsh_state_init
	skipe 4,(010)
	jrst %L182
	skipe 4,1(010)
	movei 4,1
	movem 4,0137(011)
	jrst %L181
%L182:
	movei 6,4
	camn 4,6
	tdza 3,3
	movei 3,1
	addi 3,2
	caie 4,3
	jrst %L185
	move 1,011
	addi 1,0114
	move 2,010
	addi 2,3
	pushj 17,dsh_s6_copy
	movei 3,2
%L185:
	move 4,012
	sub 4,3
	movem 4,0133(011)
	add 3,013
	jumpn 4,%L189
	movei 3,0
%L189:
	movem 3,0132(011)
%L181:
	movei 0,010
	hrli 0,0777775(017)
	blt 0,013
	sub 017,[4,,4]
	popj 17,

	.globl	dsh_init_entry_v8
dsh_init_entry_v8:
	add 017,[1,,1]
	hrrz 4,1
	move 3,(4)
	caie 3,1
	jrst %L193
	move 1,2(4)
	move 2,3(4)
	move 3,4(4)
	move 4,5(4)
	sub 017,[1,,1]
	jrst dsh_start_classify
%L193:
	caie 3,2
	jrst %L194
	move 6,6(4)
	movem 6,(017)
	move 1,1(4)
	move 2,3(4)
	move 3,4(4)
	move 4,5(4)
	pushj 17,dsh_start_apply
	movei 1,0
	jrst %L191
%L194:
	seto 1,
%L191:
	sub 017,[1,,1]
	popj 17,


	.entry dsh_init_entry_v8
