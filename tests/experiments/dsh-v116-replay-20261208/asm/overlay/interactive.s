	.abi native71
	.text
dsh_basic_append:
	push 017,010
	push 017,011
	push 017,012
	move 010,1
	move 1,dsh_transient_v43
	caile 1,0263
	jrst %L3
	caig 010,037
	jrst %L3
	caig 010,0137
	jrst %L2
%L3:
	seto 1,
	jrst %L1
%L2:
	move 011,1
	move 012,011
	ash 011,-43
	divi 011,6
	move 6,011
	subi 010,040
	move 011,1
	move 012,011
	ash 011,-43
	divi 011,6
	move 5,012
	move 2,5
	muli 2,6
	trne 2,1
	tloa 3,0400000
	tlz 3,0400000
	movei 4,036
	sub 4,3
	lsh 010,0(4)
	iorm 010,dsh_transient_v43+1(6)
	aos dsh_transient_v43
	movei 1,0
%L1:
	pop 017,012
	pop 017,011
	pop 017,010
	popj 17,

%LLC0:
	.word	010040010000
dsh_basic_key:
	push 017,010
	push 017,011
	push 017,012
	move 010,1
	cain 1,010
	jrst %L6
	caie 1,0177
	jrst %L5
%L6:
	skipn 3,dsh_transient_v43
	jrst %L4
	sos 011,3
	move 1,011
	move 2,1
	ash 1,-43
	divi 1,6
	move 011,1
	move 2,3
	move 3,2
	ash 2,-43
	divi 2,6
	move 5,3
	move 6,5
	muli 6,6
	trne 6,1
	tloa 7,0400000
	tlz 7,0400000
	movei 3,036
	sub 3,7
	movei 4,077
	lsh 4,0(3)
	andcam 4,dsh_transient_v43+1(011)
	sos dsh_transient_v43
	movei 1,1
	move 2,[POINT 9,%LLC0,8]
	pop 017,012
	pop 017,011
	pop 017,010
	jrst u_puts
%L5:
	cail 1,0141
	cail 1,0173
	jrst %L14
	subi 010,040
%L14:
	cain 010,011
	movei 010,040
	cail 010,040
	cail 010,0140
	jrst %L4
	move 1,010
	pushj 17,dsh_basic_append
	jumpe 1,%L17
	movei 1,1
	movei 2,7
	jrst %L19
%L17:
	movei 1,1
	move 2,010
%L19:
	pop 017,012
	pop 017,011
	pop 017,010
	jrst u_putc
%L4:
	pop 017,012
	pop 017,011
	pop 017,010
	popj 17,

	.globl	dsh_int_discard_v31
dsh_int_discard_v31:
	popj 17,

%LLC1:
	.word	0136103000000
	.globl	dsh_int_input_v31
dsh_int_input_v31:
	movei 1,dsh_transient_v43
	pushj 17,dsh_line_clear
%L26:
	movei 1,0
	pushj 17,dsys_readchar
	camn 1,[-2]
	jrst %L26
	seto 3,
	jumpl 1,%L21
	cain 1,015
	jrst %L32
	caie 1,012
	jrst %L31
%L32:
	movei 1,1
	pushj 17,u_crlf
	movei 3,0
	jrst %L21
%L31:
	caie 1,3
	jrst %L33
	movei 1,dsh_transient_v43
	pushj 17,dsh_line_clear
	movei 1,1
	move 2,[POINT 9,%LLC1,8]
	pushj 17,u_puts
	movei 1,1
	pushj 17,u_crlf
	movei 3,1
	jrst %L21
%L33:
	caie 1,4
	jrst %L44
	seto 3,
	skipn dsh_transient_v43
	jrst %L21
	movei 1,1
	movei 2,7
	pushj 17,u_putc
	jrst %L26
%L44:
	pushj 17,dsh_basic_key
	jrst %L26
%L21:
	move 1,3
	popj 17,

dsh_s6_literal:
	push 017,010
	push 017,011
	push 017,012
	move 012,1
	move 010,2
	pushj 17,dsh_s6_clear
	movei 011,0
	jrst %L47
%L61:
	move 2,7
	add 6,010
	move 4,010
	hrr 4,6
	jumpe 7,%L60
	hllz 3,4
%L59:
	ibp 3
	sojn 2,%L59	; decrement_and_branch_until_zero
	add 4,3
	hll 4,3
%L60:
	ldb 2,4
	move 1,012
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L46
	addi 011,1
%L47:
	move 1,011
	andi 1,3
	move 7,1
	move 6,011
	ash 6,-2	; ashrsi3_pointer
	move 4,010
	add 4,6
	move 2,010
	hrr 2,4
	jumpe 1,%L53
	hllz 3,2
%L52:
	ibp 3
	sojn 1,%L52	; decrement_and_branch_until_zero
	move 4,2
	add 4,3
	hll 4,3
	move 2,4
%L53:
	ldb 2,2
	jumpn 2,%L61
	movei 4,0
%L46:
	move 1,4
	pop 017,012
	pop 017,011
	pop 017,010
	popj 17,

%LLC2:
	.word	0120123062000
%LLC3:
	.word	0120123061000
%LLC4:
	.word	076040000000
%LLC5:
	.word	043040000000
	.globl	dsh_int_prompt_v31
dsh_int_prompt_v31:
	add 017,[017,,017]
	movem 010,0777762(017)
	movem 011,0777763(017)
	movem 012,0777764(017)
	move 011,1
	move 012,2
	movei 010,0777765(017)
	move 2,[POINT 9,%LLC2,8]
	jumpn 012,%L77
	move 2,[POINT 9,%LLC3,8]
%L77:
	move 1,010
	pushj 17,dsh_s6_literal
	jumpn 1,%L63
	move 1,011
	move 2,010
	pushj 17,dsh_var_get
	move 2,1
	jumpe 1,%L63
	move 1,011
	move 3,010
	pushj 17,dsh_expand_prompt
	jumpn 1,%L63
	movei 1,1
	move 2,010
	pushj 17,dsh_s6_put
	jrst %L62
%L63:
	move 2,[POINT 9,%LLC4,8]
	jumpn 012,%L110
	move 2,[POINT 9,%LLC5,8]
%L110:
	movei 1,1
	pushj 17,u_puts
%L62:
	move 010,0777762(017)
	move 011,0777763(017)
	move 012,0777764(017)
	sub 017,[017,,017]
	popj 17,

%LLC6:
	.word	0104123110072
	.word	040120122117
	.word	0106111114105
	.word	072040000000
dsh_login_profile:
	add 017,[034,,034]
	movem 010,0777745(017)
	movem 011,0777746(017)
	movem 012,0777747(017)
	move 012,1
	move 010,2
	movei 011,0777757(017)
	move 1,2
	move 2,011
	movei 3,022
	pushj 17,dsh_s6_pack
	movei 4,2
	jumpn 1,%L117
	move 1,011
	movei 2,0777750(017)
	pushj 17,dsys_stat
	movei 4,0
	jumpn 1,%L117
	move 1,012
	move 2,010
	pushj 17,dsh_execute_file
	move 011,1
	movei 4,0
	jumpe 1,%L117
	movei 1,2
	move 2,[POINT 9,%LLC6,8]
	pushj 17,u_puts
	movei 1,2
	move 2,010
	pushj 17,dsh_s6_put
	movei 1,2
	pushj 17,u_crlf
	move 4,011
%L117:
	move 1,4
	move 010,0777745(017)
	move 011,0777746(017)
	move 012,0777747(017)
	sub 017,[034,,034]
	popj 17,

%LLC7:
	.word	057103117116
	.word	0106111107057
	.word	0104123110056
	.word	0120122117106
	.word	0111114105000
%LLC8:
	.word	0110117115105
	.word	0
%LLC9:
	.word	057056104123
	.word	0110056120122
	.word	0117106111114
	.word	0105000000000
dsh_login_profiles:
	add 017,[034,,034]
	movei 0,0777745(017)
	hrli 0,010
	blt 0,0777750(017)
	move 011,1
	movei 012,0
	movei 013,0777751(017)
	move 1,013
	move 2,[POINT 9,%LLC7,8]
	pushj 17,dsh_s6_literal
	jumpn 1,%L134
	move 1,011
	move 2,013
	pushj 17,dsh_login_profile
	move 012,1
%L134:
	movei 010,0777765(017)
	move 1,010
	move 2,[POINT 9,%LLC8,8]
	pushj 17,dsh_s6_literal
	jumpn 1,%L156
	move 1,011
	move 2,010
	pushj 17,dsh_var_get
	move 2,1
	jumpe 1,%L156
	skipn (1)
	jrst %L156
	move 1,013
	pushj 17,dsh_s6_copy
	movei 010,0
	jumpe 1,%L171
	jrst %L156
%L187:
	move 2,7
	add 6,[POINT 9,%LLC9,8]
	move 4,[POINT 9,%LLC9,8]
	hrr 4,6
	jumpe 7,%L186
	hllz 3,4
%L185:
	ibp 3
	sojn 2,%L185	; decrement_and_branch_until_zero
	add 4,3
	hll 4,3
%L186:
	ldb 2,4
	move 1,013
	pushj 17,dsh_s6_append
	jumpn 1,%L156
	addi 010,1
%L171:
	move 2,010
	andi 2,3
	move 7,2
	move 6,010
	ash 6,-2	; ashrsi3_pointer
	move 4,6
	add 4,[POINT 9,%LLC9,8]
	move 1,[POINT 9,%LLC9,8]
	hrr 1,4
	jumpe 2,%L177
	hllz 3,1
%L176:
	ibp 3
	sojn 2,%L176	; decrement_and_branch_until_zero
	move 4,1
	add 4,3
	hll 4,3
	move 1,4
%L177:
	ldb 1,1
	jumpn 1,%L187
	move 1,011
	movei 2,0777751(017)
	pushj 17,dsh_login_profile
	jumpe 1,%L156
	jumpn 012,%L194
	move 012,1
%L156:
	jumpe 012,%L133
%L194:
	movem 012,0132(011)
%L133:
	movei 0,010
	hrli 0,0777745(017)
	blt 0,013
	sub 017,[034,,034]
	popj 17,

	.globl	dsh_int_enter_v31
dsh_int_enter_v31:
	movei 1,027
	movei 2,0
	pushj 17,dsys_procctl
	skipe 1
	movei 1,1
	popj 17,

%LLC10:
	.word	0104123110040
	.word	0126061000000
	.globl	dsh_int_begin_v31
dsh_int_begin_v31:
	push 017,010
	move 010,3
	jumpe 2,%L197
	pushj 17,dsh_login_profiles
%L197:
	jumpe 010,%L196
	movei 1,1
	move 2,[POINT 9,%LLC10,8]
	pushj 17,u_puts
	movei 1,1
	pop 017,010
	jrst u_crlf
%L196:
	pop 017,010
	popj 17,

	.globl	dsh_interactive_entry_v31
dsh_interactive_entry_v31:
	hrrz 3,1
	movei 1,0
	jumpe 3,%L205
	move 4,(3)
	cain 4,2
	jrst %L210
	caile 4,2
	jrst %L214
	cain 4,1
	jrst %L209
	jrst %L212
%L214:
	cain 4,3
	jrst %L211
	jrst %L212
%L209:
	move 1,1(3)
	move 2,2(3)
	pushj 17,dsh_int_prompt_v31
	jrst %L215
%L210:
	move 1,1(3)
	jrst dsh_int_input_v31
%L211:
	move 1,1(3)
	move 2,2(3)
	move 3,3(3)
	pushj 17,dsh_int_begin_v31
%L215:
	movei 1,0
	jrst %L205
%L212:
	movei 1,2
%L205:
	popj 17,


	.entry dsh_interactive_entry_v31
