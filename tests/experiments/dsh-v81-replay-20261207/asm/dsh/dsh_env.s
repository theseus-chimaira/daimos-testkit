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

dsh_var_get_range:
	add 017,[021,,021]
	movei 0,0777760(017)
	hrli 0,010
	blt 0,0777764(017)
	move 014,1
	move 012,2
	move 010,3
	move 011,4
	movei 013,0777765(017)
	move 1,013
	pushj 17,dsh_s6_clear
	caml 010,011
	jrst %L35
%L29:
	move 1,012
	move 2,010
	pushj 17,dsh_record_get
	move 2,1
	move 1,013
	pushj 17,dsh_s6_append
	movei 4,0
	jumpn 1,%L19
	addi 010,1
	camge 010,011
	jrst %L29
%L35:
	move 1,014
	movei 2,0777765(017)
	pushj 17,dsh_var_get
	move 4,1
%L19:
	move 1,4
	movei 0,010
	hrli 0,0777760(017)
	blt 0,014
	sub 017,[021,,021]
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
	jumpe 016,%L39
	move 1,016
	pushj 17,dsh_mask_clear
%L39:
	movei 011,0
	caml 011,015
	jrst %L101
%L99:
	move 2,011
	addi 011,1
	move 1,014
	pushj 17,dsh_record_get
	move 010,1
	setzm (017)
	jumpe 016,%L44
	move 2,011
	subi 2,1
	movei 1,0777773(017)
	addi 1,2
	pushj 17,dsh_mask_test
	jumpe 1,%L44
	movei 6,1
	movem 6,(017)
%L44:
	caie 010,044
	jrst %L50
	move 2,011
	subi 2,1
	movei 1,0777773(017)
	pushj 17,dsh_mask_test
	jumpn 1,%L50
	camge 011,015
	jrst %L49
%L50:
	move 6,(012)
	movem 6,0777777(017)
	move 1,012
	move 2,010
	pushj 17,dsh_s6_append
	jrst %L105
%L49:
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
	jrst %L57
	addi 011,1
	jumpn 4,%L58
	skipn 2,0130(013)
	jrst %L56
	jrst %L106
%L58:
	move 4,0133(013)
	tlc 4,0400000
	camle 3,4
	jrst %L56
	subi 010,061
	move 1,012
	move 2,013
	move 3,010
	pushj 17,dsh_append_arg
	jrst %L105
%L57:
	caie 1,077
	jrst %L62
	addi 011,1
	move 1,012
	move 2,0134(013)
	jrst %L107
%L62:
	caie 1,043
	jrst %L64
	addi 011,1
	move 1,012
	move 2,0133(013)
%L107:
	pushj 17,dsh_append_uint
	jrst %L105
%L64:
	caie 1,044
	jrst %L66
	addi 011,1
	pushj 17,dsys_getpid
	move 2,1
	jumpl 1,%L85
	move 1,012
	pushj 17,dsh_append_uint
	jumpe 1,%L56
	jrst %L85
%L66:
	caie 1,0100
	jrst %L69
	addi 011,1
	movei 010,0
	skipl 6,0133(013)
	cail 6,1
	trna
	jrst %L56
%L76:
	jumpe 010,%L74
	move 1,012
	movei 2,040
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L36
%L74:
	move 1,012
	move 2,013
	move 3,010
	pushj 17,dsh_append_arg
	seto 4,
	jumpn 1,%L36
	aos 3,010
	tlc 3,0400000
	move 4,0133(013)
	tlc 4,0400000
	camge 3,4
	jrst %L76
	jrst %L56
%L69:
	caie 1,0133
	jrst %L77
	aos 010,011
	jrst %L78
%L83:
	move 1,014
	move 2,011
	pushj 17,dsh_record_get
	came 011,010
	tdza 2,2
	movei 2,1
	pushj 17,dsh_name_char
	seto 4,
	jumpe 1,%L36
	addi 011,1
%L78:
	caml 011,015
	jrst %L79
	move 1,014
	move 2,011
	pushj 17,dsh_record_get
	caie 1,0135
	jrst %L83
%L79:
	camn 011,010
	jrst %L85
	camge 011,015
	jrst %L84
%L85:
	seto 4,
	jrst %L36
%L84:
	move 4,011
	aoja 011,%L86
%L77:
	move 010,011
	caml 011,015
	jrst %L88
%L91:
	move 1,014
	move 2,011
	pushj 17,dsh_record_get
	came 011,010
	tdza 2,2
	movei 2,1
	pushj 17,dsh_name_char
	jumpe 1,%L88
	addi 011,1
	camge 011,015
	jrst %L91
%L88:
	move 4,011
%L86:
	move 1,013
	move 2,014
	move 3,010
	pushj 17,dsh_var_get_range
	move 2,1
	jumpe 1,%L56
%L106:
	move 1,012
	pushj 17,dsh_s6_append_s6
%L105:
	seto 4,
	jumpn 1,%L36
%L56:
	skipn (017)
	jrst %L40
	jumpe 016,%L40
	move 010,0777777(017)
	caml 010,(012)
	jrst %L40
%L98:
	move 1,016
	move 2,010
	pushj 17,dsh_mask_set
	addi 010,1
	camge 010,(012)
	jrst %L98
%L40:
	camge 011,015
	jrst %L99
%L101:
	movei 4,0
%L36:
	move 1,4
	move 016,0777764(017)
	movei 0,010
	hrli 0,0777765(017)
	blt 0,015
	sub 017,[015,,015]
	popj 17,

	.comm	dsh_var_scratch, 48
