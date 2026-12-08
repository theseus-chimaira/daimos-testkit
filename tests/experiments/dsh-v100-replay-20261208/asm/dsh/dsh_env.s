	.abi native71
	.text
dsh_name_char:
	movei 4,0
	cail 1,0101
	cail 1,0133
	trna
	jrst %L3
	cain 1,0137
	jrst %L3
	jumpn 2,%L2
	caig 1,057
	jrst %L2
	caig 1,071
%L3:
	movei 4,1
%L2:
	move 1,4
	popj 17,

dsh_append_arg:
	add 3,0130(2)
	move 2,(3)
	jrst dsh_s6_append_record

dsh_append_uint:
	add 017,[5,,5]
	movem 010,0777774(017)
	movem 011,0777775(017)
	move 011,1
	movei 010,0777776(017)
	move 1,010
	pushj 17,u_uint_s6
	move 1,011
	move 2,010
	pushj 17,dsh_s6_append_record
	move 010,0777774(017)
	move 011,0777775(017)
	sub 017,[5,,5]
	popj 17,

	.globl	dsh_expand_record
dsh_expand_record:
	add 017,[015,,015]
	movem 016,0777764(017)
	movei 0,0777765(017)
	hrli 0,010
	blt 0,0777772(017)
	move 013,1
	move 014,2
	move 012,3
	move 016,4
	hrrz 015,(2)
	move 1,2
	movei 2,0777773(017)
	pushj 17,dsh_record_masks
	move 1,012
	pushj 17,dsh_s6_clear
	jumpe 016,%L19
	move 1,016
	pushj 17,dsh_mask_clear
%L19:
	movei 011,0
	caml 011,015
	jrst %L86
%L84:
	move 2,011
	addi 011,1
	move 1,014
	pushj 17,dsh_record_get
	move 010,1
	setzm (017)
	jumpe 016,%L24
	move 2,011
	subi 2,1
	movei 1,0777773(017)
	addi 1,2
	pushj 17,dsh_mask_test
	jumpe 1,%L24
	movei 6,1
	movem 6,(017)
%L24:
	caie 010,044
	jrst %L30
	move 2,011
	subi 2,1
	movei 1,0777773(017)
	pushj 17,dsh_mask_test
	jumpn 1,%L30
	camge 011,015
	jrst %L29
%L30:
	move 6,(012)
	movem 6,0777777(017)
	move 1,012
	move 2,010
	pushj 17,dsh_s6_append
	jrst %L90
%L29:
	move 6,(012)
	movem 6,0777777(017)
	move 1,014
	move 2,011
	pushj 17,dsh_record_get
	move 010,1
	move 4,1
	subi 4,060
	move 3,4
	tlc 3,0400000
	camle 3,[-0377777777767]
	jrst %L37
	addi 011,1
	jumpn 4,%L38
	move 1,012
	move 2,013
	addi 2,0114
	jrst %L91
%L38:
	move 4,0131(013)
	tlc 4,0400000
	camle 3,4
	jrst %L36
	subi 010,061
	move 1,012
	move 2,013
	move 3,010
	pushj 17,dsh_append_arg
	jrst %L90
%L37:
	cain 1,077
	jrst %L45
	caie 1,043
	jrst %L44
%L45:
	addi 011,1
	caie 010,077
	jrst %L49
	move 2,0132(013)
	jrst %L50
%L49:
	move 2,0131(013)
%L50:
	move 1,012
	pushj 17,dsh_append_uint
	jrst %L90
%L44:
	caie 1,044
	jrst %L51
	addi 011,1
	pushj 17,dsys_getpid
	move 2,1
	jumpl 1,%L70
	move 1,012
	pushj 17,dsh_append_uint
	jumpe 1,%L36
	jrst %L70
%L51:
	caie 1,0100
	jrst %L54
	addi 011,1
	movei 010,0
	skipl 6,0131(013)
	cail 6,1
	trna
	jrst %L36
%L61:
	jumpe 010,%L59
	move 1,012
	movei 2,040
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L16
%L59:
	move 1,012
	move 2,013
	move 3,010
	pushj 17,dsh_append_arg
	seto 4,
	jumpn 1,%L16
	aos 3,010
	tlc 3,0400000
	move 4,0131(013)
	tlc 4,0400000
	camge 3,4
	jrst %L61
	jrst %L36
%L54:
	caie 1,0133
	jrst %L62
	aos 010,011
	jrst %L63
%L68:
	move 1,014
	move 2,011
	pushj 17,dsh_record_get
	came 011,010
	tdza 2,2
	movei 2,1
	pushj 17,dsh_name_char
	seto 4,
	jumpe 1,%L16
	addi 011,1
%L63:
	caml 011,015
	jrst %L64
	move 1,014
	move 2,011
	pushj 17,dsh_record_get
	caie 1,0135
	jrst %L68
%L64:
	camn 011,010
	jrst %L70
	camge 011,015
	jrst %L69
%L70:
	seto 4,
	jrst %L16
%L69:
	move 4,011
	aoja 011,%L71
%L62:
	move 010,011
	caml 011,015
	jrst %L73
%L76:
	move 1,014
	move 2,011
	pushj 17,dsh_record_get
	came 011,010
	tdza 2,2
	movei 2,1
	pushj 17,dsh_name_char
	jumpe 1,%L73
	addi 011,1
	camge 011,015
	jrst %L76
%L73:
	move 4,011
%L71:
	move 1,013
	move 2,014
	move 3,010
	pushj 17,dsh_var_get_range
	move 2,1
	jumpe 1,%L36
	move 1,012
%L91:
	pushj 17,dsh_s6_append_s6
%L90:
	seto 4,
	jumpn 1,%L16
%L36:
	skipn (017)
	jrst %L20
	move 010,0777777(017)
	caml 010,(012)
	jrst %L20
%L83:
	move 1,016
	move 2,010
	pushj 17,dsh_mask_set
	addi 010,1
	camge 010,(012)
	jrst %L83
%L20:
	camge 011,015
	jrst %L84
%L86:
	movei 4,0
%L16:
	move 1,4
	move 016,0777764(017)
	movei 0,010
	hrli 0,0777765(017)
	blt 0,015
	sub 017,[015,,015]
	popj 17,

	.comm	dsh_var_scratch, 48
