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

dsh_add_op:
	move 5,4
	move 6,0777777(017)
	move 4,(2)
	tlc 4,0400000
	tlc 1,0400000
	hrroi 7,0777773
	caml 4,1
	jrst %L12
	jumpe 5,%L14
	move 4,5
	add 4,(6)
	hrlzm 3,(4)
%L14:
	aos (6)
	aos (2)
	movei 7,0
%L12:
	move 1,7
	popj 17,

dsh_add_word:
	add 017,[031,,031]
	movem 016,0777750(017)
	movei 0,0777751(017)
	hrli 0,010
	blt 0,0777756(017)
	move 014,1
	movem 2,(017)
	move 015,4
	move 4,(4)
	tlc 4,0400000
	tlc 3,0400000
	hrroi 2,0777773
	caml 4,3
	jrst %L16
	movei 012,0777757(017)
	move 1,012
	pushj 17,dsh_token_clear
	movei 6,1
	movem 6,(012)
	move 6,(017)
	move 011,(6)
	movei 016,0
	jrst %L19
%L56:
	cain 010,047
	jrst %L23
	caie 010,042
	jrst %L22
%L23:
	move 013,010
	movei 6,020
	iorm 6,(012)
	movei 016,1
	aoja 011,%L24
%L44:
	caie 013,042
	jrst %L28
	caie 010,0134
	jrst %L28
	move 010,011
	addi 010,1
	move 1,014
	move 2,010
	pushj 17,dsh_line_get
	cain 1,042
	jrst %L30
	cain 1,0134
	jrst %L30
	caie 1,044
	jrst %L29
%L30:
	move 010,1
	addi 011,2
	move 1,012
	addi 1,015
	move 2,1(012)
	pushj 17,dsh_mask_set
	move 1,012
	addi 1,017
	jrst %L67
%L29:
	move 011,010
	move 1,012
	addi 1,015
	move 2,1(012)
	pushj 17,dsh_mask_set
	move 1,012
	addi 1,017
	move 2,1(012)
	pushj 17,dsh_mask_set
	move 1,012
	addi 1,1
	movei 2,0134
	pushj 17,dsh_s6_append
	move 2,1
	jumpn 1,%L16
	jrst %L24
%L28:
	addi 011,1
	move 1,012
	addi 1,017
	move 2,1(012)
	pushj 17,dsh_mask_set
	caie 013,047
	jrst %L38
	move 1,012
	addi 1,015
%L67:
	move 2,1(012)
	pushj 17,dsh_mask_set
%L38:
	move 1,012
	addi 1,1
	move 2,010
	pushj 17,dsh_s6_append
	jumpn 1,%L66
%L24:
	move 1,014
	move 2,011
	pushj 17,dsh_line_get
	move 010,1
	jumpe 1,%L25
	came 1,013
	jrst %L44
%L25:
	move 1,014
	move 2,011
	pushj 17,dsh_line_get
	addi 011,1
	camn 1,013
	jrst %L19
	jrst %L65
%L22:
	caie 010,0134
	jrst %L46
	movei 6,020
	iorm 6,(012)
	movei 016,1
	addi 011,1
	move 1,014
	move 2,011
	pushj 17,dsh_line_get
	move 010,1
	jumpe 1,%L65
	addi 011,1
	move 1,012
	addi 1,015
	move 2,1(012)
	pushj 17,dsh_mask_set
	move 1,012
	addi 1,017
	move 2,1(012)
	pushj 17,dsh_mask_set
	move 1,012
	addi 1,1
	move 2,010
	pushj 17,dsh_s6_append
	move 2,1
	jumpn 1,%L16
	jrst %L19
%L46:
	cain 010,040
	jrst %L20
	pushj 17,dsh_operator
	jumpn 1,%L20
	movei 016,1
	addi 011,1
	move 1,012
	addi 1,1
	move 2,010
	pushj 17,dsh_s6_append
	jumpn 1,%L66
%L19:
	move 1,014
	move 2,011
	pushj 17,dsh_line_get
	move 010,1
	jumpn 1,%L56
%L20:
	skipe 3,1(012)
	jrst %L57
	hrroi 2,0777775
	jumpe 016,%L16
%L57:
	move 4,(012)
	andi 4,020
	jumpe 4,%L58
	jumpe 3,%L58
	move 4,017(012)
	ior 4,020(012)
	jumpn 4,%L58
	movsi 6,0400000
	movem 6,017(012)
%L58:
	move 6,(017)
	movem 011,(6)
	movei 2,0
	skipn 0777746(017)
	jrst %L61
	move 2,0777746(017)
	move 6,0777745(017)
	add 2,(6)
	jrst %L61
%L65:
	hrroi 2,0777775
	jrst %L16
%L66:
	move 2,1
	jrst %L16
%L61:
	move 1,012
	pushj 17,dsh_record_pack
	move 6,0777745(017)
	addm 1,(6)
	aos (015)
	movei 2,0
%L16:
	move 1,2
	move 016,0777750(017)
	movei 0,010
	hrli 0,0777751(017)
	blt 0,015
	sub 017,[031,,031]
	popj 17,

	.globl	dsh_ovl_lex_v63
dsh_ovl_lex_v63:
	add 017,[013,,013]
	movem 016,0777766(017)
	movei 0,0777767(017)
	hrli 0,010
	blt 0,0777774(017)
	move 012,1
	move 016,2
	move 013,3
	move 014,4
	move 015,0777763(017)
	jumpe 1,%L70
	jumpe 3,%L70
	jumpn 015,%L69
%L70:
	seto 1,
	jrst %L68
%L69:
	setzm (3)
	setzm (015)
	jumpe 4,%L71
	setom (4)
%L71:
	setzm 0777775(017)
	jrst %L72
%L87:
	cain 010,040
	jrst %L81
	cain 010,043
	jrst %L73
	pushj 17,dsh_operator
	move 011,1
	caie 010,044
	jrst %L77
	move 2,0777775(017)
	addi 2,1
	move 1,012
	pushj 17,dsh_line_get
	caie 1,050
	jrst %L77
	movei 011,012
	jrst %L89
%L77:
	caie 011,6
	jrst %L78
	move 2,0777775(017)
	addi 2,1
	move 1,012
	pushj 17,dsh_line_get
	caie 1,076
	jrst %L78
	movei 011,7
%L89:
	aos 0777775(017)
%L78:
	jumpe 011,%L80
	movem 015,(017)
	move 1,016
	move 2,013
	move 3,011
	move 4,0777764(017)
	pushj 17,dsh_add_op
	jumpe 1,%L81
	cain 011,7
	jrst %L83
	caie 011,012
	jrst %L84
%L83:
	sos 0777775(017)
	jrst %L84
%L81:
	aos 0777775(017)
	jrst %L72
%L80:
	move 6,0777764(017)
	movem 6,(017)
	movem 015,0777777(017)
	move 1,012
	movei 2,0777775(017)
	move 3,016
	move 4,013
	pushj 17,dsh_add_word
	jumpn 1,%L84
%L72:
	movei 6,0777775(017)
	movem 6,0777776(017)
	move 2,(6)
	move 1,012
	pushj 17,dsh_line_get
	move 010,1
	jumpn 1,%L87
%L73:
	movei 1,0
	jrst %L68
%L84:
	jumpe 014,%L68
	move 6,0777776(017)
	move 6,(6)
	movem 6,(014)
%L68:
	move 016,0777766(017)
	movei 0,010
	hrli 0,0777767(017)
	blt 0,015
	sub 017,[013,,013]
	popj 17,

	.globl	dsh_parse_diag_clear
dsh_parse_diag_clear:
	jumpe 1,%L90
	setzm (1)
	setzm 1(1)
	setzm 2(1)
%L90:
	popj 17,

dsh_mark_error:
	jumpe 1,%L93
	skipn 6,013(1)
	jrst %L93
	skipe (6)
	jrst %L93
	movem 2,(6)
	move 4,2(1)
	sub 4,3(1)
	movem 4,1(6)
	movem 3,2(6)
%L93:
	move 1,2
	popj 17,

dsh_expect_id_kw:
	subi 1,010
	jumpl 1,%L104
	caile 1,012
	jrst %L104
	jrst @%L105(1)
%L105:
	.word	.98
	.word	.101
	.word	.103
	.word	.102
	.word	.104
	.word	.100
	.word	.97
	.word	.99
	.word	.104
	.word	.104
	.word	.96
%L96:
	movei 1,3
	jrst %L94
%L97:
	movei 1,4
	jrst %L94
%L98:
	movei 1,5
	jrst %L94
%L99:
	movei 1,6
	jrst %L94
%L100:
	movei 1,7
	jrst %L94
%L101:
	movei 1,010
	jrst %L94
%L102:
	movei 1,011
	jrst %L94
%L103:
	movei 1,013
	jrst %L94
%L104:
	movei 1,2
%L94:
	popj 17,

dsh_at_stop:
	push 017,010
	move 4,1
	move 010,2
	movei 1,1
	skipn 3(4)
	jrst %L106
	movei 1,0
	jumpe 2,%L106
	move 3,(4)
	trnn 2,1
	jrst %L109
	ldb 4,[POINT 4,(3),17]
	movei 1,1
	cain 4,011
	jrst %L106
%L109:
	move 1,3
	pushj 17,dsh_record_kw
	movei 3,0
	jumpe 1,%L110
	movn 4,1
	lsh 010,0(4)
	trne 010,1
	movei 3,1
%L110:
	move 1,3
%L106:
	pop 017,010
	popj 17,

pf_reserve:
	move 6,012(1)
	caml 6,011(1)
	jrst %L113
	move 4,6(1)
	add 4,7(1)
	camge 4,5(1)
	jrst %L112
%L113:
	hrroi 2,0777773
	movei 3,0
	jrst dsh_mark_error
%L112:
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
	jumpn 1,%L116
	cain 013,0177777
	jrst %L119
	move 4,4(012)
	add 4,013
	ldb 4,[POINT 5,(4),20]
	add 010,4
%L119:
	move 6,0777771(017)
	movem 6,(017)
	move 1,012
	move 2,011
	move 3,010
	move 4,014
	pushj 17,pf_finish
	movei 4,0
%L116:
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

dsh_expect_word:
	push 017,010
	push 017,011
	move 010,1
	move 011,2
	skipn 3(1)
	jrst %L125
	move 1,(1)
	pushj 17,dsh_record_kw
	camn 1,011
	jrst %L124
%L125:
	move 1,011
	pushj 17,dsh_expect_id_kw
	move 3,1
	move 1,010
	hrroi 2,0777772
	pop 017,011
	pop 017,010
	jrst dsh_mark_error
%L124:
	move 1,010
	pushj 17,pf_next
	movei 1,0
	pop 017,011
	pop 017,010
	popj 17,

dsh_expect_token:
	skipn 3(1)
	jrst %L128
	ldb 4,[POINT 4,@(1),17]
	camn 4,2
	jrst %L127
%L128:
	hrroi 2,0777772
	jrst dsh_mark_error
%L127:
	pushj 17,pf_next
	movei 1,0
	popj 17,

dsh_accept_word:
	push 017,010
	push 017,011
	move 010,1
	move 011,2
	skipn 3(1)
	jrst %L130
	move 1,(1)
	pushj 17,dsh_record_kw
	came 1,011
	jrst %L130
	move 1,010
	pushj 17,pf_next
	movei 1,1
	jrst %L129
%L130:
	movei 1,0
%L129:
	pop 017,011
	pop 017,010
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
	jrst %L131
	move 2,4(010)
	add 2,6(010)
	move 1,011
	pushj 17,dsh_record_copy
	addm 012,6(010)
	movei 1,0
%L131:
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
	jumpn 1,%L136
	movsi 6,4
	addm 6,(011)
	aos 010(010)
%L136:
	pop 017,011
	pop 017,010
	popj 17,

dsh_parse_simple:
	add 017,[035,,035]
	movem 016,0777744(017)
	movei 0,0777745(017)
	hrli 0,010
	blt 0,0777752(017)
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
	jumpn 1,%L137
	jrst %L140
%L190:
	move 1,(011)
	ldb 012,[POINT 4,(1),17]
	cail 012,5
	cail 012,010
	jrst %L146
	move 1,011
	pushj 17,pf_next
	skipn 3(011)
	jrst %L164
	ldb 4,[POINT 4,@(011),17]
	caie 4,1
	jrst %L164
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
	jumpe 010,%L152
	move 3,4
	tlo 3,0400
%L152:
	movem 3,(013)
	caie 012,7
	jrst %L140
	movsi 6,01000
	iorm 6,(013)
	jrst %L140
%L146:
	caie 012,012
	jrst %L154
	move 3,(013)
	move 4,3
	lsh 4,-031
	trne 4,010
	jrst %L164
	move 010,3
	lsh 010,-024
	andi 010,037
	cail 010,0
	cail 010,030
	jrst %L164
	movei 1,0777753(017)
	pushj 17,dsh_token_clear
	movei 6,1
	movem 6,0777753(017)
	lsh 010,035
	tlo 010,02000
	iorm 010,(013)
	move 1,011
	pushj 17,pf_next
	movei 012,0
	skipn 3(011)
	jrst %L160
	move 010,(011)
	ldb 4,[POINT 4,(010),17]
	cain 4,011
	jrst %L160
%L175:
	ldb 4,[POINT 4,(010),17]
	caie 4,1
	jrst %L164
	move 4,(010)
	and 4,[020000000]
	jumpe 4,%L163
%L164:
	move 1,011
	hrroi 2,0777772
	jrst %L206
%L163:
	addi 012,1
	cain 012,1
	jrst %L165
	movei 1,0777753(017)
	addi 1,1
	movei 2,040
	pushj 17,dsh_s6_append
	jumpn 1,%L202
%L165:
	movei 1,0777753(017)
	addi 1,1
	move 2,010
	pushj 17,dsh_s6_append_record
	jumpn 1,%L202
	move 1,011
	pushj 17,pf_next
	skipn 3(011)
	jrst %L160
	move 010,(011)
	ldb 4,[POINT 4,(010),17]
	caie 4,011
	jrst %L175
%L160:
	jumpe 012,%L177
	skipe 3(011)
	jrst %L176
%L177:
	move 1,011
	hrroi 2,0777772
	movei 3,012
	jrst %L205
%L176:
	move 1,011
	pushj 17,pf_next
	move 3,0777754(017)
	addi 3,5
	move 015,3
	move 014,3
	lsh 014,-43
	tlz 015,0400000
	divi 014,6
	move 3,014
	addi 3,1
	move 4,5(011)
	sub 4,6(011)
	sub 4,7(011)
	camle 3,4
	jrst %L202
	move 2,4(011)
	add 2,6(011)
	movei 1,0777753(017)
	pushj 17,dsh_record_pack
	addm 1,6(011)
	movsi 6,4
	addm 6,(013)
	aos 010(011)
	jrst %L140
%L154:
	caie 012,1
	jrst %L141
	pushj 17,dsh_record_kw
	cain 1,014
	jrst %L141
	cain 1,021
	jrst %L141
	ldb 4,[POINT 5,(013),15]
	cail 4,0
	cail 4,030
	jrst %L203
	move 1,011
	move 2,013
	pushj 17,dsh_take_arg
	hrroi 4,0777773
	jumpn 1,%L137
%L140:
	skipn 3(011)
	jrst %L141
	move 1,011
	move 2,0777775(017)
	pushj 17,dsh_at_stop
	jumpe 1,%L190
%L141:
	move 3,(013)
	ldb 4,[POINT 5,(013),15]
	jumpn 4,%L191
	move 1,011
	hrroi 2,0777772
	movei 3,1
	jrst %L205
%L191:
	move 4,3
	lsh 4,-031
	trnn 4,1
	jrst %L194
	move 1,011
	move 2,016
	pushj 17,pf_record
	jumpn 1,%L202
%L194:
	move 4,(013)
	lsh 4,-031
	trnn 4,2
	jrst %L192
	addi 016,020
	move 1,011
	move 2,016
	pushj 17,pf_record
	jumpe 1,%L192
%L202:
	hrroi 4,0777773
	jrst %L137
%L203:
	move 1,011
	hrroi 2,0777773
%L206:
	movei 3,2
%L205:
	pushj 17,dsh_mark_error
	move 4,1
	jrst %L137
%L192:
	move 6,0777776(017)
	movem 6,(017)
	move 1,011
	move 2,0777777(017)
	movei 3,1
	move 4,(013)
	pushj 17,pf_finish
	movei 4,0
%L137:
	move 1,4
	move 016,0777744(017)
	movei 0,010
	hrli 0,0777745(017)
	blt 0,015
	sub 017,[035,,035]
	popj 17,

dsh_parse_if:
	add 017,[7,,7]
	movem 010,0777772(017)
	movem 011,0777773(017)
	movem 012,0777774(017)
	move 010,1
	move 011,2
	move 012,6(1)
	pushj 17,pf_next
	move 1,010
	movsi 2,1
	movei 3,0777775(017)
	pushj 17,dsh_parse_list
	move 4,1
	jumpn 1,%L207
	move 1,010
	movei 2,022
	pushj 17,dsh_expect_word
	move 4,1
	jumpn 1,%L207
	move 1,010
	movei 2,040400
	movei 3,0777776(017)
	pushj 17,dsh_parse_list
	move 4,1
	jumpn 1,%L207
	movei 6,0177777
	movem 6,0777777(017)
	move 1,010
	movei 2,016
	pushj 17,dsh_accept_word
	jumpe 1,%L215
	move 1,010
	movei 2,0400
	movei 3,0777777(017)
	pushj 17,dsh_parse_list
	move 4,1
	jumpn 1,%L207
%L215:
	move 1,010
	movei 2,010
	pushj 17,dsh_expect_word
	move 4,1
	jumpn 1,%L207
	move 1,010
	pushj 17,pf_reserve
	move 4,1
	jumpn 1,%L207
	move 2,4(010)
	movei 4,0777775(017)
	move 6,2
	add 6,(4)
	ldb 3,[POINT 5,(6),20]
	movei 4,0777776(017)
	move 6,2
	add 6,(4)
	ldb 4,[POINT 5,(6),20]
	add 3,4
	addi 3,1
	movei 4,0777777(017)
	move 4,(4)
	cain 4,0177777
	jrst %L225
	add 2,4
	ldb 4,[POINT 5,(2),20]
	add 3,4
	move 4,[0200000007]
	jrst %L226
%L225:
	movei 4,7
%L226:
	movem 011,(017)
	move 1,010
	move 2,012
	pushj 17,pf_finish
	movei 4,0
%L207:
	move 1,4
	move 010,0777772(017)
	move 011,0777773(017)
	move 012,0777774(017)
	sub 017,[7,,7]
	popj 17,

dsh_parse_for:
	add 017,[7,,7]
	movei 0,0777772(017)
	hrli 0,010
	blt 0,0777775(017)
	move 010,1
	move 012,2
	move 013,6(1)
	movei 6,010
	movem 6,0777776(017)
	movei 011,0777776(017)
	pushj 17,pf_next
	skipn 3(010)
	jrst %L248
	ldb 4,[POINT 4,@(010),17]
	caie 4,1
	jrst %L248
	move 1,010
	pushj 17,pf_reserve
	move 4,1
	jumpn 1,%L227
	move 1,010
	movei 2,0777776(017)
	pushj 17,dsh_take_arg
	hrroi 4,0777773
	jumpn 1,%L227
	move 1,010
	movei 2,017
	pushj 17,dsh_expect_word
	move 4,1
	jumpn 1,%L227
	jrst %L234
%L241:
	ldb 4,[POINT 4,@(010),17]
	caie 4,1
	jrst %L248
	ldb 4,[POINT 5,(011),15]
	cail 4,0
	cail 4,030
	jrst %L249
	move 1,010
	move 2,011
	pushj 17,dsh_take_arg
	hrroi 4,0777773
	jumpn 1,%L227
%L234:
	skipn 3(010)
	jrst %L235
	move 1,(010)
	pushj 17,dsh_record_kw
	caie 1,015
	jrst %L241
%L235:
	move 1,010
	movei 2,015
	pushj 17,dsh_expect_word
	move 4,1
	jumpn 1,%L227
	move 1,010
	movei 2,01000
	movei 3,0777777(017)
	pushj 17,dsh_parse_list
	move 4,1
	jumpn 1,%L227
	move 1,010
	movei 2,011
	pushj 17,dsh_expect_word
	move 4,1
	jumpn 1,%L227
	jrst %L246
%L248:
	move 1,010
	hrroi 2,0777772
	jrst %L251
%L249:
	move 1,010
	hrroi 2,0777773
%L251:
	movei 3,2
	pushj 17,dsh_mark_error
	move 4,1
	jrst %L227
%L246:
	movei 4,0777777(017)
	move 6,4(010)
	add 6,(4)
	ldb 3,[POINT 5,(6),20]
	addi 3,1
	movem 012,(017)
	move 1,010
	move 2,013
	move 4,(011)
	pushj 17,pf_finish
	movei 4,0
%L227:
	move 1,4
	movei 0,010
	hrli 0,0777772(017)
	blt 0,013
	sub 017,[7,,7]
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
	jumpn 1,%L252
	move 1,010
	movei 2,015
	pushj 17,dsh_expect_word
	move 4,1
	jumpn 1,%L252
	move 1,010
	movei 2,01000
	movei 3,0777777(017)
	pushj 17,dsh_parse_list
	move 4,1
	jumpn 1,%L252
	move 1,010
	movei 2,011
	pushj 17,dsh_expect_word
	move 4,1
	jumpn 1,%L252
	movem 011,(017)
	move 1,010
	move 2,012
	movei 4,0777776(017)
	move 3,(4)
	movei 4,0777777(017)
	move 4,(4)
	pushj 17,dsh_link_node
	move 4,1
	jumpn 1,%L252
	movei 4,0
%L252:
	move 1,4
	move 010,0777773(017)
	move 011,0777774(017)
	move 012,0777775(017)
	sub 017,[6,,6]
	popj 17,

dsh_parse_def:
	add 017,[6,,6]
	movem 010,0777773(017)
	movem 011,0777774(017)
	movem 012,0777775(017)
	move 010,1
	move 011,2
	move 012,6(1)
	movei 6,015
	movem 6,0777776(017)
	pushj 17,pf_next
	skipn 3(010)
	jrst %L264
	ldb 4,[POINT 4,@(010),17]
	cain 4,1
	jrst %L263
%L264:
	move 1,010
	hrroi 2,0777772
	movei 3,2
	pushj 17,dsh_mark_error
	move 4,1
	jrst %L262
%L263:
	move 1,010
	pushj 17,pf_reserve
	move 4,1
	jumpn 1,%L262
	move 1,010
	movei 2,0777776(017)
	pushj 17,dsh_take_arg
	hrroi 4,0777773
	jumpn 1,%L262
	move 1,010
	movei 2,015
	pushj 17,dsh_expect_word
	move 4,1
	jumpn 1,%L262
	move 1,010
	movei 2,01000
	movei 3,0777777(017)
	pushj 17,dsh_parse_list
	move 4,1
	jumpn 1,%L262
	move 1,010
	movei 2,011
	pushj 17,dsh_expect_word
	move 4,1
	jumpn 1,%L262
	movei 4,0777777(017)
	move 6,4(010)
	add 6,(4)
	ldb 3,[POINT 5,(6),20]
	addi 3,1
	movem 011,(017)
	move 1,010
	move 2,012
	movei 4,0777776(017)
	move 4,(4)
	pushj 17,pf_finish
	movei 4,0
%L262:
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
	movei 6,017
	movem 6,0777775(017)
	movei 2,023
	pushj 17,dsh_accept_word
	jumpe 1,%L302
	move 1,010
	pushj 17,pf_reserve
	move 4,1
	jumpn 1,%L275
	jrst %L278
%L287:
	ldb 4,[POINT 4,@(010),17]
	caie 4,1
	jrst %L302
	ldb 4,[POINT 5,0777775(017),15]
	cail 4,0
	cail 4,030
	jrst %L302
	move 1,010
	movei 2,0777775(017)
	pushj 17,dsh_take_arg
	hrroi 4,0777773
	jumpn 1,%L275
%L278:
	skipn 3(010)
	jrst %L279
	move 1,(010)
	pushj 17,dsh_record_kw
	caie 1,015
	jrst %L287
%L279:
	movei 012,0777775(017)
	ldb 4,[POINT 5,(012),15]
	jumpn 4,%L288
%L302:
	move 1,010
	hrroi 2,0777772
	movei 3,2
	pushj 17,dsh_mark_error
	move 4,1
	jrst %L275
%L288:
	move 1,010
	movei 2,015
	pushj 17,dsh_expect_word
	move 4,1
	jumpn 1,%L275
	move 1,010
	move 2,[02002000]
	movei 3,0777776(017)
	pushj 17,dsh_parse_list
	move 4,1
	jumpn 1,%L275
	movei 4,0777776(017)
	move 6,4(010)
	add 6,(4)
	ldb 011,[POINT 5,(6),20]
	addi 011,1
	skipn 3(010)
	jrst %L294
	move 1,(010)
	pushj 17,dsh_record_kw
	cain 1,012
	jrst %L294
	move 1,010
	movei 2,0777777(017)
	pushj 17,pf_arm
	move 4,1
	jumpn 1,%L275
	movei 4,0777777(017)
	move 6,4(010)
	add 6,(4)
	ldb 4,[POINT 5,(6),20]
	add 011,4
	movsi 6,0200
	iorm 6,(012)
%L294:
	movem 013,(017)
	move 1,010
	move 2,014
	move 3,011
	movei 4,0777775(017)
	move 4,(4)
	pushj 17,pf_finish
	movei 4,0
%L275:
	move 1,4
	movei 0,010
	hrli 0,0777770(017)
	blt 0,014
	sub 017,[011,,011]
	popj 17,

dsh_parse_case:
	add 017,[6,,6]
	movem 010,0777773(017)
	movem 011,0777774(017)
	movem 012,0777775(017)
	move 010,1
	move 011,2
	move 012,6(1)
	movei 6,016
	movem 6,0777776(017)
	pushj 17,pf_next
	skipn 3(010)
	jrst %L312
	ldb 4,[POINT 4,@(010),17]
	caie 4,1
	jrst %L312
	move 1,010
	pushj 17,pf_reserve
	move 4,1
	jumpn 1,%L303
	move 1,010
	movei 2,0777776(017)
	pushj 17,dsh_take_arg
	hrroi 4,0777773
	jumpn 1,%L303
	move 1,010
	movei 2,017
	pushj 17,dsh_expect_word
	move 4,1
	jumpn 1,%L303
	skipn 3(010)
	jrst %L312
	move 1,(010)
	pushj 17,dsh_record_kw
	caie 1,012
	jrst %L311
%L312:
	move 1,010
	hrroi 2,0777772
	movei 3,2
	pushj 17,dsh_mark_error
	move 4,1
	jrst %L303
%L311:
	move 1,010
	movei 2,0777777(017)
	pushj 17,pf_arm
	move 4,1
	jumpn 1,%L303
	move 1,010
	movei 2,012
	pushj 17,dsh_expect_word
	move 4,1
	jumpn 1,%L303
	movei 4,0777777(017)
	move 6,4(010)
	add 6,(4)
	ldb 3,[POINT 5,(6),20]
	addi 3,1
	movem 011,(017)
	move 1,010
	move 2,012
	movei 4,0777776(017)
	move 4,(4)
	pushj 17,pf_finish
	movei 4,0
%L303:
	move 1,4
	move 010,0777773(017)
	move 011,0777774(017)
	move 012,0777775(017)
	sub 017,[6,,6]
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
	jumpn 1,%L318
	move 1,010
	movei 2,013
	pushj 17,dsh_expect_word
	move 4,1
	jumpn 1,%L318
	movem 011,(017)
	move 1,010
	movei 2,020
	movei 4,0777777(017)
	move 3,(4)
	movei 4,0177777
	pushj 17,dsh_link_node
	move 4,1
	jumpn 1,%L318
	movei 4,0
%L318:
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
	jumpn 1,%L326
	move 1,011
	movei 2,011
	movei 3,012
	pop 017,011
	pop 017,010
	jrst dsh_expect_token
%L326:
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
	skipn 3(1)
	jrst %L329
	pushj 17,dsh_at_stop
	jumpe 1,%L328
%L329:
	move 1,010
	hrroi 2,0777772
	movei 3,1
	movei 0,010
	hrli 0,0777775(017)
	blt 0,013
	sub 017,[4,,4]
	jrst dsh_mark_error
%L328:
	move 012,(010)
	move 1,012
	pushj 17,dsh_record_kw
	sojl 1,%L332	; decrement_and_branch_until_zero
	caile 1,6
	jrst %L332
	jrst @%L341(1)
%L341:
	.word	.333
	.word	.334
	.word	.335
	.word	.336
	.word	.337
	.word	.338
	.word	.339
%L333:
	move 1,010
	move 2,011
	movei 0,010
	hrli 0,0777775(017)
	blt 0,013
	sub 017,[4,,4]
	jrst dsh_parse_if
%L334:
	move 1,010
	move 2,011
	movei 0,010
	hrli 0,0777775(017)
	blt 0,013
	sub 017,[4,,4]
	jrst dsh_parse_for
%L335:
	move 1,010
	move 2,011
	movei 3,011
	jrst %L343
%L336:
	move 1,010
	move 2,011
	movei 3,012
%L343:
	movei 0,010
	hrli 0,0777775(017)
	blt 0,013
	sub 017,[4,,4]
	jrst dsh_parse_loop
%L337:
	move 1,010
	move 2,011
	movei 0,010
	hrli 0,0777775(017)
	blt 0,013
	sub 017,[4,,4]
	jrst dsh_parse_def
%L338:
	move 1,010
	move 2,011
	movei 0,010
	hrli 0,0777775(017)
	blt 0,013
	sub 017,[4,,4]
	jrst dsh_parse_case
%L339:
	move 1,010
	move 2,011
	movei 0,010
	hrli 0,0777775(017)
	blt 0,013
	sub 017,[4,,4]
	jrst dsh_parse_group
%L332:
	ldb 4,[POINT 4,(012),17]
	caie 4,010
	jrst %L342
	move 1,010
	move 2,011
	movei 0,010
	hrli 0,0777775(017)
	blt 0,013
	sub 017,[4,,4]
	jrst dsh_parse_paren_group
%L342:
	move 1,010
	move 2,013
	move 3,011
	movei 0,010
	hrli 0,0777775(017)
	blt 0,013
	sub 017,[4,,4]
	jrst dsh_parse_simple

dsh_parse_pipeline:
	add 017,[6,,6]
	movem 010,0777773(017)
	movem 011,0777774(017)
	movem 012,0777775(017)
	move 010,1
	move 011,2
	move 012,3
	movei 3,0777776(017)
	pushj 17,dsh_parse_command
	move 4,1
	jumpn 1,%L344
	jrst %L347
%L359:
	move 4,1
	jrst %L344
%L347:
	skipn 3(010)
	jrst %L349
	ldb 4,[POINT 4,@(010),17]
	caie 4,4
	jrst %L349
%L357:
	move 1,010
	pushj 17,pf_next
	move 1,010
	move 2,011
	movei 3,0777777(017)
	pushj 17,dsh_parse_command
	jumpn 1,%L359
	movei 4,0777776(017)
	movem 4,(017)
	move 1,010
	movei 2,5
	move 3,(4)
	movei 4,0777777(017)
	move 4,(4)
	pushj 17,dsh_link_node
	move 4,1
	jumpn 1,%L344
	skipn 3(010)
	jrst %L349
	ldb 4,[POINT 4,@(010),17]
	cain 4,4
	jrst %L357
%L349:
	movei 4,0777776(017)
	move 4,(4)
	movem 4,(012)
	movei 4,0
%L344:
	move 1,4
	move 010,0777773(017)
	move 011,0777774(017)
	move 012,0777775(017)
	sub 017,[6,,6]
	popj 17,

dsh_parse_notpipe:
	add 017,[5,,5]
	movem 010,0777774(017)
	movem 011,0777775(017)
	movem 012,0777776(017)
	move 010,1
	move 011,2
	move 012,3
	skipn 3(1)
	jrst %L362
	move 1,(1)
	pushj 17,dsh_record_kw
	caie 1,020
	jrst %L362
	move 1,010
	pushj 17,pf_next
	move 1,010
	move 2,011
	movei 3,0777777(017)
	pushj 17,dsh_parse_pipeline
	move 4,1
	jumpn 1,%L361
	movem 012,(017)
	move 1,010
	movei 2,6
	movei 4,0777777(017)
	move 3,(4)
	movei 4,0177777
	pushj 17,dsh_link_node
	move 4,1
	jumpn 1,%L361
	movei 4,0
	jrst %L361
%L362:
	move 1,010
	move 2,011
	move 3,012
	pushj 17,dsh_parse_pipeline
	move 4,1
%L361:
	move 1,4
	move 010,0777774(017)
	move 011,0777775(017)
	move 012,0777776(017)
	sub 017,[5,,5]
	popj 17,

dsh_parse_andor:
	add 017,[7,,7]
	movei 0,0777772(017)
	hrli 0,010
	blt 0,0777775(017)
	move 011,1
	move 012,2
	move 013,3
	movei 3,0777776(017)
	pushj 17,dsh_parse_notpipe
	move 4,1
	jumpn 1,%L367
	jrst %L370
%L388:
	move 4,1
	jrst %L367
%L370:
	skipn 3(011)
	jrst %L372
%L386:
	move 1,011
	move 2,012
	pushj 17,dsh_at_stop
	jumpn 1,%L372
	move 1,(011)
	pushj 17,dsh_record_kw
	move 010,1
	caie 1,014
	jrst %L377
	movei 010,3
	jrst %L378
%L377:
	caie 1,021
	jrst %L372
	movei 010,4
%L378:
	move 1,011
	pushj 17,pf_next
	move 1,011
	move 2,012
	movei 3,0777777(017)
	pushj 17,dsh_parse_notpipe
	jumpn 1,%L388
	movei 4,0777776(017)
	movem 4,(017)
	move 1,011
	move 2,010
	move 3,(4)
	movei 4,0777777(017)
	move 4,(4)
	pushj 17,dsh_link_node
	move 4,1
	jumpn 1,%L367
	skipe 3(011)
	jrst %L386
%L372:
	movei 4,0777776(017)
	move 4,(4)
	movem 4,(013)
	movei 4,0
%L367:
	move 1,4
	movei 0,010
	hrli 0,0777772(017)
	blt 0,013
	sub 017,[7,,7]
	popj 17,

dsh_parse_list:
	add 017,[7,,7]
	movei 0,0777772(017)
	hrli 0,010
	blt 0,0777775(017)
	move 011,1
	move 012,2
	move 013,3
	skipn 3(1)
	jrst %L392
	ldb 4,[POINT 4,@(1),17]
	cail 4,2
	cail 4,4
	jrst %L392
%L395:
	move 1,011
	pushj 17,pf_next
	skipn 3(011)
	jrst %L392
	ldb 4,[POINT 4,@(011),17]
	cail 4,2
	cail 4,4
	trna
	jrst %L395
%L392:
	skipn 3(011)
	jrst %L397
	move 1,011
	move 2,012
	pushj 17,dsh_at_stop
	jumpe 1,%L396
%L397:
	move 1,011
	hrroi 2,0777772
	movei 3,1
	pushj 17,dsh_mark_error
	move 4,1
	jrst %L390
%L396:
	move 1,011
	move 2,012
	movei 3,0777776(017)
	pushj 17,dsh_parse_andor
	move 4,1
	jumpn 1,%L390
	movei 6,0177777
	movem 6,0777777(017)
	skipn 3(011)
	jrst %L404
	move 3,(011)
	ldb 4,[POINT 4,(3),17]
	cail 4,2
	cail 4,4
	jrst %L404
%L426:
	ldb 010,[POINT 4,(3),17]
	move 1,011
	pushj 17,pf_next
	caie 010,3
	jrst %L407
	movei 4,0777776(017)
	movem 4,(017)
	move 1,011
	movei 2,013
	move 3,(4)
	movei 4,0177777
	pushj 17,dsh_link_node
	move 4,1
	jumpn 1,%L390
%L407:
	move 3,0777777(017)
	caie 3,0177777
	jrst %L410
	movei 4,0777776(017)
	move 4,(4)
	movem 4,0777777(017)
	jrst %L411
%L410:
	movei 4,0777777(017)
	movem 4,(017)
	move 1,011
	movei 2,2
	movei 4,0777776(017)
	move 4,(4)
	pushj 17,dsh_link_node
	move 4,1
	jumpn 1,%L390
%L411:
	skipn 3(011)
	jrst %L415
	ldb 4,[POINT 4,@(011),17]
	cail 4,2
	cail 4,4
	jrst %L415
%L418:
	move 1,011
	pushj 17,pf_next
	skipn 3(011)
	jrst %L415
	ldb 4,[POINT 4,@(011),17]
	cail 4,2
	cail 4,4
	trna
	jrst %L418
%L415:
	skipn 3(011)
	jrst %L404
	move 1,011
	move 2,012
	pushj 17,dsh_at_stop
	jumpn 1,%L404
	move 1,011
	move 2,012
	movei 3,0777776(017)
	pushj 17,dsh_parse_andor
	move 4,1
	jumpn 1,%L390
	skipn 3(011)
	jrst %L404
	move 3,(011)
	ldb 4,[POINT 4,(3),17]
	cail 4,2
	cail 4,4
	trna
	jrst %L426
%L404:
	skipn 3(011)
	jrst %L428
	move 1,011
	move 2,012
	pushj 17,dsh_at_stop
	jumpe 1,%L427
%L428:
	movei 2,0777777(017)
	move 3,(2)
	caie 3,0177777
	jrst %L431
	movei 4,0777776(017)
	move 4,(4)
	movem 4,(2)
	jrst %L427
%L431:
	movei 6,0777776(017)
	camn 3,(6)
	jrst %L427
	move 4,4(011)
	add 4,3
	move 4,(4)
	andi 4,037
	caie 4,2
	jrst %L435
	move 4,(2)
	subi 4,1
	camn 4,(6)
	jrst %L427
%L435:
	movem 2,(017)
	move 1,011
	movei 2,2
	move 4,(6)
	pushj 17,dsh_link_node
	move 4,1
	jumpn 1,%L390
%L427:
	movei 4,0777777(017)
	move 4,(4)
	movem 4,(013)
	movei 4,0
%L390:
	move 1,4
	movei 0,010
	hrli 0,0777772(017)
	blt 0,013
	sub 017,[7,,7]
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
	jumpe 1,%L447
	jumpe 3,%L447
	jumpe 015,%L447
	jumpe 014,%L447
	jumpe 4,%L447
	cail 4,0
	cail 4,01021
	jrst %L447
	move 6,0777753(017)
	cail 6,0
	cail 6,021
	trna
	jrst %L446
%L447:
	seto 1,
	jrst %L445
%L446:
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
	jumpn 011,%L448
	movei 011,0777764(017)
	move 1,011
	pushj 17,pf_reserve
	move 010,1
	jumpn 1,%L460
	movem 015,(017)
	move 1,011
	movei 2,0
	movei 3,1
	movei 4,0
	pushj 17,pf_finish
	jrst %L452
%L448:
	movei 1,0777764(017)
	movei 2,0
	move 3,015
	pushj 17,dsh_parse_list
	move 010,1
%L452:
	jumpe 010,%L454
%L460:
	move 1,010
	jrst %L445
%L454:
	skipn 0777767(017)
	jrst %L455
	movei 1,0777764(017)
	hrroi 2,0777772
	movei 3,0
	pushj 17,dsh_mark_error
	jrst %L445
%L455:
	skipn 0777751(017)
	jrst %L457
	move 7,0777776(017)
	move 6,0777751(017)
	movem 7,(6)
%L457:
	skipn 0777750(017)
	jrst %L458
	move 7,0777774(017)
	move 6,0777750(017)
	movem 7,(6)
%L458:
	skipn 0777747(017)
	jrst %L459
	move 7,0777772(017)
	move 6,0777747(017)
	movem 7,(6)
%L459:
	movei 1,0
%L445:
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
	jumpe 4,%L461
	move 3,(4)
	caie 3,1
	jrst %L464
	move 6,5(4)
	movem 6,(017)
	move 6,6(4)
	movem 6,0777777(017)
	move 1,1(4)
	move 2,2(4)
	move 3,3(4)
	move 4,4(4)
	pushj 17,dsh_ovl_lex_v63
	jrst %L461
%L464:
	caie 3,2
	jrst %L465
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
	jrst %L461
%L465:
	seto 1,
%L461:
	sub 017,[7,,7]
	popj 17,


	.entry dsh_parse_entry_v8
