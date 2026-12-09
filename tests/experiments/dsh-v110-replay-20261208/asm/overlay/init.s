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
	setzm 0130(010)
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
	jumple 014,%L39
	jumpe 013,%L39
	move 1,011
	move 2,(013)
	pushj 17,dsh_s6_from_counted
%L39:
	setzb 1,2
	pushj 17,dsys_procctl
	jumple 1,%L44
	movem 1,0133(010)
%L44:
	movei 1,010
	movei 2,0
	pushj 17,dsys_procctl
	cail 1,2
	cail 1,027
	jrst %L45
	movei 6,1
	movem 6,0134(010)
%L45:
	jumpe 012,%L21
	movei 011,0
	skipn (012)
	jrst %L21
%L70:
	movei 013,0777751(017)
	movei 014,0777765(017)
	move 1,(012)
	move 2,013
	move 3,014
	pushj 17,dsh_split_env
	jumpn 1,%L49
	move 1,010
	move 2,013
	move 3,014
	movei 4,1
	pushj 17,dsh_var_set
%L49:
	addi 012,1
	addi 011,1
	skipn (012)
	jrst %L21
	cail 011,0
	cail 011,0100
	trna
	jrst %L70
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
	jumpe 1,%L80
	jumpn 2,%L79
%L80:
	seto 4,
	jrst %L78
%L79:
	hrrz 010,(2)
	seto 4,
	cail 010,0
	cail 010,0265
	jrst %L78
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
	jrst %L89
	move 1,013
	addi 1,1
	move 2,014
	addi 2,1
%L87:
	move 7,(2)
	movem 7,(1)
	addi 2,1
	addi 1,1
	aos 4,3
	tlc 4,0400000
	camge 4,6
	jrst %L87
%L89:
	movei 4,0
%L78:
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
	jrst %L90
	movei 6,0
	camge 3,[-0377777777777]
	jrst %L102
	move 1,2
	add 1,4
%L100:
	move 4,(1)
	addi 1,1
	jumpe 4,%L97
	hrrz 4,(4)
	cail 4,0
	cail 4,0101
	trna
	jrst %L94
%L97:
	seto 1,
	jrst %L90
%L94:
	aos 4,6
	tlc 4,0400000
	camge 4,3
	jrst %L100
%L102:
	movei 1,0
%L90:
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
	jrst %L104
	jumpe 4,%L172
	move 011,2
	addi 011,3
	move 1,011
	move 2,1(4)
	pushj 17,dsh_s6_from_counted
	jumpn 1,%L172
	move 1,011
	move 2,[POINT 9,%LLC0,8]
	pushj 17,dsh_s6_eq_text
	jumpe 1,%L111
	movei 4,2
	caie 012,2
	jrst %L103
	movei 6,4
	movem 6,(010)
	jrst %L178
%L111:
	move 1,011
	move 2,[POINT 9,%LLC1,8]
	pushj 17,dsh_s6_eq_text
	jumpe 1,%L124
	movei 4,2
	caie 012,2
	jrst %L103
	movei 6,1
	movem 6,2(010)
	jrst %L104
%L124:
	move 1,011
	move 2,[POINT 9,%LLC2,8]
	pushj 17,dsh_s6_eq_text
	jumpn 1,%L138
	move 1,011
	move 2,[POINT 9,%LLC3,8]
	pushj 17,dsh_s6_eq_text
	jumpe 1,%L137
%L138:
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
	jrst %L172
	move 1,014
	move 2,2(013)
	pushj 17,dsh_line_from_counted
	jumpn 1,%L172
	subi 012,3
	move 1,013
	movei 2,3
	move 3,012
	pushj 17,dsh_validate_counted_args
	movei 4,0
	jumpe 1,%L103
%L172:
	movei 4,2
	jrst %L103
%L137:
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
	jrst %L103
%L104:
	movei 1,030
	movei 2,0
	pushj 17,dsys_procctl
	skipge 1
	tdza 1,1
	movei 1,1
	movem 1,1(010)
%L178:
	movei 4,0
%L103:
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
	jrst %L180
	skipe 4,1(010)
	movei 4,1
	movem 4,0135(011)
	jrst %L179
%L180:
	movei 6,4
	camn 4,6
	tdza 3,3
	movei 3,1
	addi 3,2
	caie 4,3
	jrst %L183
	move 1,011
	addi 1,0114
	move 2,010
	addi 2,3
	pushj 17,dsh_s6_copy
	movei 3,2
%L183:
	move 4,012
	sub 4,3
	movem 4,0131(011)
	add 3,013
	jumpn 4,%L187
	movei 3,0
%L187:
	movem 3,0130(011)
%L179:
	movei 0,010
	hrli 0,0777775(017)
	blt 0,013
	sub 017,[4,,4]
	popj 17,

dsh_interactive_reserve_v31:
	push 017,010
	push 017,011
	hlrz 010,dsh_interactive_manifest_v31+2
	hrrz 011,dsh_interactive_manifest_v31+2
	cail 010,020
	cail 010,040000
	jrst %L191
	jumpe 011,%L191
	movei 4,040000
	sub 4,010
	move 3,011
	tlc 3,0400000
	tlc 4,0400000
	camle 3,4
	jrst %L191
	trne 010,01777
	jrst %L191
	movei 1,0
	pushj 17,dsys_brk
	camn 1,010
	jrst %L190
%L191:
	seto 1,
	jrst %L189
%L190:
	move 010,1
	add 010,011
	move 1,010
	pushj 17,dsys_brk
	came 1,010
	tdza 1,1
	movei 1,1
	subi 1,1
%L189:
	pop 017,011
	pop 017,010
	popj 17,

	.globl	dsh_init_entry_v8
dsh_init_entry_v8:
	add 017,[2,,2]
	movem 010,0777777(017)
	hrrz 010,1
	move 4,(010)
	caie 4,1
	jrst %L196
	move 1,2(010)
	move 2,3(010)
	move 3,4(010)
	move 4,5(010)
	move 010,0777777(017)
	sub 017,[2,,2]
	jrst dsh_start_classify
%L196:
	seto 3,
	caie 4,2
	jrst %L194
	move 4,3(010)
	skipe 2(4)
	jrst %L199
	skipn 1(4)
	jrst %L198
%L199:
	pushj 17,dsh_interactive_reserve_v31
	movei 3,2
	jumpn 1,%L194
%L198:
	move 6,6(010)
	movem 6,(017)
	move 1,1(010)
	move 2,3(010)
	move 3,4(010)
	move 4,5(010)
	pushj 17,dsh_start_apply
	movei 3,0
%L194:
	move 1,3
	move 010,0777777(017)
	sub 017,[2,,2]
	popj 17,


	.entry dsh_init_entry_v8
