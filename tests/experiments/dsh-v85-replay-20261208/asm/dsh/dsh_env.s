	.abi native71
	.text
dsh_name_char:
	movei 4,1
	cail 1,0101
	cail 1,0133
	trna
	jrst %L1
	jumpn 2,%L3
	caig 1,057
	jrst %L3
	caig 1,071
	jrst %L1
%L3:
	movei 6,0137
	came 1,6
	tdza 4,4
	movei 4,1
%L1:
	move 1,4
	popj 17,

dsh_append_arg:
	skipn 0131(2)
	jrst %L5
	move 4,3
	muli 4,014
	trne 4,1
	tloa 5,0400000
	tlz 5,0400000
	move 2,0131(2)
	add 2,5
	jrst dsh_s6_append_s6
%L5:
	add 3,0132(2)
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
	jumpe 016,%L22
	move 1,016
	pushj 17,dsh_mask_clear
%L22:
	movei 011,0
	caml 011,015
	jrst %L84
%L82:
	move 2,011
	addi 011,1
	move 1,014
	pushj 17,dsh_record_get
	move 010,1
	setzm (017)
	jumpe 016,%L27
	move 2,011
	subi 2,1
	movei 1,0777773(017)
	addi 1,2
	pushj 17,dsh_mask_test
	jumpe 1,%L27
	movei 6,1
	movem 6,(017)
%L27:
	caie 010,044
	jrst %L33
	move 2,011
	subi 2,1
	movei 1,0777773(017)
	pushj 17,dsh_mask_test
	jumpn 1,%L33
	camge 011,015
	jrst %L32
%L33:
	move 6,(012)
	movem 6,0777777(017)
	move 1,012
	move 2,010
	pushj 17,dsh_s6_append
	jrst %L88
%L32:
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
	jrst %L40
	addi 011,1
	jumpn 4,%L41
	skipn 2,0130(013)
	jrst %L39
	jrst %L89
%L41:
	move 4,0133(013)
	tlc 4,0400000
	camle 3,4
	jrst %L39
	subi 010,061
	move 1,012
	move 2,013
	move 3,010
	pushj 17,dsh_append_arg
	jrst %L88
%L40:
	caie 1,077
	jrst %L45
	addi 011,1
	move 1,012
	move 2,0134(013)
	jrst %L90
%L45:
	caie 1,043
	jrst %L47
	addi 011,1
	move 1,012
	move 2,0133(013)
%L90:
	pushj 17,dsh_append_uint
	jrst %L88
%L47:
	caie 1,044
	jrst %L49
	addi 011,1
	pushj 17,dsys_getpid
	move 2,1
	jumpl 1,%L68
	move 1,012
	pushj 17,dsh_append_uint
	jumpe 1,%L39
	jrst %L68
%L49:
	caie 1,0100
	jrst %L52
	addi 011,1
	movei 010,0
	skipl 6,0133(013)
	cail 6,1
	trna
	jrst %L39
%L59:
	jumpe 010,%L57
	move 1,012
	movei 2,040
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L19
%L57:
	move 1,012
	move 2,013
	move 3,010
	pushj 17,dsh_append_arg
	seto 4,
	jumpn 1,%L19
	aos 3,010
	tlc 3,0400000
	move 4,0133(013)
	tlc 4,0400000
	camge 3,4
	jrst %L59
	jrst %L39
%L52:
	caie 1,0133
	jrst %L60
	aos 010,011
	jrst %L61
%L66:
	move 1,014
	move 2,011
	pushj 17,dsh_record_get
	came 011,010
	tdza 2,2
	movei 2,1
	pushj 17,dsh_name_char
	seto 4,
	jumpe 1,%L19
	addi 011,1
%L61:
	caml 011,015
	jrst %L62
	move 1,014
	move 2,011
	pushj 17,dsh_record_get
	caie 1,0135
	jrst %L66
%L62:
	camn 011,010
	jrst %L68
	camge 011,015
	jrst %L67
%L68:
	seto 4,
	jrst %L19
%L67:
	move 4,011
	aoja 011,%L69
%L60:
	move 010,011
	caml 011,015
	jrst %L71
%L74:
	move 1,014
	move 2,011
	pushj 17,dsh_record_get
	came 011,010
	tdza 2,2
	movei 2,1
	pushj 17,dsh_name_char
	jumpe 1,%L71
	addi 011,1
	camge 011,015
	jrst %L74
%L71:
	move 4,011
%L69:
	move 1,013
	move 2,014
	move 3,010
	pushj 17,dsh_var_get_range
	move 2,1
	jumpe 1,%L39
%L89:
	move 1,012
	pushj 17,dsh_s6_append_s6
%L88:
	seto 4,
	jumpn 1,%L19
%L39:
	skipn (017)
	jrst %L23
	jumpe 016,%L23
	move 010,0777777(017)
	caml 010,(012)
	jrst %L23
%L81:
	move 1,016
	move 2,010
	pushj 17,dsh_mask_set
	addi 010,1
	camge 010,(012)
	jrst %L81
%L23:
	camge 011,015
	jrst %L82
%L84:
	movei 4,0
%L19:
	move 1,4
	move 016,0777764(017)
	movei 0,010
	hrli 0,0777765(017)
	blt 0,015
	sub 017,[015,,015]
	popj 17,

	.comm	dsh_var_scratch, 48
