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
	add 017,[010,,010]
	movei 0,0777771(017)
	hrli 0,010
	blt 0,0777775(017)
	setzb 010,011
	move 014,1
	movei 012,0
%L13:
	movei 013,0777776(017)
	tlo 013,0331100
	move 7,012
	andi 7,3
	move 4,012
	ash 4,-2	; ashrsi3_pointer
	add 4,013
	move 6,013
	hrr 6,4
	jumpe 7,%L18
	hllz 1,6
%L17:
	ibp 1
	sojn 7,%L17	; decrement_and_branch_until_zero
	move 4,6
	add 4,1
	hll 4,1
	move 6,4
%L18:
	move 011,2
	move 010,2
	lsh 010,-43
	tlz 011,0400000
	divi 010,012
	move 4,011
	addi 4,060
	dpb 4,6
	addi 012,1
	skipn 2,010
	jrst %L14
	cail 012,0
	cail 012,014
	trna
	jrst %L13
%L14:
	jumpe 012,%L33
%L31:
	sos 1,012
	andi 1,3
	move 4,012
	ash 4,-2	; ashrsi3_pointer
	add 4,013
	move 2,013
	hrr 2,4
	jumpe 1,%L30
	hllz 3,2
%L29:
	ibp 3
	sojn 1,%L29	; decrement_and_branch_until_zero
	move 4,2
	add 4,3
	hll 4,3
	move 2,4
%L30:
	ldb 2,2
	move 1,014
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L12
	jumpn 012,%L31
%L33:
	movei 4,0
%L12:
	move 1,4
	movei 0,010
	hrli 0,0777771(017)
	blt 0,014
	sub 017,[010,,010]
	popj 17,

dsh_var_get_range:
	add 017,[021,,021]
	movei 0,0777760(017)
	hrli 0,010
	blt 0,0777764(017)
	move 013,1
	move 012,2
	move 010,3
	move 011,4
	movei 014,0777765(017)
	move 1,014
	pushj 17,dsh_s6_clear
	move 4,010
	tlc 4,0400000
	tlc 011,0400000
	caml 4,011
	jrst %L50
%L44:
	move 1,012
	move 2,010
	pushj 17,dsh_record_get
	move 2,1
	move 1,014
	pushj 17,dsh_s6_append
	movei 4,0
	jumpn 1,%L34
	aos 4,010
	tlc 4,0400000
	camge 4,011
	jrst %L44
%L50:
	move 1,013
	movei 2,0777765(017)
	pushj 17,dsh_var_get
	move 4,1
%L34:
	move 1,4
	movei 0,010
	hrli 0,0777760(017)
	blt 0,014
	sub 017,[021,,021]
	popj 17,

	.globl	dsh_expand_record
dsh_expand_record:
	add 017,[017,,017]
	movem 016,0777762(017)
	movei 0,0777763(017)
	hrli 0,010
	blt 0,0777770(017)
	move 015,1
	move 016,2
	move 014,3
	movem 4,0777775(017)
	hrrz 6,(2)
	movem 6,0777776(017)
	move 1,2
	movei 2,0777771(017)
	pushj 17,dsh_record_masks
	move 1,014
	pushj 17,dsh_s6_clear
	skipn 0777775(017)
	jrst %L54
	move 1,0777775(017)
	pushj 17,dsh_mask_clear
%L54:
	movei 011,0
	move 6,0777776(017)
	cail 6,0
	cail 6,1
	trna
	jrst %L116
%L114:
	move 2,011
	addi 011,1
	move 1,016
	pushj 17,dsh_record_get
	move 010,1
	setzm (017)
	skipn 0777775(017)
	jrst %L59
	move 2,011
	subi 2,1
	movei 1,0777771(017)
	addi 1,2
	pushj 17,dsh_mask_test
	jumpe 1,%L59
	movei 6,1
	movem 6,(017)
%L59:
	caie 010,044
	jrst %L65
	move 2,011
	subi 2,1
	movei 1,0777771(017)
	pushj 17,dsh_mask_test
	jumpn 1,%L65
	move 012,011
	tlc 012,0400000
	move 013,0777776(017)
	tlc 013,0400000
	camge 012,013
	jrst %L64
%L65:
	move 6,(014)
	movem 6,0777777(017)
	move 1,014
	move 2,010
	pushj 17,dsh_s6_append
	jrst %L120
%L64:
	move 6,(014)
	movem 6,0777777(017)
	move 1,016
	move 2,011
	pushj 17,dsh_record_get
	move 010,1
	move 4,1
	subi 4,060
	move 3,4
	tlc 3,0400000
	camle 3,[-0377777777767]
	jrst %L72
	addi 011,1
	jumpn 4,%L73
	skipn 2,0130(015)
	jrst %L71
	jrst %L121
%L73:
	move 4,0133(015)
	tlc 4,0400000
	camle 3,4
	jrst %L71
	subi 010,061
	move 1,014
	move 2,015
	move 3,010
	pushj 17,dsh_append_arg
	jrst %L120
%L72:
	caie 1,077
	jrst %L77
	addi 011,1
	move 1,014
	move 2,0134(015)
	jrst %L122
%L77:
	caie 1,043
	jrst %L79
	addi 011,1
	move 1,014
	move 2,0133(015)
%L122:
	pushj 17,dsh_append_uint
	jrst %L120
%L79:
	caie 1,044
	jrst %L81
	addi 011,1
	pushj 17,dsys_getpid
	move 2,1
	jumpl 1,%L100
	move 1,014
	pushj 17,dsh_append_uint
	jumpe 1,%L71
	jrst %L100
%L81:
	caie 1,0100
	jrst %L84
	addi 011,1
	movei 010,0
	skipl 6,0133(015)
	cail 6,1
	trna
	jrst %L71
%L91:
	jumpe 010,%L89
	move 1,014
	movei 2,040
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L51
%L89:
	move 1,014
	move 2,015
	move 3,010
	pushj 17,dsh_append_arg
	seto 4,
	jumpn 1,%L51
	aos 3,010
	tlc 3,0400000
	move 4,0133(015)
	tlc 4,0400000
	camge 3,4
	jrst %L91
	jrst %L71
%L84:
	caie 1,0133
	jrst %L92
	aos 010,011
	jrst %L93
%L98:
	move 1,016
	move 2,011
	pushj 17,dsh_record_get
	came 011,010
	tdza 2,2
	movei 2,1
	pushj 17,dsh_name_char
	seto 4,
	jumpe 1,%L51
	addi 011,1
%L93:
	move 012,011
	tlc 012,0400000
	caml 012,013
	jrst %L94
	move 1,016
	move 2,011
	pushj 17,dsh_record_get
	caie 1,0135
	jrst %L98
%L94:
	camn 011,010
	jrst %L100
	move 4,011
	addi 011,1
	camge 012,013
	jrst %L101
%L100:
	seto 4,
	jrst %L51
%L92:
	move 010,011
	caml 012,013
	jrst %L103
%L106:
	move 1,016
	move 2,011
	pushj 17,dsh_record_get
	came 011,010
	tdza 2,2
	movei 2,1
	pushj 17,dsh_name_char
	jumpe 1,%L103
	aos 4,011
	tlc 4,0400000
	camge 4,013
	jrst %L106
%L103:
	move 4,011
%L101:
	move 1,015
	move 2,016
	move 3,010
	pushj 17,dsh_var_get_range
	move 2,1
	jumpe 1,%L71
%L121:
	move 1,014
	pushj 17,dsh_s6_append_s6
%L120:
	seto 4,
	jumpn 1,%L51
%L71:
	skipn (017)
	jrst %L55
	skipn 0777775(017)
	jrst %L55
	move 010,0777777(017)
	move 3,010
	tlc 3,0400000
	move 4,(014)
	tlc 4,0400000
	caml 3,4
	jrst %L55
%L113:
	move 1,0777775(017)
	move 2,010
	pushj 17,dsh_mask_set
	aos 3,010
	tlc 3,0400000
	move 4,(014)
	tlc 4,0400000
	camge 3,4
	jrst %L113
%L55:
	move 3,011
	tlc 3,0400000
	move 4,0777776(017)
	tlc 4,0400000
	camge 3,4
	jrst %L114
%L116:
	movei 4,0
%L51:
	move 1,4
	move 016,0777762(017)
	movei 0,010
	hrli 0,0777763(017)
	blt 0,015
	sub 017,[017,,017]
	popj 17,

	.comm	dsh_var_scratch, 48
