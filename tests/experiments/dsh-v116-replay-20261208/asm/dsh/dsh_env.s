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

dsh_expand:
	add 017,[040,,040]
	movem 016,0777741(017)
	movei 0,0777742(017)
	hrli 0,010
	blt 0,0777747(017)
	move 015,1
	move 014,2
	move 013,3
	movem 4,0777776(017)
	hrrz 016,(2)
	move 1,2
	movei 2,0777750(017)
	pushj 17,dsh_record_masks
	move 1,013
	pushj 17,dsh_s6_clear
	skipn 0777776(017)
	jrst %L18
	move 1,0777776(017)
	pushj 17,dsh_mask_clear
%L18:
	movei 011,0
	caml 011,016
	jrst %L87
%L85:
	move 2,011
	addi 011,1
	move 1,014
	pushj 17,dsh_record_get
	move 010,1
	skipn 0777737(017)
	jrst %L23
	caie 1,0134
	jrst %L23
	caml 011,016
	jrst %L23
	move 1,014
	move 2,011
	pushj 17,dsh_record_get
	cain 1,044
	jrst %L24
	move 1,014
	move 2,011
	pushj 17,dsh_record_get
	caie 1,0134
	jrst %L23
%L24:
	move 2,011
	addi 011,1
	move 1,014
	pushj 17,dsh_record_get
	move 2,1
	move 1,013
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L16
	jrst %L19
%L23:
	setzm (017)
	skipn 0777776(017)
	jrst %L26
	move 2,011
	subi 2,1
	movei 1,0777750(017)
	addi 1,2
	pushj 17,dsh_mask_test
	jumpe 1,%L26
	movei 6,1
	movem 6,(017)
%L26:
	caie 010,044
	jrst %L30
	move 2,011
	subi 2,1
	movei 1,0777750(017)
	pushj 17,dsh_mask_test
	jumpn 1,%L30
	camge 011,016
	jrst %L29
%L30:
	move 6,(013)
	movem 6,0777777(017)
	move 1,013
	move 2,010
	pushj 17,dsh_s6_append
	jrst %L91
%L29:
	move 6,(013)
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
	jrst %L35
	addi 011,1
	jumpn 4,%L36
	move 1,013
	move 2,015
	addi 2,0114
	jrst %L92
%L36:
	move 4,0131(015)
	tlc 4,0400000
	camle 3,4
	jrst %L34
	move 3,1
	subi 3,061
	move 1,013
	move 2,015
	pushj 17,dsh_append_arg
	jrst %L91
%L35:
	cain 1,077
	jrst %L42
	caie 1,043
	jrst %L41
%L42:
	addi 011,1
	caie 010,077
	jrst %L44
	move 2,0132(015)
	jrst %L45
%L44:
	move 2,0131(015)
%L45:
	move 1,013
	pushj 17,dsh_append_uint
	jrst %L91
%L41:
	caie 1,044
	jrst %L46
	addi 011,1
	pushj 17,dsys_getpid
	move 2,1
	jumpl 1,%L74
	move 1,013
	pushj 17,dsh_append_uint
	jrst %L93
%L46:
	caie 1,0100
	jrst %L49
	addi 011,1
	movei 010,0
	skipl 6,0131(015)
	cail 6,1
	trna
	jrst %L34
%L56:
	jumpe 010,%L54
	move 1,013
	movei 2,040
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L16
%L54:
	move 1,013
	move 2,015
	move 3,010
	pushj 17,dsh_append_arg
	seto 4,
	jumpn 1,%L16
	aos 3,010
	tlc 3,0400000
	move 4,0131(015)
	tlc 4,0400000
	camge 3,4
	jrst %L56
	jrst %L34
%L49:
	caie 1,0133
	jrst %L57
	aos 010,011
	jrst %L58
%L63:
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
%L58:
	caml 011,016
	jrst %L59
	move 1,014
	move 2,011
	pushj 17,dsh_record_get
	caie 1,0135
	jrst %L63
%L59:
	camn 011,010
	jrst %L74
	caml 011,016
	jrst %L74
	move 012,011
	aoja 011,%L66
%L57:
	move 010,011
	caml 011,016
	jrst %L68
%L71:
	move 1,014
	move 2,011
	pushj 17,dsh_record_get
	came 011,010
	tdza 2,2
	movei 2,1
	pushj 17,dsh_name_char
	jumpe 1,%L68
	addi 011,1
	camge 011,016
	jrst %L71
%L68:
	move 012,011
%L66:
	skipn 0777737(017)
	jrst %L72
	move 4,012
	sub 4,010
	caie 4,3
	jrst %L72
	move 1,014
	move 2,010
	pushj 17,dsh_record_get
	caie 1,0120
	jrst %L72
	move 2,010
	addi 2,1
	move 1,014
	pushj 17,dsh_record_get
	caie 1,0127
	jrst %L72
	move 2,010
	addi 2,2
	move 1,014
	pushj 17,dsh_record_get
	caie 1,0104
	jrst %L72
	movei 010,0777754(017)
	move 1,010
	movei 2,022
	pushj 17,dsys_getcwd
	jumpn 1,%L74
	hrrz 4,0777754(017)
	cail 4,0
	cail 4,0101
	jrst %L74
	move 1,013
	move 2,010
	pushj 17,dsh_s6_append_record
%L93:
	jumpe 1,%L34
%L74:
	seto 4,
	jrst %L16
%L72:
	move 1,015
	move 2,014
	move 3,010
	move 4,012
	pushj 17,dsh_var_get_range
	move 2,1
	jumpe 1,%L34
	move 1,013
%L92:
	pushj 17,dsh_s6_append_s6
%L91:
	seto 4,
	jumpn 1,%L16
%L34:
	skipn (017)
	jrst %L19
	move 010,0777777(017)
	caml 010,(013)
	jrst %L19
%L84:
	move 1,0777776(017)
	move 2,010
	pushj 17,dsh_mask_set
	addi 010,1
	camge 010,(013)
	jrst %L84
%L19:
	camge 011,016
	jrst %L85
%L87:
	movei 4,0
%L16:
	move 1,4
	move 016,0777741(017)
	movei 0,010
	hrli 0,0777742(017)
	blt 0,015
	sub 017,[040,,040]
	popj 17,

	.globl	dsh_expand_record
dsh_expand_record:
	add 017,[1,,1]
	setzm (017)
	pushj 17,dsh_expand
	sub 017,[1,,1]
	popj 17,

	.globl	dsh_expand_prompt
dsh_expand_prompt:
	add 017,[020,,020]
	movem 010,0777761(017)
	movem 011,0777762(017)
	movem 012,0777763(017)
	move 010,1
	move 011,3
	movei 012,0777764(017)
	move 1,2
	move 2,012
	movei 3,014
	pushj 17,dsh_s6_pack
	seto 4,
	jumpn 1,%L95
	movei 6,1
	movem 6,(017)
	move 1,010
	move 2,012
	move 3,011
	movei 4,0
	pushj 17,dsh_expand
	move 4,1
%L95:
	move 1,4
	move 010,0777761(017)
	move 011,0777762(017)
	move 012,0777763(017)
	sub 017,[020,,020]
	popj 17,

	.comm	dsh_var_scratch, 48
