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

	.globl	dsh_parse_diag_clear
dsh_parse_diag_clear:
	jumpe 1,%L87
	setzm (1)
	setzm 1(1)
	setzm 2(1)
%L87:
	popj 17,

dsh_mark_error:
	jumpe 1,%L90
	skipn 6,013(1)
	jrst %L90
	skipe (6)
	jrst %L90
	movem 2,(6)
	move 4,2(1)
	sub 4,3(1)
	movem 4,1(6)
	movem 3,2(6)
%L90:
	move 1,2
	popj 17,

dsh_at_stop:
	push 017,010
	move 4,1
	move 010,2
	movei 1,1
	skipn 3(4)
	jrst %L91
	movei 1,0
	jumpe 2,%L91
	move 3,(4)
	trnn 2,1
	jrst %L94
	ldb 4,[POINT 4,(3),17]
	movei 1,1
	cain 4,011
	jrst %L91
%L94:
	move 1,3
	pushj 17,dsh_record_kw
	movei 3,0
	jumpe 1,%L95
	movn 4,1
	lsh 010,0(4)
	trne 010,1
	movei 3,1
%L95:
	move 1,3
%L91:
	pop 017,010
	popj 17,

pf_reserve:
	move 6,012(1)
	caml 6,011(1)
	jrst %L98
	move 4,6(1)
	add 4,7(1)
	camge 4,5(1)
	jrst %L97
%L98:
	hrroi 2,0777773
	movei 3,0
	jrst dsh_mark_error
%L97:
	aos 012(1)
	aos 7(1)
	movei 1,0
	popj 17,

pf_finish:
	move 6,6(1)
	movem 6,@0777777(017)
	move 6,6(1)
	move 7,4(1)
	add 7,6
	sub 6,2
	addi 6,1
	lsh 6,5
	ior 4,6
	lsh 3,017
	ior 4,3
	movem 4,(7)
	aos 6(1)
	sos 7(1)
	popj 17,

dsh_link_node:
	add 017,[6,,6]
	movei 0,0777773(017)
	hrli 0,010
	blt 0,0777777(017)
	move 012,1
	move 014,2
	move 013,4
	move 2,4(1)
	add 2,3
	ldb 4,[POINT 10,(2),30]
	move 011,3
	sub 011,4
	addi 011,1
	ldb 010,[POINT 5,(2),20]
	addi 010,1
	pushj 17,pf_reserve
	move 4,1
	jumpn 1,%L101
	cain 013,0177777
	jrst %L104
	move 4,4(012)
	add 4,013
	ldb 4,[POINT 5,(4),20]
	add 010,4
%L104:
	move 6,0777771(017)
	movem 6,(017)
	move 1,012
	move 2,011
	move 3,010
	move 4,014
	pushj 17,pf_finish
	movei 4,0
%L101:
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
	sos 3(010)
	move 1,011
	pop 017,011
	pop 017,010
	popj 17,

dsh_accept_word:
	push 017,010
	push 017,011
	move 010,1
	move 011,2
	skipn 3(1)
	jrst %L109
	move 1,(1)
	pushj 17,dsh_record_kw
	came 1,011
	jrst %L109
	move 1,010
	pushj 17,pf_next
	movei 1,1
	jrst %L108
%L109:
	movei 1,0
%L108:
	pop 017,011
	pop 017,010
	popj 17,

dsh_expect_word:
	push 017,010
	push 017,011
	move 010,1
	move 011,3
	pushj 17,dsh_accept_word
	jumpn 1,%L112
	move 1,010
	hrroi 2,0777772
	move 3,011
	pop 017,011
	pop 017,010
	jrst dsh_mark_error
%L112:
	movei 1,0
	pop 017,011
	pop 017,010
	popj 17,

dsh_expect_token:
	skipn 3(1)
	jrst %L115
	ldb 4,[POINT 4,@(1),17]
	camn 4,2
	jrst %L114
%L115:
	hrroi 2,0777772
	jrst dsh_mark_error
%L114:
	pushj 17,pf_next
	movei 1,0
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
	move 4,5(010)
	sub 4,6(010)
	sub 4,7(010)
	hrroi 1,0777773
	camle 012,4
	jrst %L116
	move 2,4(010)
	add 2,6(010)
	move 1,011
	pushj 17,dsh_record_copy
	addm 012,6(010)
	movei 1,0
%L116:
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
	jumpn 1,%L121
	movsi 6,4
	addm 6,(011)
	aos 010(010)
%L121:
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
	move 6,6(1)
	movem 6,0777777(017)
	movei 6,1
	movem 6,0777774(017)
	movei 013,0777774(017)
	move 016,1(1)
	pushj 17,pf_reserve
	move 4,1
	jumpn 1,%L122
	jrst %L125
%L172:
	move 1,(011)
	ldb 012,[POINT 4,(1),17]
	cail 012,5
	cail 012,010
	jrst %L130
	move 1,011
	pushj 17,pf_next
	skipn 3(011)
	jrst %L148
	ldb 4,[POINT 4,@(011),17]
	caie 4,1
	jrst %L148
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
	jumpe 010,%L136
	move 3,4
	tlo 3,0400
%L136:
	movem 3,(013)
	caie 012,7
	jrst %L125
	movsi 6,01000
	iorm 6,(013)
	jrst %L125
%L130:
	caie 012,012
	jrst %L138
	move 3,(013)
	move 4,3
	lsh 4,-031
	trne 4,010
	jrst %L148
	move 010,3
	lsh 010,-024
	andi 010,037
	cail 010,0
	cail 010,030
	jrst %L148
	movei 1,0777760(017)
	pushj 17,dsh_s6_clear
	lsh 010,035
	tlo 010,02000
	iorm 010,(013)
	move 1,011
	pushj 17,pf_next
	movei 012,0
	skipn 3(011)
	jrst %L144
	move 010,(011)
	ldb 4,[POINT 4,(010),17]
	cain 4,011
	jrst %L144
%L155:
	ldb 4,[POINT 4,(010),17]
	caie 4,1
	jrst %L148
	move 4,(010)
	and 4,[020000000]
	jumpe 4,%L147
%L148:
	move 1,011
	hrroi 2,0777772
	jrst %L188
%L147:
	addi 012,1
	cain 012,1
	jrst %L149
	movei 1,0777760(017)
	movei 2,040
	pushj 17,dsh_s6_append
	jumpn 1,%L186
%L149:
	movei 1,0777760(017)
	move 2,010
	pushj 17,dsh_s6_append_record
	jumpn 1,%L186
	move 1,011
	pushj 17,pf_next
	skipn 3(011)
	jrst %L144
	move 010,(011)
	ldb 4,[POINT 4,(010),17]
	caie 4,011
	jrst %L155
%L144:
	jumpe 012,%L157
	skipe 3(011)
	jrst %L156
%L157:
	move 1,011
	hrroi 2,0777772
	movei 3,012
	jrst %L187
%L156:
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
	move 4,5(011)
	sub 4,6(011)
	sub 4,7(011)
	camle 010,4
	jrst %L186
	move 2,4(011)
	add 2,6(011)
	movei 1,0777760(017)
	move 3,010
	pushj 17,dsh_s6_pack
	move 4,4(011)
	add 4,6(011)
	movsi 6,1
	iorm 6,(4)
	addm 010,6(011)
	movsi 6,4
	addm 6,(013)
	aos 010(011)
	jrst %L125
%L138:
	caie 012,1
	jrst %L126
	pushj 17,dsh_record_kw
	cain 1,014
	jrst %L126
	cain 1,021
	jrst %L126
	ldb 4,[POINT 5,(013),15]
	cail 4,0
	cail 4,030
	jrst %L185
	move 1,011
	move 2,013
	pushj 17,dsh_take_arg
	jumpn 1,%L186
%L125:
	move 1,011
	move 2,0777775(017)
	pushj 17,dsh_at_stop
	jumpe 1,%L172
%L126:
	move 3,(013)
	ldb 4,[POINT 5,(013),15]
	jumpn 4,%L173
	move 1,011
	hrroi 2,0777772
	movei 3,1
	jrst %L187
%L173:
	move 4,3
	lsh 4,-031
	trnn 4,1
	jrst %L176
	move 1,011
	move 2,016
	pushj 17,pf_record
	jumpn 1,%L186
%L176:
	move 4,(013)
	lsh 4,-031
	trnn 4,2
	jrst %L174
	addi 016,020
	move 1,011
	move 2,016
	pushj 17,pf_record
	jumpe 1,%L174
	jrst %L186
%L185:
	move 1,011
	hrroi 2,0777773
%L188:
	movei 3,2
%L187:
	pushj 17,dsh_mark_error
	move 4,1
	jrst %L122
%L186:
	hrroi 4,0777773
	jrst %L122
%L174:
	move 6,0777776(017)
	movem 6,(017)
	move 1,011
	move 2,0777777(017)
	movei 3,1
	move 4,(013)
	pushj 17,pf_finish
	movei 4,0
%L122:
	move 1,4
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
	move 013,6(1)
	move 011,012(1)
	pushj 17,pf_next
	move 1,010
	movsi 2,1
	movei 3,0777775(017)
	pushj 17,dsh_parse_list
	move 4,1
	jumpn 1,%L189
	move 1,010
	movei 2,022
	movei 3,3
	pushj 17,dsh_expect_word
	move 4,1
	jumpn 1,%L189
	move 1,010
	movei 2,040400
	movei 3,0777776(017)
	pushj 17,dsh_parse_list
	move 4,1
	jumpn 1,%L189
	movei 6,0177777
	movem 6,0777777(017)
	move 1,010
	movei 2,016
	pushj 17,dsh_accept_word
	jumpe 1,%L197
	move 1,010
	movei 2,0400
	movei 3,0777777(017)
	pushj 17,dsh_parse_list
	move 4,1
	jumpn 1,%L189
%L197:
	move 1,010
	movei 2,010
	movei 3,5
	pushj 17,dsh_expect_word
	move 4,1
	jumpn 1,%L189
	move 1,010
	pushj 17,pf_reserve
	move 4,1
	jumpn 1,%L189
	move 3,012(010)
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
%L189:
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
	movei 3,7
	pushj 17,dsh_expect_word
	jumpn 1,%L207
	move 1,011
	movei 2,01000
	move 3,010
	pushj 17,dsh_parse_list
	jumpn 1,%L207
	move 1,011
	movei 2,011
	movei 3,010
	pushj 17,dsh_expect_word
%L207:
	pop 017,011
	pop 017,010
	popj 17,

pf_named_first:
	push 017,010
	push 017,011
	move 010,1
	move 011,2
	pushj 17,pf_next
	skipn 3(010)
	jrst %L210
	ldb 4,[POINT 4,@(010),17]
	cain 4,1
	jrst %L209
%L210:
	move 1,010
	hrroi 2,0777772
	movei 3,2
	pop 017,011
	pop 017,010
	jrst dsh_mark_error
%L209:
	move 1,010
	pushj 17,pf_reserve
	jumpn 1,%L212
	move 1,010
	move 2,011
	pop 017,011
	pop 017,010
	jrst dsh_take_arg
%L212:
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
	jrst %L214
%L221:
	ldb 4,[POINT 4,@(010),17]
	cain 4,1
	jrst %L218
	move 1,010
	hrroi 2,0777772
	jrst %L222
%L218:
	ldb 4,[POINT 5,(011),15]
	cail 4,0
	cail 4,030
	trna
	jrst %L219
	move 1,010
	move 2,012
%L222:
	movei 3,2
	pop 017,012
	pop 017,011
	pop 017,010
	jrst dsh_mark_error
%L219:
	move 1,010
	move 2,011
	pushj 17,dsh_take_arg
	hrroi 4,0777773
	jumpn 1,%L213
%L214:
	skipn 3(010)
	jrst %L215
	move 1,(010)
	pushj 17,dsh_record_kw
	caie 1,015
	jrst %L221
%L215:
	movei 4,0
%L213:
	move 1,4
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
	move 014,6(1)
	move 012,012(1)
	movem 3,0777776(017)
	movei 2,0777776(017)
	pushj 17,pf_named_first
	move 4,1
	jumpn 1,%L223
	caie 011,010
	jrst %L226
	move 1,010
	movei 2,017
	movei 3,6
	pushj 17,dsh_expect_word
	move 4,1
	jumpn 1,%L223
	move 1,010
	movei 2,0777776(017)
	hrroi 3,0777773
	pushj 17,pf_args_to_do
	move 4,1
	jumpn 1,%L223
%L226:
	move 1,010
	movei 2,0777777(017)
	pushj 17,dsh_parse_do_body
	move 4,1
	jumpn 1,%L223
	move 3,012(010)
	sub 3,012
	movem 013,(017)
	move 1,010
	move 2,014
	movei 4,0777776(017)
	move 4,(4)
	pushj 17,pf_finish
	movei 4,0
%L223:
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
	jumpn 1,%L232
	move 1,010
	movei 2,0777777(017)
	pushj 17,dsh_parse_do_body
	move 4,1
	jumpn 1,%L232
	movem 011,(017)
	move 1,010
	move 2,012
	movei 4,0777776(017)
	move 3,(4)
	movei 4,0777777(017)
	move 4,(4)
	pushj 17,dsh_link_node
	move 4,1
%L232:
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
	move 014,6(1)
	move 012,012(1)
	movei 6,017
	movem 6,0777775(017)
	movei 2,023
	pushj 17,dsh_accept_word
	jumpe 1,%L256
	move 1,010
	pushj 17,pf_reserve
	move 4,1
	jumpn 1,%L239
	move 1,010
	movei 2,0777775(017)
	hrroi 3,0777772
	pushj 17,pf_args_to_do
	move 4,1
	jumpn 1,%L239
	movei 011,0777775(017)
	ldb 4,[POINT 5,(011),15]
	jumpn 4,%L245
%L256:
	move 1,010
	hrroi 2,0777772
	movei 3,2
	pushj 17,dsh_mark_error
	move 4,1
	jrst %L239
%L245:
	move 1,010
	movei 2,015
	movei 3,7
	pushj 17,dsh_expect_word
	move 4,1
	jumpn 1,%L239
	move 1,010
	move 2,[02002000]
	movei 3,0777776(017)
	pushj 17,dsh_parse_list
	move 4,1
	jumpn 1,%L239
	skipn 3(010)
	jrst %L250
	move 1,(010)
	pushj 17,dsh_record_kw
	cain 1,012
	jrst %L250
	move 1,010
	movei 2,0777777(017)
	pushj 17,pf_arm
	move 4,1
	jumpn 1,%L239
	movsi 6,0200
	iorm 6,(011)
%L250:
	move 3,012(010)
	sub 3,012
	movem 013,(017)
	move 1,010
	move 2,014
	movei 4,0777775(017)
	move 4,(4)
	pushj 17,pf_finish
	movei 4,0
%L239:
	move 1,4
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
	move 013,6(1)
	move 011,012(1)
	movei 6,016
	movem 6,0777776(017)
	movei 2,0777776(017)
	pushj 17,pf_named_first
	move 4,1
	jumpn 1,%L257
	move 1,010
	movei 2,017
	movei 3,6
	pushj 17,dsh_expect_word
	move 4,1
	jumpn 1,%L257
	skipn 3(010)
	jrst %L263
	move 1,(010)
	pushj 17,dsh_record_kw
	caie 1,012
	jrst %L262
%L263:
	move 1,010
	hrroi 2,0777772
	movei 3,2
	pushj 17,dsh_mark_error
	move 4,1
	jrst %L257
%L262:
	move 1,010
	movei 2,0777777(017)
	pushj 17,pf_arm
	move 4,1
	jumpn 1,%L257
	move 1,010
	movei 2,012
	movei 3,013
	pushj 17,dsh_expect_word
	move 4,1
	jumpn 1,%L257
	move 3,012(010)
	sub 3,011
	movem 012,(017)
	move 1,010
	move 2,013
	movei 4,0777776(017)
	move 4,(4)
	pushj 17,pf_finish
	movei 4,0
%L257:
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
	jumpn 1,%L268
	move 1,010
	movei 2,013
	movei 3,011
	pushj 17,dsh_expect_word
	move 4,1
	jumpn 1,%L268
	movem 011,(017)
	move 1,010
	movei 2,020
	movei 4,0777777(017)
	move 3,(4)
	movei 4,0177777
	pushj 17,dsh_link_node
	move 4,1
%L268:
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
	jumpn 1,%L275
	move 1,011
	movei 2,011
	movei 3,012
	pop 017,011
	pop 017,010
	jrst dsh_expect_token
%L275:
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
	jumpe 1,%L277
	move 1,010
	hrroi 2,0777772
	movei 3,1
	movei 0,010
	hrli 0,0777775(017)
	blt 0,013
	sub 017,[4,,4]
	jrst dsh_mark_error
%L277:
	move 012,(010)
	move 1,012
	pushj 17,dsh_record_kw
	sojl 1,%L280	; decrement_and_branch_until_zero
	caile 1,6
	jrst %L280
	jrst @%L289(1)
%L289:
	.word	.281
	.word	.282
	.word	.283
	.word	.284
	.word	.285
	.word	.286
	.word	.287
%L281:
	move 1,010
	move 2,011
	movei 0,010
	hrli 0,0777775(017)
	blt 0,013
	sub 017,[4,,4]
	jrst dsh_parse_if
%L282:
	move 1,010
	move 2,011
	movei 3,010
	jrst %L292
%L283:
	move 1,010
	move 2,011
	movei 3,011
	jrst %L291
%L284:
	move 1,010
	move 2,011
	movei 3,012
%L291:
	movei 0,010
	hrli 0,0777775(017)
	blt 0,013
	sub 017,[4,,4]
	jrst dsh_parse_loop
%L285:
	move 1,010
	move 2,011
	movei 3,015
%L292:
	movei 0,010
	hrli 0,0777775(017)
	blt 0,013
	sub 017,[4,,4]
	jrst dsh_parse_named
%L286:
	move 1,010
	move 2,011
	movei 0,010
	hrli 0,0777775(017)
	blt 0,013
	sub 017,[4,,4]
	jrst dsh_parse_case
%L287:
	move 1,010
	move 2,011
	movei 0,010
	hrli 0,0777775(017)
	blt 0,013
	sub 017,[4,,4]
	jrst dsh_parse_group
%L280:
	ldb 4,[POINT 4,(012),17]
	caie 4,010
	jrst %L290
	move 1,010
	move 2,011
	movei 0,010
	hrli 0,0777775(017)
	blt 0,013
	sub 017,[4,,4]
	jrst dsh_parse_paren_group
%L290:
	move 1,010
	move 2,013
	move 3,011
	movei 0,010
	hrli 0,0777775(017)
	blt 0,013
	sub 017,[4,,4]
	jrst dsh_parse_simple

dsh_parse_andor:
	add 017,[011,,011]
	movei 0,0777770(017)
	hrli 0,010
	blt 0,0777774(017)
	move 010,1
	move 012,2
	move 014,3
	setzb 011,0777777(017)
%L294:
	move 1,010
	movei 2,020
	pushj 17,dsh_accept_word
	move 013,1
	move 1,010
	move 2,012
	movei 3,0777775(017)
	pushj 17,dsh_parse_command
	move 4,1
	jumpn 1,%L293
	skipn 3(010)
	jrst %L301
	ldb 4,[POINT 4,@(010),17]
	caie 4,4
	jrst %L301
%L309:
	move 1,010
	pushj 17,pf_next
	move 1,010
	move 2,012
	movei 3,0777776(017)
	pushj 17,dsh_parse_command
	move 4,1
	jumpn 1,%L293
	movei 4,0777775(017)
	movem 4,(017)
	move 1,010
	movei 2,5
	move 3,(4)
	movei 4,0777776(017)
	move 4,(4)
	pushj 17,dsh_link_node
	move 4,1
	jumpn 1,%L293
	skipn 3(010)
	jrst %L301
	ldb 4,[POINT 4,@(010),17]
	cain 4,4
	jrst %L309
%L301:
	jumpe 013,%L310
	movei 4,0777775(017)
	movem 4,(017)
	move 1,010
	movei 2,6
	move 3,(4)
	movei 4,0177777
	pushj 17,dsh_link_node
	move 4,1
	jumpn 1,%L293
%L310:
	jumpn 011,%L313
	movei 4,0777775(017)
	move 4,(4)
	movem 4,0777777(017)
	jrst %L314
%L313:
	movei 4,0777777(017)
	movem 4,(017)
	move 1,010
	move 2,011
	move 3,(4)
	movei 4,0777775(017)
	move 4,(4)
	pushj 17,dsh_link_node
	move 4,1
	jumpn 1,%L293
%L314:
	move 1,010
	move 2,012
	pushj 17,dsh_at_stop
	jumpn 1,%L295
	move 1,(010)
	pushj 17,dsh_record_kw
	move 011,1
	caie 1,014
	jrst %L320
	movei 011,3
	jrst %L321
%L320:
	caie 1,021
	jrst %L295
	movei 011,4
%L321:
	move 1,010
	pushj 17,pf_next
	jrst %L294
%L295:
	movei 4,0777777(017)
	move 4,(4)
	movem 4,(014)
	movei 4,0
%L293:
	move 1,4
	movei 0,010
	hrli 0,0777770(017)
	blt 0,014
	sub 017,[011,,011]
	popj 17,

pf_skip_separators:
	push 017,010
	move 010,1
	skipn 3(1)
	jrst %L325
	ldb 4,[POINT 4,@(1),17]
	cail 4,2
	cail 4,4
	jrst %L325
%L330:
	move 1,010
	pushj 17,pf_next
	skipn 3(010)
	jrst %L325
	ldb 4,[POINT 4,@(010),17]
	cail 4,2
	cail 4,4
	trna
	jrst %L330
%L325:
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
	jumpe 1,%L336
	move 1,011
	hrroi 2,0777772
	movei 3,1
	pushj 17,dsh_mark_error
	move 4,1
	jrst %L332
%L336:
	move 1,011
	move 2,012
	movei 3,0777776(017)
	pushj 17,dsh_parse_andor
	move 4,1
	jumpn 1,%L332
	movei 010,0
	skipe 3(011)
	ldb 010,[POINT 4,@(011),17]
	move 013,010
	subi 013,2
	cail 013,0
	cail 013,2
	jrst %L344
	move 1,011
	pushj 17,pf_next
	caie 010,3
	jrst %L348
	movei 4,0777776(017)
	movem 4,(017)
	move 1,011
	movei 2,013
	move 3,(4)
	movei 4,0177777
	pushj 17,dsh_link_node
	move 4,1
	jumpn 1,%L332
	jrst %L348
%L344:
	move 1,011
	move 2,012
	pushj 17,dsh_at_stop
	jumpe 1,%L337
%L348:
	move 3,0777777(017)
	caie 3,0177777
	jrst %L352
	movei 4,0777776(017)
	move 4,(4)
	movem 4,0777777(017)
	jrst %L353
%L352:
	movei 4,0777777(017)
	movem 4,(017)
	move 1,011
	movei 2,2
	movei 4,0777776(017)
	move 4,(4)
	pushj 17,dsh_link_node
	move 4,1
	jumpn 1,%L332
%L353:
	cail 013,0
	cail 013,2
	jrst %L337
	move 1,011
	pushj 17,pf_skip_separators
	move 1,011
	move 2,012
	pushj 17,dsh_at_stop
	jumpe 1,%L336
%L337:
	movei 4,0777777(017)
	move 4,(4)
	movem 4,(014)
	movei 4,0
%L332:
	move 1,4
	movei 0,010
	hrli 0,0777771(017)
	blt 0,014
	sub 017,[010,,010]
	popj 17,

	.globl	dsh_ovl_parse_v63
dsh_ovl_parse_v63:
	add 017,[024,,024]
	movem 016,0777755(017)
	movei 0,0777756(017)
	hrli 0,010
	blt 0,0777763(017)
	move 012,1
	move 011,2
	move 013,3
	move 010,4
	move 015,0777752(017)
	move 016,0777746(017)
	move 014,0777745(017)
	jumpe 1,%L364
	jumpe 3,%L364
	jumpe 015,%L364
	jumpe 014,%L364
	jumpe 4,%L364
	cail 4,0
	cail 4,01021
	jrst %L364
	move 6,0777753(017)
	cail 6,0
	cail 6,021
	trna
	jrst %L363
%L364:
	seto 1,
	jrst %L362
%L363:
	move 1,016
	pushj 17,dsh_parse_diag_clear
	movem 012,0777764(017)
	movem 014,0777765(017)
	movem 011,0777766(017)
	movem 011,0777767(017)
	movem 013,0777770(017)
	movem 010,0777771(017)
	setzm 0777773(017)
	setzm 0777772(017)
	move 7,0777753(017)
	movem 7,0777775(017)
	setzm 0777774(017)
	setzm 0777776(017)
	movem 016,0777777(017)
	jumpn 011,%L365
	movei 011,0777764(017)
	move 1,011
	pushj 17,pf_reserve
	move 010,1
	jumpn 1,%L377
	movem 015,(017)
	move 1,011
	movei 2,0
	movei 3,1
	movei 4,0
	pushj 17,pf_finish
	jrst %L369
%L365:
	movei 1,0777764(017)
	movei 2,0
	move 3,015
	pushj 17,dsh_parse_list
	move 010,1
%L369:
	jumpe 010,%L371
%L377:
	move 1,010
	jrst %L362
%L371:
	skipn 0777767(017)
	jrst %L372
	movei 1,0777764(017)
	hrroi 2,0777772
	movei 3,0
	pushj 17,dsh_mark_error
	jrst %L362
%L372:
	skipn 0777751(017)
	jrst %L374
	move 7,0777776(017)
	move 6,0777751(017)
	movem 7,(6)
%L374:
	skipn 0777750(017)
	jrst %L375
	move 7,0777774(017)
	move 6,0777750(017)
	movem 7,(6)
%L375:
	skipn 0777747(017)
	jrst %L376
	move 7,0777772(017)
	move 6,0777747(017)
	movem 7,(6)
%L376:
	movei 1,0
%L362:
	move 016,0777755(017)
	movei 0,010
	hrli 0,0777756(017)
	blt 0,015
	sub 017,[024,,024]
	popj 17,

	.globl	dsh_parse_entry_v8
dsh_parse_entry_v8:
	add 017,[7,,7]
	hrrz 4,1
	movei 1,0
	jumpe 4,%L378
	move 3,(4)
	caie 3,1
	jrst %L381
	move 6,5(4)
	movem 6,(017)
	move 6,6(4)
	movem 6,0777777(017)
	move 1,1(4)
	move 2,2(4)
	move 3,3(4)
	move 4,4(4)
	pushj 17,dsh_ovl_lex_v63
	jrst %L378
%L381:
	caie 3,2
	jrst %L382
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
	jrst %L378
%L382:
	seto 1,
%L378:
	sub 017,[7,,7]
	popj 17,


	.entry dsh_parse_entry_v8
