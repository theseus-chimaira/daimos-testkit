	.abi native71
	.text
dsh_operator:
	subi 1,041
	jumpl 1,%L10
	caile 1,035
	jrst %L10
	jrst @%L11(1)
%L11:
	.word	.5
	.word	.10
	.word	.10
	.word	.10
	.word	.10
	.word	.4
	.word	.10
	.word	.8
	.word	.9
	.word	.10
	.word	.10
	.word	.10
	.word	.10
	.word	.10
	.word	.10
	.word	.10
	.word	.10
	.word	.10
	.word	.10
	.word	.10
	.word	.10
	.word	.10
	.word	.10
	.word	.10
	.word	.10
	.word	.10
	.word	.3
	.word	.6
	.word	.10
	.word	.7
%L3:
	movei 1,2
	jrst %L1
%L4:
	movei 1,3
	jrst %L1
%L5:
	movei 1,4
	jrst %L1
%L6:
	movei 1,5
	jrst %L1
%L7:
	movei 1,6
	jrst %L1
%L8:
	movei 1,010
	jrst %L1
%L9:
	movei 1,011
	jrst %L1
%L10:
	movei 1,0
%L1:
	popj 17,

dsh_add_word:
	add 017,[032,,032]
	movem 016,0777747(017)
	movei 0,0777750(017)
	hrli 0,010
	blt 0,0777755(017)
	move 015,1
	movem 2,0777777(017)
	movem 3,(017)
	move 016,4
	movei 012,0777756(017)
	move 1,012
	pushj 17,dsh_token_clear
	movei 6,1
	movem 6,(012)
	move 6,0777777(017)
	move 011,(6)
	jrst %L14
%L48:
	cain 010,047
	jrst %L18
	caie 010,042
	jrst %L17
%L18:
	move 014,010
	movei 6,020
	iorm 6,(012)
	aoja 011,%L19
%L34:
	movei 6,047
	came 014,6
	tdza 013,013
	movei 013,1
	addi 011,1
	caie 014,042
	jrst %L23
	caie 010,0134
	jrst %L23
	move 1,015
	move 2,011
	pushj 17,dsh_line_get
	cain 1,042
	jrst %L25
	cain 1,0134
	jrst %L25
	caie 1,044
	jrst %L24
%L25:
	move 010,1
	addi 011,1
%L24:
	movei 013,1
%L23:
	move 1,012
	addi 1,017
	move 2,1(012)
	pushj 17,dsh_mask_set
	jumpe 013,%L28
	move 1,012
	addi 1,015
	move 2,1(012)
	pushj 17,dsh_mask_set
%L28:
	move 1,012
	addi 1,1
	move 2,010
	pushj 17,dsh_s6_append
	jumpn 1,%L12
%L19:
	move 1,015
	move 2,011
	pushj 17,dsh_line_get
	move 010,1
	jumpe 1,%L20
	came 1,014
	jrst %L34
	jrst %L35
%L20:
	hrroi 1,0777775
	came 010,014
	jrst %L12
%L35:
	aoja 011,%L14
%L17:
	caie 010,0134
	jrst %L36
	movei 6,020
	iorm 6,(012)
	addi 011,1
	move 1,015
	move 2,011
	pushj 17,dsh_line_get
	move 010,1
	jumpe 1,%L61
	addi 011,1
	move 1,012
	addi 1,015
	move 2,1(012)
	pushj 17,dsh_mask_set
	move 1,012
	addi 1,017
	move 2,1(012)
	pushj 17,dsh_mask_set
	jrst %L42
%L36:
	cain 010,040
	jrst %L15
	pushj 17,dsh_operator
	jumpn 1,%L15
	addi 011,1
%L42:
	move 1,012
	addi 1,1
	move 2,010
	pushj 17,dsh_s6_append
	jumpn 1,%L12
%L14:
	move 1,015
	move 2,011
	pushj 17,dsh_line_get
	move 010,1
	jumpn 1,%L48
%L15:
	skipe 3,1(012)
	jrst %L49
	move 4,(012)
	andi 4,020
	hrroi 1,0777775
	jumpe 4,%L12
%L49:
	move 4,(012)
	andi 4,020
	jumpe 4,%L50
	jumpe 3,%L50
	move 4,017(012)
	ior 4,020(012)
	jumpn 4,%L50
	movsi 6,0400000
	movem 6,017(012)
%L50:
	move 6,0777777(017)
	movem 011,(6)
	movei 2,0
	skipn (017)
	jrst %L57
	move 2,(017)
	add 2,(016)
	jrst %L57
%L61:
	hrroi 1,0777775
	jrst %L12
%L57:
	move 1,012
	pushj 17,dsh_record_pack
	addm 1,(016)
	movei 1,0
%L12:
	move 016,0777747(017)
	movei 0,010
	hrli 0,0777750(017)
	blt 0,015
	sub 017,[032,,032]
	popj 17,

	.globl	dsh_ovl_lex_v63
dsh_ovl_lex_v63:
	add 017,[012,,012]
	movem 016,0777767(017)
	movei 0,0777770(017)
	hrli 0,010
	blt 0,0777775(017)
	move 013,1
	movem 2,0777777(017)
	move 012,3
	move 014,4
	move 016,0777765(017)
	move 015,0777764(017)
	jumpe 1,%L65
	jumpe 3,%L65
	jumpn 015,%L64
%L65:
	seto 1,
	jrst %L63
%L64:
	setzm (3)
	setzm (015)
	jumpe 4,%L66
	setom (4)
%L66:
	setzm 0777776(017)
	jrst %L67
%L83:
	caie 010,040
	jrst %L70
	aos 0777776(017)
	jrst %L67
%L70:
	cain 010,043
	jrst %L68
	move 3,(012)
	tlc 3,0400000
	move 4,0777777(017)
	tlc 4,0400000
	caml 3,4
	jrst %L85
	pushj 17,dsh_operator
	move 011,1
	caie 010,044
	jrst %L74
	move 2,0777776(017)
	addi 2,1
	move 1,013
	pushj 17,dsh_line_get
	caie 1,050
	jrst %L74
	movei 011,012
	jrst %L86
%L74:
	caie 011,6
	jrst %L75
	move 2,0777776(017)
	addi 2,1
	move 1,013
	pushj 17,dsh_line_get
	caie 1,076
	jrst %L75
	movei 011,7
%L86:
	aos 0777776(017)
%L75:
	jumpe 011,%L77
	jumpe 016,%L78
	move 4,016
	add 4,(015)
	hrlzm 011,(4)
%L78:
	aos (015)
	aos 0777776(017)
	jrst %L80
%L77:
	move 1,013
	movei 2,0777776(017)
	move 3,016
	move 4,015
	pushj 17,dsh_add_word
	jumpn 1,%L73
%L80:
	aos (012)
%L67:
	movei 6,0777776(017)
	movem 6,(017)
	move 2,(6)
	move 1,013
	pushj 17,dsh_line_get
	move 010,1
	jumpn 1,%L83
%L68:
	movei 1,0
	jrst %L63
%L85:
	hrroi 1,0777773
%L73:
	jumpe 014,%L63
	move 6,(017)
	move 6,(6)
	movem 6,(014)
%L63:
	move 016,0777767(017)
	movei 0,010
	hrli 0,0777770(017)
	blt 0,015
	sub 017,[012,,012]
	popj 17,

dsh_at_stop:
	push 017,010
	move 4,1
	move 010,2
	movei 1,1
	skipn 2(4)
	jrst %L87
	movei 1,0
	jumpe 2,%L87
	move 3,(4)
	trnn 2,1
	jrst %L90
	ldb 4,[POINT 4,(3),17]
	movei 1,1
	cain 4,011
	jrst %L87
%L90:
	move 1,3
	pushj 17,dsh_record_kw
	movei 3,0
	jumpe 1,%L91
	movn 4,1
	lsh 010,0(4)
	trne 010,1
	movei 3,1
%L91:
	move 1,3
%L87:
	pop 017,010
	popj 17,

pf_reserve:
	move 6,011(1)
	caml 6,010(1)
	jrst %L94
	move 4,5(1)
	add 4,6(1)
	camge 4,4(1)
	jrst %L93
%L94:
	hrroi 1,0777773
	jrst %L92
%L93:
	aos 011(1)
	aos 6(1)
	movei 1,0
%L92:
	popj 17,

pf_finish:
	move 6,5(1)
	movem 6,@0777777(017)
	move 6,5(1)
	move 7,3(1)
	add 7,6
	sub 6,2
	addi 6,1
	lsh 6,5
	ior 4,6
	lsh 3,017
	ior 4,3
	movem 4,(7)
	aos 5(1)
	sos 6(1)
	popj 17,

dsh_link_node:
	add 017,[6,,6]
	movei 0,0777773(017)
	hrli 0,010
	blt 0,0777777(017)
	move 012,1
	move 014,2
	move 013,4
	move 2,3(1)
	add 2,3
	ldb 4,[POINT 10,(2),30]
	move 011,3
	sub 011,4
	addi 011,1
	ldb 010,[POINT 5,(2),20]
	addi 010,1
	pushj 17,pf_reserve
	move 4,1
	jumpn 1,%L97
	cain 013,0177777
	jrst %L100
	move 4,3(012)
	add 4,013
	ldb 4,[POINT 5,(4),20]
	add 010,4
%L100:
	move 6,0777771(017)
	movem 6,(017)
	move 1,012
	move 2,011
	move 3,010
	move 4,014
	pushj 17,pf_finish
	movei 4,0
%L97:
	move 1,4
	movei 0,010
	hrli 0,0777773(017)
	blt 0,014
	sub 017,[6,,6]
	popj 17,

pf_next:
	push 017,010
	push 017,011
	move 010,1
	move 011,(1)
	move 1,011
	pushj 17,dsh_record_words
	addm 1,(010)
	sos 2(010)
	move 1,011
	pop 017,011
	pop 017,010
	popj 17,

dsh_accept_word:
	push 017,010
	push 017,011
	move 010,1
	move 011,2
	skipn 2(1)
	jrst %L105
	move 1,(1)
	pushj 17,dsh_record_kw
	came 1,011
	jrst %L105
	move 1,010
	pushj 17,pf_next
	movei 1,1
	jrst %L104
%L105:
	movei 1,0
%L104:
	pop 017,011
	pop 017,010
	popj 17,

dsh_expect_word:
	pushj 17,dsh_accept_word
	movei 4,0
	jumpn 1,%L106
	hrroi 4,0777772
%L106:
	move 1,4
	popj 17,

dsh_expect_token:
	skipn 2(1)
	jrst %L110
	ldb 4,[POINT 4,@(1),17]
	camn 4,2
	jrst %L109
%L110:
	hrroi 1,0777772
	jrst %L108
%L109:
	pushj 17,pf_next
	movei 1,0
%L108:
	popj 17,

pf_record:
	push 017,010
	push 017,011
	push 017,012
	move 010,1
	move 011,2
	move 1,2
	pushj 17,dsh_record_words
	move 012,1
	move 4,4(010)
	sub 4,5(010)
	sub 4,6(010)
	hrroi 1,0777773
	camle 012,4
	jrst %L111
	move 2,3(010)
	add 2,5(010)
	move 1,011
	pushj 17,dsh_record_copy
	addm 012,5(010)
	movei 1,0
%L111:
	pop 017,012
	pop 017,011
	pop 017,010
	popj 17,

dsh_take_arg:
	push 017,010
	push 017,011
	move 010,1
	move 011,2
	pushj 17,pf_next
	move 2,1
	move 1,010
	pushj 17,pf_record
	jumpn 1,%L116
	movsi 6,4
	addm 6,(011)
	aos 7(010)
%L116:
	pop 017,011
	pop 017,010
	popj 17,

dsh_parse_simple:
	add 017,[030,,030]
	movem 016,0777751(017)
	movei 0,0777752(017)
	hrli 0,010
	blt 0,0777757(017)
	setzb 014,015
	move 011,1
	movem 2,0777775(017)
	movem 3,0777776(017)
	move 6,5(1)
	movem 6,0777777(017)
	movei 6,1
	movem 6,0777774(017)
	movei 013,0777774(017)
	move 016,1(1)
	pushj 17,pf_reserve
	move 3,1
	jumpn 1,%L117
	jrst %L120
%L167:
	move 1,(011)
	ldb 012,[POINT 4,(1),17]
	cail 012,5
	cail 012,010
	jrst %L125
	move 1,011
	pushj 17,pf_next
	skipn 2(011)
	jrst %L152
	ldb 4,[POINT 4,@(011),17]
	caie 4,1
	jrst %L152
	movei 6,5
	camn 012,6
	tdza 010,010
	movei 010,1
	move 1,011
	pushj 17,pf_next
	move 2,010
	lsh 2,4
	add 2,016
	pushj 17,dsh_record_copy
	move 4,(013)
	move 3,4
	tlo 3,0200
	jumpe 010,%L131
	move 3,4
	tlo 3,0400
%L131:
	movem 3,(013)
	caie 012,7
	jrst %L120
	movsi 6,01000
	iorm 6,(013)
	jrst %L120
%L125:
	caie 012,012
	jrst %L133
	move 3,(013)
	move 4,3
	lsh 4,-031
	trne 4,010
	jrst %L152
	move 010,3
	lsh 010,-024
	andi 010,037
	cail 010,0
	cail 010,030
	jrst %L152
	movei 1,0777760(017)
	pushj 17,dsh_s6_clear
	lsh 010,035
	tlo 010,02000
	iorm 010,(013)
	move 1,011
	pushj 17,pf_next
	movei 012,0
	skipn 2(011)
	jrst %L139
	move 010,(011)
	ldb 4,[POINT 4,(010),17]
	cain 4,011
	jrst %L139
%L150:
	ldb 4,[POINT 4,(010),17]
	caie 4,1
	jrst %L152
	move 4,(010)
	and 4,[020000000]
	jumpn 4,%L152
	addi 012,1
	cain 012,1
	jrst %L144
	movei 1,0777760(017)
	movei 2,040
	pushj 17,dsh_s6_append
	jumpn 1,%L181
%L144:
	movei 1,0777760(017)
	move 2,010
	pushj 17,dsh_s6_append_record
	jumpn 1,%L181
	move 1,011
	pushj 17,pf_next
	skipn 2(011)
	jrst %L139
	move 010,(011)
	ldb 4,[POINT 4,(010),17]
	caie 4,011
	jrst %L150
%L139:
	jumpe 012,%L152
	skipe 2(011)
	jrst %L151
%L152:
	hrroi 3,0777772
	jrst %L117
%L151:
	move 1,011
	pushj 17,pf_next
	move 010,0777760(017)
	addi 010,5
	move 015,010
	move 014,010
	lsh 014,-43
	tlz 015,0400000
	divi 014,6
	move 010,014
	addi 010,1
	move 4,4(011)
	sub 4,5(011)
	sub 4,6(011)
	camle 010,4
	jrst %L181
	move 2,3(011)
	add 2,5(011)
	movei 1,0777760(017)
	move 3,010
	pushj 17,dsh_s6_pack
	move 4,3(011)
	add 4,5(011)
	movsi 6,1
	iorm 6,(4)
	addm 010,5(011)
	movsi 6,4
	addm 6,(013)
	aos 7(011)
	jrst %L120
%L133:
	caie 012,1
	jrst %L121
	pushj 17,dsh_record_kw
	cain 1,014
	jrst %L121
	cain 1,021
	jrst %L121
	ldb 4,[POINT 5,(013),15]
	cail 4,0
	cail 4,030
	jrst %L181
	move 1,011
	move 2,013
	pushj 17,dsh_take_arg
	jumpn 1,%L181
%L120:
	move 1,011
	move 2,0777775(017)
	pushj 17,dsh_at_stop
	jumpe 1,%L167
%L121:
	move 2,(013)
	ldb 4,[POINT 5,(013),15]
	hrroi 3,0777772
	jumpe 4,%L117
	move 4,2
	lsh 4,-031
	trnn 4,1
	jrst %L171
	move 1,011
	move 2,016
	pushj 17,pf_record
	jumpn 1,%L181
%L171:
	move 4,(013)
	lsh 4,-031
	trnn 4,2
	jrst %L169
	addi 016,020
	move 1,011
	move 2,016
	pushj 17,pf_record
	jumpe 1,%L169
%L181:
	hrroi 3,0777773
	jrst %L117
%L169:
	move 6,0777776(017)
	movem 6,(017)
	move 1,011
	move 2,0777777(017)
	movei 3,1
	move 4,(013)
	pushj 17,pf_finish
	movei 3,0
%L117:
	move 1,3
	move 016,0777751(017)
	movei 0,010
	hrli 0,0777752(017)
	blt 0,015
	sub 017,[030,,030]
	popj 17,

dsh_parse_if:
	add 017,[010,,010]
	movei 0,0777771(017)
	hrli 0,010
	blt 0,0777774(017)
	move 010,1
	move 012,2
	move 013,5(1)
	move 011,011(1)
	pushj 17,pf_next
	move 1,010
	movsi 2,1
	movei 3,0777775(017)
	pushj 17,dsh_parse_list
	move 4,1
	jumpn 1,%L182
	move 1,010
	movei 2,022
	pushj 17,dsh_expect_word
	move 4,1
	jumpn 1,%L182
	move 1,010
	movei 2,040400
	movei 3,0777776(017)
	pushj 17,dsh_parse_list
	move 4,1
	jumpn 1,%L182
	movei 6,0177777
	movem 6,0777777(017)
	move 1,010
	movei 2,016
	pushj 17,dsh_accept_word
	jumpe 1,%L190
	move 1,010
	movei 2,0400
	movei 3,0777777(017)
	pushj 17,dsh_parse_list
	move 4,1
	jumpn 1,%L182
%L190:
	move 1,010
	movei 2,010
	pushj 17,dsh_expect_word
	move 4,1
	jumpn 1,%L182
	move 1,010
	pushj 17,pf_reserve
	move 4,1
	jumpn 1,%L182
	move 3,011(010)
	sub 3,011
	move 6,[0200000007]
	movei 4,0777777(017)
	move 4,(4)
	cain 4,0177777
	movei 6,7
	movem 012,(017)
	move 1,010
	move 2,013
	move 4,6
	pushj 17,pf_finish
	movei 4,0
%L182:
	move 1,4
	movei 0,010
	hrli 0,0777771(017)
	blt 0,013
	sub 017,[010,,010]
	popj 17,

dsh_parse_do_body:
	push 017,010
	push 017,011
	move 011,1
	move 010,2
	movei 2,015
	pushj 17,dsh_expect_word
	jumpn 1,%L200
	move 1,011
	movei 2,01000
	move 3,010
	pushj 17,dsh_parse_list
	jumpn 1,%L200
	move 1,011
	movei 2,011
	pushj 17,dsh_expect_word
%L200:
	pop 017,011
	pop 017,010
	popj 17,

pf_named_first:
	push 017,010
	push 017,011
	move 010,1
	move 011,2
	pushj 17,pf_next
	skipn 2(010)
	jrst %L203
	ldb 4,[POINT 4,@(010),17]
	cain 4,1
	jrst %L202
%L203:
	hrroi 4,0777772
	jrst %L201
%L202:
	move 1,010
	pushj 17,pf_reserve
	move 4,1
	jumpn 1,%L201
	move 1,010
	move 2,011
	pop 017,011
	pop 017,010
	jrst dsh_take_arg
%L201:
	move 1,4
	pop 017,011
	pop 017,010
	popj 17,

pf_args_to_do:
	push 017,010
	push 017,011
	push 017,012
	move 010,1
	move 011,2
	move 012,3
	jrst %L206
%L213:
	ldb 4,[POINT 4,@(010),17]
	hrroi 3,0777772
	caie 4,1
	jrst %L205
	ldb 4,[POINT 5,(011),15]
	move 3,012
	cail 4,0
	cail 4,030
	jrst %L205
	move 1,010
	move 2,011
	pushj 17,dsh_take_arg
	hrroi 3,0777773
	jumpn 1,%L205
%L206:
	skipn 2(010)
	jrst %L207
	move 1,(010)
	pushj 17,dsh_record_kw
	caie 1,015
	jrst %L213
%L207:
	movei 3,0
%L205:
	move 1,3
	pop 017,012
	pop 017,011
	pop 017,010
	popj 17,

dsh_parse_named:
	add 017,[010,,010]
	movei 0,0777771(017)
	hrli 0,010
	blt 0,0777775(017)
	move 010,1
	move 013,2
	move 011,3
	move 014,5(1)
	move 012,011(1)
	movem 3,0777776(017)
	movei 2,0777776(017)
	pushj 17,pf_named_first
	move 4,1
	jumpn 1,%L214
	caie 011,010
	jrst %L217
	move 1,010
	movei 2,017
	pushj 17,dsh_expect_word
	move 4,1
	jumpn 1,%L214
	move 1,010
	movei 2,0777776(017)
	hrroi 3,0777773
	pushj 17,pf_args_to_do
	move 4,1
	jumpn 1,%L214
%L217:
	move 1,010
	movei 2,0777777(017)
	pushj 17,dsh_parse_do_body
	move 4,1
	jumpn 1,%L214
	move 3,011(010)
	sub 3,012
	movem 013,(017)
	move 1,010
	move 2,014
	movei 4,0777776(017)
	move 4,(4)
	pushj 17,pf_finish
	movei 4,0
%L214:
	move 1,4
	movei 0,010
	hrli 0,0777771(017)
	blt 0,014
	sub 017,[010,,010]
	popj 17,

dsh_parse_loop:
	add 017,[6,,6]
	movem 010,0777773(017)
	movem 011,0777774(017)
	movem 012,0777775(017)
	move 010,1
	move 011,2
	move 012,3
	pushj 17,pf_next
	move 1,010
	movei 2,020000
	movei 3,0777776(017)
	pushj 17,dsh_parse_list
	move 4,1
	jumpn 1,%L223
	move 1,010
	movei 2,0777777(017)
	pushj 17,dsh_parse_do_body
	move 4,1
	jumpn 1,%L223
	movem 011,(017)
	move 1,010
	move 2,012
	movei 4,0777776(017)
	move 3,(4)
	movei 4,0777777(017)
	move 4,(4)
	pushj 17,dsh_link_node
	move 4,1
%L223:
	move 1,4
	move 010,0777773(017)
	move 011,0777774(017)
	move 012,0777775(017)
	sub 017,[6,,6]
	popj 17,

pf_arm:
	add 017,[011,,011]
	movei 0,0777770(017)
	hrli 0,010
	blt 0,0777774(017)
	move 010,1
	move 013,2
	move 014,5(1)
	move 012,011(1)
	movei 6,017
	movem 6,0777775(017)
	movei 2,023
	pushj 17,dsh_accept_word
	hrroi 3,0777772
	jumpe 1,%L230
	move 1,010
	pushj 17,pf_reserve
	move 3,1
	jumpn 1,%L230
	move 1,010
	movei 2,0777775(017)
	hrroi 3,0777772
	pushj 17,pf_args_to_do
	move 3,1
	jumpn 1,%L230
	movei 011,0777775(017)
	ldb 4,[POINT 5,(011),15]
	hrroi 3,0777772
	jumpe 4,%L230
	move 1,010
	movei 2,015
	pushj 17,dsh_expect_word
	move 3,1
	jumpn 1,%L230
	move 1,010
	move 2,[02002000]
	movei 3,0777776(017)
	pushj 17,dsh_parse_list
	move 3,1
	jumpn 1,%L230
	skipn 2(010)
	jrst %L241
	move 1,(010)
	pushj 17,dsh_record_kw
	cain 1,012
	jrst %L241
	move 1,010
	movei 2,0777777(017)
	pushj 17,pf_arm
	move 3,1
	jumpn 1,%L230
	movsi 6,0200
	iorm 6,(011)
%L241:
	move 3,011(010)
	sub 3,012
	movem 013,(017)
	move 1,010
	move 2,014
	movei 4,0777775(017)
	move 4,(4)
	pushj 17,pf_finish
	movei 3,0
%L230:
	move 1,3
	movei 0,010
	hrli 0,0777770(017)
	blt 0,014
	sub 017,[011,,011]
	popj 17,

dsh_parse_case:
	add 017,[7,,7]
	movei 0,0777772(017)
	hrli 0,010
	blt 0,0777775(017)
	move 010,1
	move 012,2
	move 013,5(1)
	move 011,011(1)
	movei 6,016
	movem 6,0777776(017)
	movei 2,0777776(017)
	pushj 17,pf_named_first
	move 4,1
	jumpn 1,%L247
	move 1,010
	movei 2,017
	pushj 17,dsh_expect_word
	move 4,1
	jumpn 1,%L247
	skipn 2(010)
	jrst %L253
	move 1,(010)
	pushj 17,dsh_record_kw
	caie 1,012
	jrst %L252
%L253:
	hrroi 4,0777772
	jrst %L247
%L252:
	move 1,010
	movei 2,0777777(017)
	pushj 17,pf_arm
	move 4,1
	jumpn 1,%L247
	move 1,010
	movei 2,012
	pushj 17,dsh_expect_word
	move 4,1
	jumpn 1,%L247
	move 3,011(010)
	sub 3,011
	movem 012,(017)
	move 1,010
	move 2,013
	movei 4,0777776(017)
	move 4,(4)
	pushj 17,pf_finish
	movei 4,0
%L247:
	move 1,4
	movei 0,010
	hrli 0,0777772(017)
	blt 0,013
	sub 017,[7,,7]
	popj 17,

dsh_parse_group:
	add 017,[4,,4]
	movem 010,0777775(017)
	movem 011,0777776(017)
	move 010,1
	move 011,2
	pushj 17,pf_next
	move 1,010
	movei 2,04000
	movei 3,0777777(017)
	pushj 17,dsh_parse_list
	move 4,1
	jumpn 1,%L258
	move 1,010
	movei 2,013
	pushj 17,dsh_expect_word
	move 4,1
	jumpn 1,%L258
	movem 011,(017)
	move 1,010
	movei 2,020
	movei 4,0777777(017)
	move 3,(4)
	movei 4,0177777
	pushj 17,dsh_link_node
	move 4,1
%L258:
	move 1,4
	move 010,0777775(017)
	move 011,0777776(017)
	sub 017,[4,,4]
	popj 17,

dsh_parse_paren_group:
	push 017,010
	push 017,011
	move 011,1
	move 010,2
	pushj 17,pf_next
	move 1,011
	movei 2,1
	move 3,010
	pushj 17,dsh_parse_list
	jumpn 1,%L265
	move 1,011
	movei 2,011
	pop 017,011
	pop 017,010
	jrst dsh_expect_token
%L265:
	pop 017,011
	pop 017,010
	popj 17,

dsh_parse_command:
	add 017,[4,,4]
	movei 0,0777775(017)
	hrli 0,010
	blt 0,(017)
	move 010,1
	move 013,2
	move 011,3
	pushj 17,dsh_at_stop
	jumpn 1,%L281
	move 012,(010)
	move 1,012
	pushj 17,dsh_record_kw
	sojl 1,%L270	; decrement_and_branch_until_zero
	caile 1,6
	jrst %L270
	jrst @%L279(1)
%L279:
	.word	.271
	.word	.272
	.word	.273
	.word	.274
	.word	.275
	.word	.276
	.word	.277
%L271:
	move 1,010
	move 2,011
	movei 0,010
	hrli 0,0777775(017)
	blt 0,013
	sub 017,[4,,4]
	jrst dsh_parse_if
%L272:
	move 1,010
	move 2,011
	movei 3,010
	jrst %L283
%L273:
	move 1,010
	move 2,011
	movei 3,011
	jrst %L282
%L274:
	move 1,010
	move 2,011
	movei 3,012
%L282:
	movei 0,010
	hrli 0,0777775(017)
	blt 0,013
	sub 017,[4,,4]
	jrst dsh_parse_loop
%L275:
	move 1,010
	move 2,011
	movei 3,015
%L283:
	movei 0,010
	hrli 0,0777775(017)
	blt 0,013
	sub 017,[4,,4]
	jrst dsh_parse_named
%L276:
	move 1,010
	move 2,011
	movei 0,010
	hrli 0,0777775(017)
	blt 0,013
	sub 017,[4,,4]
	jrst dsh_parse_case
%L277:
	move 1,010
	move 2,011
	movei 0,010
	hrli 0,0777775(017)
	blt 0,013
	sub 017,[4,,4]
	jrst dsh_parse_group
%L270:
	ldb 4,[POINT 4,(012),17]
	caie 4,010
	jrst %L280
	move 1,010
	move 2,011
	movei 0,010
	hrli 0,0777775(017)
	blt 0,013
	sub 017,[4,,4]
	jrst dsh_parse_paren_group
%L280:
	move 1,010
	move 2,013
	move 3,011
	movei 0,010
	hrli 0,0777775(017)
	blt 0,013
	sub 017,[4,,4]
	jrst dsh_parse_simple
%L281:
	hrroi 1,0777772
	movei 0,010
	hrli 0,0777775(017)
	blt 0,013
	sub 017,[4,,4]
	popj 17,

dsh_parse_andor:
	add 017,[011,,011]
	movei 0,0777770(017)
	hrli 0,010
	blt 0,0777774(017)
	move 010,1
	move 012,2
	move 014,3
	setzb 011,0777777(017)
%L285:
	move 1,010
	movei 2,020
	pushj 17,dsh_accept_word
	move 013,1
	move 1,010
	move 2,012
	movei 3,0777775(017)
	pushj 17,dsh_parse_command
	move 4,1
	jumpn 1,%L284
	skipn 2(010)
	jrst %L292
	ldb 4,[POINT 4,@(010),17]
	caie 4,4
	jrst %L292
%L300:
	move 1,010
	pushj 17,pf_next
	move 1,010
	move 2,012
	movei 3,0777776(017)
	pushj 17,dsh_parse_command
	move 4,1
	jumpn 1,%L284
	movei 4,0777775(017)
	movem 4,(017)
	move 1,010
	movei 2,5
	move 3,(4)
	movei 4,0777776(017)
	move 4,(4)
	pushj 17,dsh_link_node
	move 4,1
	jumpn 1,%L284
	skipn 2(010)
	jrst %L292
	ldb 4,[POINT 4,@(010),17]
	cain 4,4
	jrst %L300
%L292:
	jumpe 013,%L301
	movei 4,0777775(017)
	movem 4,(017)
	move 1,010
	movei 2,6
	move 3,(4)
	movei 4,0177777
	pushj 17,dsh_link_node
	move 4,1
	jumpn 1,%L284
%L301:
	jumpn 011,%L304
	movei 4,0777775(017)
	move 4,(4)
	movem 4,0777777(017)
	jrst %L305
%L304:
	movei 4,0777777(017)
	movem 4,(017)
	move 1,010
	move 2,011
	move 3,(4)
	movei 4,0777775(017)
	move 4,(4)
	pushj 17,dsh_link_node
	move 4,1
	jumpn 1,%L284
%L305:
	move 1,010
	move 2,012
	pushj 17,dsh_at_stop
	jumpn 1,%L286
	move 1,(010)
	pushj 17,dsh_record_kw
	move 011,1
	caie 1,014
	jrst %L311
	movei 011,3
	jrst %L312
%L311:
	caie 1,021
	jrst %L286
	movei 011,4
%L312:
	move 1,010
	pushj 17,pf_next
	jrst %L285
%L286:
	movei 4,0777777(017)
	move 4,(4)
	movem 4,(014)
	movei 4,0
%L284:
	move 1,4
	movei 0,010
	hrli 0,0777770(017)
	blt 0,014
	sub 017,[011,,011]
	popj 17,

pf_skip_separators:
	push 017,010
	move 010,1
	skipn 2(1)
	jrst %L316
	ldb 4,[POINT 4,@(1),17]
	cail 4,2
	cail 4,4
	jrst %L316
%L321:
	move 1,010
	pushj 17,pf_next
	skipn 2(010)
	jrst %L316
	ldb 4,[POINT 4,@(010),17]
	cail 4,2
	cail 4,4
	trna
	jrst %L321
%L316:
	pop 017,010
	popj 17,

dsh_parse_list:
	add 017,[010,,010]
	movei 0,0777771(017)
	hrli 0,010
	blt 0,0777775(017)
	move 011,1
	move 012,2
	move 014,3
	movei 6,0177777
	movem 6,0777777(017)
	pushj 17,pf_skip_separators
	move 1,011
	move 2,012
	pushj 17,dsh_at_stop
	hrroi 4,0777772
	jumpn 1,%L323
%L327:
	move 1,011
	move 2,012
	movei 3,0777776(017)
	pushj 17,dsh_parse_andor
	move 4,1
	jumpn 1,%L323
	movei 010,0
	skipe 2(011)
	ldb 010,[POINT 4,@(011),17]
	move 013,010
	subi 013,2
	cail 013,0
	cail 013,2
	jrst %L335
	move 1,011
	pushj 17,pf_next
	caie 010,3
	jrst %L339
	movei 4,0777776(017)
	movem 4,(017)
	move 1,011
	movei 2,013
	move 3,(4)
	movei 4,0177777
	pushj 17,dsh_link_node
	move 4,1
	jumpn 1,%L323
	jrst %L339
%L335:
	move 1,011
	move 2,012
	pushj 17,dsh_at_stop
	jumpe 1,%L328
%L339:
	move 3,0777777(017)
	caie 3,0177777
	jrst %L343
	movei 4,0777776(017)
	move 4,(4)
	movem 4,0777777(017)
	jrst %L344
%L343:
	movei 4,0777777(017)
	movem 4,(017)
	move 1,011
	movei 2,2
	movei 4,0777776(017)
	move 4,(4)
	pushj 17,dsh_link_node
	move 4,1
	jumpn 1,%L323
%L344:
	cail 013,0
	cail 013,2
	jrst %L328
	move 1,011
	pushj 17,pf_skip_separators
	move 1,011
	move 2,012
	pushj 17,dsh_at_stop
	jumpe 1,%L327
%L328:
	movei 4,0777777(017)
	move 4,(4)
	movem 4,(014)
	movei 4,0
%L323:
	move 1,4
	movei 0,010
	hrli 0,0777771(017)
	blt 0,014
	sub 017,[010,,010]
	popj 17,

	.globl	dsh_ovl_parse_v63
dsh_ovl_parse_v63:
	add 017,[021,,021]
	movei 0,0777760(017)
	hrli 0,010
	blt 0,0777765(017)
	move 7,0777756(017)
	move 012,0777755(017)
	move 013,0777754(017)
	move 014,0777753(017)
	move 015,0777752(017)
	move 6,0777750(017)
	jumpe 1,%L355
	jumpe 3,%L355
	jumpe 012,%L355
	jumpe 6,%L355
	jumpe 4,%L355
	cail 4,0
	cail 4,01021
	jrst %L355
	cail 7,0
	cail 7,021
	trna
	jrst %L354
%L355:
	seto 1,
	jrst %L353
%L354:
	movem 1,0777766(017)
	movem 6,0777767(017)
	movem 2,0777770(017)
	movem 3,0777771(017)
	movem 4,0777772(017)
	setzm 0777774(017)
	setzm 0777773(017)
	movem 7,0777776(017)
	setzm 0777775(017)
	setzm 0777777(017)
	jumpn 2,%L356
	movei 011,0777766(017)
	move 1,011
	pushj 17,pf_reserve
	move 010,1
	jumpn 1,%L367
	movem 012,(017)
	move 1,011
	movei 2,0
	movei 3,1
	movei 4,0
	pushj 17,pf_finish
	jrst %L360
%L356:
	movei 1,0777766(017)
	movei 2,0
	move 3,012
	pushj 17,dsh_parse_list
	move 010,1
%L360:
	jumpe 010,%L362
%L367:
	move 1,010
	jrst %L353
%L362:
	hrroi 1,0777772
	skipe 0777770(017)
	jrst %L353
	jumpe 013,%L364
	move 6,0777777(017)
	movem 6,(013)
%L364:
	jumpe 014,%L365
	move 6,0777775(017)
	movem 6,(014)
%L365:
	jumpe 015,%L366
	move 6,0777773(017)
	movem 6,(015)
%L366:
	movei 1,0
%L353:
	movei 0,010
	hrli 0,0777760(017)
	blt 0,015
	sub 017,[021,,021]
	popj 17,

	.globl	dsh_parse_entry_v8
dsh_parse_entry_v8:
	add 017,[7,,7]
	hrrz 4,1
	movei 1,0
	jumpe 4,%L368
	move 3,(4)
	caie 3,1
	jrst %L371
	move 6,5(4)
	movem 6,(017)
	move 6,6(4)
	movem 6,0777777(017)
	move 1,1(4)
	move 2,2(4)
	move 3,3(4)
	move 4,4(4)
	pushj 17,dsh_ovl_lex_v63
	jrst %L368
%L371:
	caie 3,2
	jrst %L372
	move 6,6(4)
	movem 6,(017)
	move 6,010(4)
	movem 6,0777777(017)
	move 6,011(4)
	movem 6,0777776(017)
	move 6,012(4)
	movem 6,0777775(017)
	move 6,7(4)
	movem 6,0777774(017)
	setzm 0777773(017)
	move 6,2(4)
	movem 6,0777772(017)
	move 1,1(4)
	move 2,3(4)
	move 3,4(4)
	move 4,5(4)
	pushj 17,dsh_ovl_parse_v63
	jrst %L368
%L372:
	seto 1,
%L368:
	sub 017,[7,,7]
	popj 17,


	.entry dsh_parse_entry_v8
