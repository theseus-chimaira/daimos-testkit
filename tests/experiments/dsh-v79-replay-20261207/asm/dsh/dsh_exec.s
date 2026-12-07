	.abi native71
	.text
ir58_arg:
	push 017,010
	push 017,011
	move 011,2
	move 3,1
	addi 3,1
	ldb 4,[POINT 10,(1),30]
	move 010,3
	sub 010,4
	subi 011,1
	camn 011,[-1]
	jrst %L9
%L7:
	move 1,010
	pushj 17,dsh_record_words
	add 010,1
	subi 011,1
	came 011,[-1]
	jrst %L7
%L9:
	move 1,010
	pop 017,011
	pop 017,010
	popj 17,

dsh_find_function:
	add 017,[4,,4]
	movei 0,0777775(017)
	hrli 0,010
	blt 0,(017)
	move 013,1
	movei 012,0
	movei 011,dsh_functions
	movei 010,0
%L19:
	skipn dsh_functions+1(010)
	jrst %L13
	move 1,013
	move 2,dsh_functions(010)
	pushj 17,dsh_s6_equal_record
	move 4,011
	jumpn 1,%L10
%L13:
	addi 011,3
	addi 010,3
	addi 012,1
	cail 012,0
	cail 012,4
	trna
	jrst %L19
	movei 4,0
%L10:
	move 1,4
	movei 0,010
	hrli 0,0777775(017)
	blt 0,013
	sub 017,[4,,4]
	popj 17,

dsh_define_function:
	add 017,[030,,030]
	movem 016,0777751(017)
	movei 0,0777752(017)
	hrli 0,010
	blt 0,0777757(017)
	setzm 0777777(017)
	setzm (017)
	movem 1,0777774(017)
	move 012,2
	ldb 4,[POINT 5,(2),15]
	jumpe 4,%L72
	move 1,2
	movei 2,0
	pushj 17,pf62_child
	jumpe 1,%L72
	move 1,012
	movei 2,0
	pushj 17,ir58_arg
	move 2,1
	movei 014,0777760(017)
	move 1,014
	pushj 17,dsh_s6_from_counted
	movei 3,2
	jumpn 1,%L22
	jrst %L25
%L70:
	move 015,010
	movei 6,1
	movem 6,0777776(017)
	move 013,2(013)
	movem 013,0777775(017)
	jrst %L29
%L25:
	setzm 0777776(017)
	setzb 015,0777775(017)
	setzb 010,011
%L37:
	skipn dsh_functions+1(011)
	jrst %L30
	movei 013,dsh_functions(011)
	move 1,014
	move 2,dsh_functions(011)
	pushj 17,dsh_s6_equal_record
	jumpn 1,%L70
%L30:
	addi 011,3
	addi 010,1
	cail 010,0
	cail 010,4
	trna
	jrst %L37
%L29:
	move 1,012
	movei 2,0
	pushj 17,pf62_child
	ldb 016,[POINT 5,(1),20]
	ldb 013,[POINT 10,(1),30]
	move 014,1
	addi 014,1
	sub 014,013
	move 4,dsh_function_nodes_used
	sub 4,0777775(017)
	add 4,016
	tlc 4,0400000
	movei 3,2
	camle 4,[-0377777777770]
	jrst %L22
	movei 010,0
	movei 3,dsh_functions+1
	skipn 0777776(017)
	jrst %L47
	movei 3,2
	move 7,0777774(017)
	skipe 0144(7)
	jrst %L22
	jrst %L48
%L71:
	move 015,010
	movei 6,1
	movem 6,0777776(017)
	jrst %L41
%L47:
	move 4,(3)
	addi 3,3
	jumpe 4,%L71
	addi 010,1
	cail 010,0
	cail 010,4
	trna
	jrst %L47
%L41:
	movei 3,2
	skipn 0777776(017)
	jrst %L22
%L48:
	move 011,0777760(017)
	addi 011,5
	move 7,011
	move 6,011
	lsh 6,-43
	tlz 7,0400000
	divi 6,6
	movem 6,0777777(017)
	movem 7,(017)
	move 011,0777777(017)
	addi 011,1
	move 1,013
	add 1,011
	pushj 17,dsh_heap_alloc
	move 012,1
	movei 3,2
	jumpe 1,%L22
	movei 010,0
	move 2,013
	tlc 2,0400000
	camge 2,[-0377777777777]
	jrst %L69
	move 3,1
	move 1,014
%L56:
	move 7,(1)
	movem 7,(3)
	addi 1,1
	addi 3,1
	aos 4,010
	tlc 4,0400000
	camge 4,2
	jrst %L56
%L69:
	move 010,012
	add 010,013
	movei 1,0777760(017)
	move 2,010
	move 3,011
	pushj 17,dsh_s6_pack
	jumpe 1,%L58
	move 1,012
	pushj 17,dsh_heap_free
%L72:
	movei 3,2
	jrst %L22
%L58:
	skipn 0777775(017)
	jrst %L63
	move 4,015
	lsh 4,1
	add 4,015
	move 1,dsh_functions+1(4)
	pushj 17,dsh_heap_free
%L63:
	move 4,015
	lsh 4,1
	add 4,015
	movem 010,dsh_functions(4)
	movem 012,dsh_functions+1(4)
	movem 016,dsh_functions+2(4)
	move 4,dsh_function_nodes_used
	sub 4,0777775(017)
	add 4,016
	movem 4,dsh_function_nodes_used
	movei 3,0
%L22:
	move 1,3
	move 016,0777751(017)
	movei 0,010
	hrli 0,0777752(017)
	blt 0,015
	sub 017,[030,,030]
	popj 17,

dsh_exec_function:
	add 017,[5,,5]
	movei 0,0777774(017)
	hrli 0,010
	blt 0,(017)
	move 010,1
	skipl 6,0144(1)
	cail 6,3
	jrst %L75
	jumpn 3,%L74
%L75:
	movei 1,2
	jrst %L73
%L74:
	move 014,0133(1)
	move 011,0131(1)
	move 013,0132(1)
	move 012,0130(1)
	move 6,0777772(017)
	movem 6,0130(1)
	setzm 0131(1)
	addi 4,1
	movem 4,0132(1)
	subi 3,1
	movem 3,0133(1)
	aos 0144(1)
	setzm 0142(1)
	setzm 0143(1)
	move 2,(2)
	subi 2,1
	pushj 17,dsh_exec_node
	skipn 0142(010)
	jrst %L76
	move 1,0143(010)
	setzm 0142(010)
%L76:
	sos 0144(010)
	movem 011,0131(010)
	movem 013,0132(010)
	movem 012,0130(010)
	movem 014,0133(010)
%L73:
	movei 0,010
	hrli 0,0777774(017)
	blt 0,014
	sub 017,[5,,5]
	popj 17,

dsh_copy_range:
	add 017,[4,,4]
	movei 0,0777775(017)
	hrli 0,010
	blt 0,(017)
	move 013,1
	move 012,2
	move 010,3
	move 011,4
	pushj 17,dsh_s6_clear
	move 4,010
	tlc 4,0400000
	tlc 011,0400000
	caml 4,011
	jrst %L85
%L83:
	move 1,012
	move 2,010
	pushj 17,dsh_s6_get
	move 2,1
	move 1,013
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L77
	aos 4,010
	tlc 4,0400000
	camge 4,011
	jrst %L83
%L85:
	movei 4,0
%L77:
	move 1,4
	movei 0,010
	hrli 0,0777775(017)
	blt 0,013
	sub 017,[4,,4]
	popj 17,

dsh_find_equal:
	push 017,010
	push 017,011
	move 010,1
	movei 011,0
	skipl 6,(1)
	cail 6,1
	trna
	jrst %L94
%L92:
	move 1,010
	move 2,011
	pushj 17,dsh_s6_get
	move 4,011
	cain 1,075
	jrst %L86
	aos 3,011
	tlc 3,0400000
	move 4,(010)
	tlc 4,0400000
	camge 3,4
	jrst %L92
%L94:
	seto 4,
%L86:
	move 1,4
	pop 017,011
	pop 017,010
	popj 17,

dsh_split_assignment:
	push 017,010
	push 017,011
	push 017,012
	move 011,1
	move 010,2
	move 012,4
	move 1,3
	move 2,011
	movei 3,0
	move 4,010
	pushj 17,dsh_copy_range
	jumpn 1,%L97
	addi 010,1
	move 1,012
	move 2,011
	move 3,010
	move 4,(011)
	pushj 17,dsh_copy_range
	movei 4,0
	jumpe 1,%L95
%L97:
	seto 4,
%L95:
	move 1,4
	pop 017,012
	pop 017,011
	pop 017,010
	popj 17,

dsh_parse_octal:
	add 017,[2,,2]
	movem 010,0777777(017)
	move 010,2
	move 2,(1)
	seto 4,
	cail 2,0
	cail 2,4
	jrst %L98
	addi 1,1
	movei 6,0777
	movem 6,(017)
	movei 3,0
	movei 4,010
	pushj 17,u_s6_uint
	seto 4,
	jumpl 1,%L98
	movem 1,(010)
	movei 4,0
%L98:
	move 1,4
	move 010,0777777(017)
	sub 017,[2,,2]
	popj 17,

dsh_parse_uint:
	add 017,[2,,2]
	movem 010,0777777(017)
	move 4,1
	move 6,2
	move 010,3
	addi 1,1
	move 7,[01177777]
	movem 7,(017)
	move 2,(4)
	move 3,6
	movei 4,012
	pushj 17,u_s6_uint
	seto 4,
	jumpl 1,%L103
	movem 1,(010)
	movei 4,0
%L103:
	move 1,4
	move 010,0777777(017)
	sub 017,[2,,2]
	popj 17,

dsh_builtin_source:
	add 017,[4,,4]
	movei 0,0777775(017)
	hrli 0,010
	blt 0,(017)
	move 010,1
	move 4,2
	tlc 4,0400000
	movei 6,2
	camg 4,[-0377777777777]
	jrst %L107
	move 013,0133(1)
	move 011,0131(1)
	move 012,0132(1)
	camg 4,[-0377777777776]
	jrst %L109
	setzm 0131(1)
	move 6,3
	addi 6,2
	movem 6,0132(1)
	subi 2,2
	movem 2,0133(1)
%L109:
	move 2,1(3)
	pushj 17,dsh_execute_counted_file
	movem 011,0131(010)
	movem 012,0132(010)
	movem 013,0133(010)
	move 6,1
%L107:
	move 1,6
	movei 0,010
	hrli 0,0777775(017)
	blt 0,013
	sub 017,[4,,4]
	popj 17,

dsh_alias_find:
	push 017,010
	push 017,011
	push 017,012
	move 010,1
	move 012,2
	movei 011,0
	addi 010,0100
%L120:
	move 2,(010)
	addi 010,1
	jumpe 2,%L113
	move 1,012
	pushj 17,dsh_s6_equal
	jumpn 1,%L112
%L113:
	addi 011,1
	cail 011,0
	cail 011,010
	trna
	jrst %L120
%L112:
	move 1,011
	pop 017,012
	pop 017,011
	pop 017,010
	popj 17,

names%0:
	.long	9931380
	.long	2276
	.long	211316
	.long	901462388
	.long	40680750260
	.long	901127403
	.long	866294196
	.long	13260900
	.long	55563462885
	.long	14
	.long	54321700014
	.long	11204787
	.long	14555764
	.long	2471
	.long	2215
	.long	565352563
dsh_builtin_id:
	move 5,(1)
	caie 5,7
	jrst %L123
	move 6,1(1)
	came 6,[-0122136232637]
	jrst %L137
	move 4,2(1)
	lsh 4,-036
	movei 1,020
	cain 4,063
	jrst %L122
	jrst %L137
%L123:
	cail 5,1
	cail 5,7
	jrst %L137
	move 3,1(1)
	move 2,3
	lsh 2,-036
	movei 4,6
	move 6,4
	sub 6,5
	muli 6,6
	trne 6,1
	tloa 7,0400000
	tlz 7,0400000
	movn 4,7
	lsh 3,0(4)
	movei 6,0
	jumpe 2,%L137
%L133:
	move 1,6
	camn 3,names%0(6)
	jrst %L122
	addi 6,1
	cail 6,0
	cail 6,020
	trna
	jrst %L133
%L137:
	seto 1,
%L122:
	popj 17,

dsh_builtin_counted:
	add 017,[074,,074]
	movem 016,0777705(017)
	movei 0,0777706(017)
	hrli 0,010
	blt 0,0777713(017)
	setzb 011,012
	move 013,1
	move 010,2
	move 016,4
	movei 014,1
	move 6,2
	tlc 6,0400000
	movem 6,0777777(017)
	camge 6,[-0377777777776]
	jrst %L140
	move 015,3
	addi 015,1
	movei 6,014
	movem 6,(017)
%L153:
	movei 1,0777714(017)
	subi 1,014
	add 1,(017)
	move 2,(015)
	addi 015,1
	pushj 17,dsh_s6_from_counted
	jumpn 1,%L412
	movei 6,014
	addm 6,(017)
	aos 4,014
	tlc 4,0400000
	caml 4,0777777(017)
	jrst %L140
	camg 4,[-0377777777776]
	jrst %L153
%L140:
	jumpl 016,%L404
	caile 016,020
	jrst %L404
	jrst @%L405(016)
%L405:
	.word	.156
	.word	.167
	.word	.186
	.word	.222
	.word	.229
	.word	.275
	.word	.288
	.word	.303
	.word	.404
	.word	.404
	.word	.156
	.word	.326
	.word	.331
	.word	.331
	.word	.331
	.word	.334
	.word	.393
%L156:
	cail 010,0
	cail 010,3
	jrst %L412
	caie 016,012
	jrst %L157
	skipn 0144(013)
	jrst %L412
%L157:
	move 6,0134(013)
	movem 6,0777774(017)
	caie 010,2
	jrst %L159
	movei 1,0777714(017)
	movei 2,0
	movei 3,0777774(017)
	pushj 17,dsh_parse_uint
	movei 6,2
	jumpn 1,%L138
%L159:
	movei 4,0777774(017)
	move 1,(4)
	andi 1,0377
	movem 1,(4)
	caie 016,012
	jrst %L166
	movei 6,1
	movem 6,0142(013)
	movem 1,0143(013)
	jrst %L415
%L166:
	movei 6,1
	movem 6,0140(013)
	movem 1,0141(013)
	jrst %L401
%L167:
	caie 010,2
	jrst %L212
	movei 1,0777714(017)
	movei 2,dsh_transient_v43
	movei 3,022
	pushj 17,dsh_s6_pack
	jumpn 1,%L212
	movei 1,dsh_transient_v43
	pushj 17,dsys_chdir
	movei 6,0
	jumpe 1,%L138
	jrst %L212
%L186:
	cain 010,2
	jrst %L188
	caie 010,3
	jrst %L189
	movei 3,0777714(017)
	move 1,013
	move 2,3
	addi 3,014
	jrst %L417
%L189:
	movei 6,2
	caie 010,1
	jrst %L138
	movei 014,0
%L221:
	movei 010,0777744(017)
	movei 011,0777760(017)
	move 1,013
	move 2,014
	move 3,010
	move 4,011
	pushj 17,dsh_var_at
	movei 6,1
	jumpl 1,%L138
	jumpe 1,%L201
	movei 1,1
	move 2,010
	pushj 17,dsh_s6_put
	jumpn 1,%L212
	movei 1,1
	movei 2,075
	pushj 17,u_putc
	jumpn 1,%L212
	movei 1,1
	move 2,011
	pushj 17,dsh_s6_put
	jumpn 1,%L212
	movei 1,1
	pushj 17,u_crlf
	jumpe 1,%L201
%L212:
	movei 6,1
	jrst %L138
%L201:
	addi 014,1
	movei 6,0
	cail 014,0
	cail 014,0100
	jrst %L138
	jrst %L221
%L222:
	caie 010,2
	jrst %L223
	move 1,013
	movei 2,0777714(017)
	pushj 17,dsh_var_unset
	skipe 1
	movei 1,1
	jrst %L415
%L223:
	movei 1,2
	jrst %L415
%L229:
	movei 6,2
	caie 010,2
	jrst %L138
%L188:
	movei 012,0777714(017)
	move 1,012
	pushj 17,dsh_find_equal
	move 2,1
	jumpl 1,%L235
	cain 016,2
	jumpe 1,%L412
	movei 010,0777744(017)
	movei 011,0777760(017)
	move 1,012
	move 3,010
	move 4,011
	pushj 17,dsh_split_assignment
	jumpn 1,%L412
	movei 6,4
	came 016,6
	tdza 4,4
	movei 4,1
	move 1,013
	move 2,010
	move 3,011
	jrst %L416
%L235:
	movei 6,2
	cain 016,2
	jrst %L138
	move 1,013
	move 2,012
	pushj 17,dsh_var_get
	move 010,1
	movei 011,0777760(017)
	move 1,011
	pushj 17,dsh_s6_clear
	jumpe 010,%L264
	move 1,011
	move 2,010
	pushj 17,dsh_s6_copy
%L264:
	move 1,013
	move 2,012
	move 3,011
	movei 4,1
	jrst %L416
%L275:
	caie 010,1
	jrst %L276
	movei 1,031
	movei 2,0
	pushj 17,dsys_procctl
	move 010,1
	movei 6,1
	jumpl 1,%L138
	movei 1,031
	move 2,010
	pushj 17,dsys_procctl
	movei 011,0
	movei 1,1
	move 2,010
	movei 3,3
	pushj 17,u_put_octal
	jumpn 1,%L279
	movei 1,1
	pushj 17,u_crlf
	jumpe 1,%L278
%L279:
	movei 011,1
%L278:
	move 6,011
	jrst %L138
%L276:
	caie 010,2
	jrst %L412
	movei 1,0777714(017)
	movei 2,0777775(017)
	pushj 17,dsh_parse_octal
	jumpn 1,%L412
	movei 4,0777775(017)
	move 2,(4)
	andi 2,0777
	movei 1,031
	pushj 17,dsys_procctl
	move 6,1
	lsh 6,-043
	jrst %L138
%L288:
	movei 6,2
	cail 010,0
	cail 010,3
	jrst %L138
	movei 6,1
	movem 6,0777776(017)
	caie 010,2
	jrst %L290
	movei 1,0777714(017)
	movei 2,0
	movei 3,0777776(017)
	pushj 17,dsh_parse_uint
	movei 6,2
	jumpn 1,%L138
%L290:
	movei 7,0777776(017)
	move 2,(7)
	move 3,2
	tlc 3,0400000
	move 1,0133(013)
	move 4,1
	tlc 4,0400000
	movei 6,1
	camle 3,4
	jrst %L138
	jumpe 2,%L401
	skipn 0131(013)
	jrst %L299
	move 011,2
	muli 011,014
	trne 011,1
	tloa 012,0400000
	tlz 012,0400000
	addm 012,0131(013)
	jrst %L301
%L299:
	move 7,(7)
	addm 7,0132(013)
%L301:
	movei 4,0777776(017)
	sub 1,(4)
	movem 1,0133(013)
	jrst %L401
%L303:
	movei 6,2
	caie 010,2
	jrst %L138
	movei 010,0777760(017)
	move 1,010
	pushj 17,dsh_s6_clear
%L307:
	movei 1,0
	pushj 17,dsys_readchar
	move 2,1
	camn 1,[-2]
	jrst %L307
	movei 6,1
	jumpl 1,%L138
	cain 1,015
	jrst %L308
	cain 1,012
	jrst %L308
	cail 1,0141
	cail 1,0173
	jrst %L314
	subi 2,040
%L314:
	cail 2,040
	cail 2,0140
	jrst %L307
	move 1,010
	pushj 17,dsh_s6_append
	movei 6,1
	jumpn 1,%L138
	jrst %L307
%L308:
	move 1,013
	movei 2,0777714(017)
	movei 3,0777760(017)
%L417:
	movei 4,0
%L416:
	pushj 17,dsh_var_set
	skipe 6,1
	movei 6,1
	jrst %L138
%L326:
	move 1,013
	move 2,010
	movei 3,0777714(017)
	pushj 17,dsh_builtin_jobs
	jrst %L415
%L331:
	move 1,013
	move 2,010
	movei 3,0777714(017)
	move 4,016
	pushj 17,dsh_builtin_job_control
%L415:
	move 6,1
	jrst %L138
%L334:
	caie 010,1
	jrst %L335
	movei 014,0
	move 010,013
%L349:
	skipn 2,0100(010)
	jrst %L338
	movei 1,1
	pushj 17,dsh_s6_put
	movei 1,1
	movei 2,075
	pushj 17,u_putc
	move 2,0100(010)
	addi 2,014
	movei 1,1
	pushj 17,dsh_s6_put
	movei 1,1
	pushj 17,u_crlf
%L338:
	addi 010,1
	addi 014,1
	movei 6,0
	cail 014,0
	cail 014,010
	jrst %L138
	jrst %L349
%L335:
	caie 010,2
	jrst %L412
	movei 010,0777714(017)
	move 1,010
	pushj 17,dsh_find_equal
	move 2,1
	jumple 1,%L412
	movei 011,0777744(017)
	movei 012,0777760(017)
	move 1,010
	move 3,011
	move 4,012
	pushj 17,dsh_split_assignment
	movei 6,2
	jumpn 1,%L138
	move 1,013
	move 2,011
	pushj 17,dsh_alias_find
	move 014,1
	caie 1,010
	jrst %L371
	movei 014,0
	move 3,013
	addi 3,0100
%L377:
	move 4,(3)
	addi 3,1
	jumpe 4,%L373
	addi 014,1
	cail 014,0
	cail 014,010
	trna
	jrst %L377
%L373:
	movei 6,1
	cain 014,010
	jrst %L138
	move 010,013
	add 010,014
	movei 1,030
	pushj 17,dsh_heap_alloc
	movem 1,0100(010)
	movei 6,1
	jumpe 1,%L138
%L371:
	move 010,013
	add 010,014
	move 1,0100(010)
	move 2,011
	pushj 17,dsh_s6_copy
	move 1,0100(010)
	addi 1,014
	move 2,012
	pushj 17,dsh_s6_copy
	jrst %L401
%L393:
	movei 6,2
	caie 010,2
	jrst %L138
	move 1,013
	movei 2,0777714(017)
	pushj 17,dsh_alias_find
	move 014,1
	cain 1,010
	jrst %L401
	move 010,013
	add 010,1
	move 1,0100(010)
	pushj 17,dsh_heap_free
	setzm 0100(010)
%L401:
	movei 6,0
	jrst %L138
%L412:
	movei 6,2
	jrst %L138
%L404:
	seto 6,
%L138:
	move 1,6
	move 016,0777705(017)
	movei 0,010
	hrli 0,0777706(017)
	blt 0,015
	sub 017,[074,,074]
	popj 17,

dsh_execute_file_with_script:
	add 017,[032,,032]
	movei 0,0777747(017)
	hrli 0,010
	blt 0,0777752(017)
	move 011,1
	move 012,3
	move 1,2
	movei 2,0
	pushj 17,dsys_open
	move 010,1
	movei 1,1
	jumpl 010,%L418
	movei 013,0777753(017)
	move 1,013
	move 2,010
	pushj 17,u_text_open_fd
	jumpe 1,%L420
	move 1,010
	pushj 17,dsys_close
	movei 1,1
	jrst %L418
%L444:
	movei 010,1
	jrst %L424
%L445:
	movei 010,2
	jrst %L424
%L420:
	move 1,012
	pushj 17,dsh_script_init
	setzb 010,0777777(017)
%L423:
	move 1,013
	pushj 17,dsh_read_line
	camn 1,[-1]
	jrst %L424
	jumpl 1,%L444
	setzm 0777776(017)
	movei 4,0777776(017)
	movem 4,(017)
	move 1,011
	move 2,012
	movei 3,dsh_transient_v43
	movei 4,0777777(017)
	pushj 17,dsh_script_feed
	move 010,1
	jumpn 1,%L445
	movei 4,0777777(017)
	move 4,(4)
	movem 4,0134(011)
	skipn 0140(011)
	jrst %L423
%L424:
	jumpn 010,%L437
	skipe 0140(011)
	jrst %L437
	move 1,011
	move 2,012
	movei 3,0777777(017)
	pushj 17,dsh_script_finish
	jumpn 1,%L440
	movei 4,0777777(017)
	move 010,(4)
	jrst %L437
%L440:
	movei 010,2
%L437:
	move 1,012
	pushj 17,dsh_script_init
	move 1,013
	pushj 17,u_text_close
	move 1,010
%L418:
	movei 0,010
	hrli 0,0777747(017)
	blt 0,013
	sub 017,[032,,032]
	popj 17,

dsh_execute_file_outer:
	add 017,[4,,4]
	setzm 0777775(017)
	setzm 0777776(017)
	setzm 0777777(017)
	setzm (017)
	movei 3,0777775(017)
	pushj 17,dsh_execute_file_with_script
	sub 017,[4,,4]
	popj 17,

dsh_execute_counted_file:
	skipe 3,dsh_script_workspace
	jrst dsh_execute_file_with_script
	jrst dsh_execute_file_outer

	.globl	dsh_execute_file
dsh_execute_file:
	push 017,010
	move 010,1
	move 1,2
	movei 2,dsh_transient_v43
	movei 3,022
	pushj 17,dsh_s6_pack
	jumpn 1,%L465
	move 1,010
	movei 2,dsh_transient_v43
	pop 017,010
	jrst dsh_execute_counted_file
%L465:
	movei 1,1
	pop 017,010
	popj 17,

	.globl	dsh_script_workspace_set
dsh_script_workspace_set:
	movem 1,dsh_script_workspace
	popj 17,

dsh_append_record:
	add 017,[5,,5]
	movei 0,0777774(017)
	hrli 0,010
	blt 0,(017)
	move 011,1
	move 014,2
	move 010,3
	move 012,4
	move 1,4
	pushj 17,dsh_record_words
	move 013,1
	move 4,1
	add 4,(010)
	seto 1,
	caile 4,0300
	jrst %L467
	camle 4,014
	jrst %L469
	add 011,(010)
	move 1,012
	move 2,011
	pushj 17,dsh_record_copy
%L469:
	addm 013,(010)
	movei 1,0
%L467:
	movei 0,010
	hrli 0,0777774(017)
	blt 0,014
	sub 017,[5,,5]
	popj 17,

dsh_append_path:
	push 017,010
	push 017,011
	move 5,1
	move 011,3
	move 1,4
	move 6,(4)
	addi 6,5
	move 3,6
	move 4,3
	ash 3,-43
	divi 3,6
	move 010,3
	aos 3,010
	add 3,(011)
	seto 4,
	caile 3,0300
	jrst %L472
	camle 3,2
	jrst %L474
	add 5,(011)
	move 2,5
	move 3,010
	pushj 17,dsh_s6_pack
	seto 4,
	jumpn 1,%L472
%L474:
	addm 010,(011)
	movei 4,0
%L472:
	move 1,4
	pop 017,011
	pop 017,010
	popj 17,

dsh_append_env_record:
	add 017,[012,,012]
	movem 016,0777767(017)
	movei 0,0777770(017)
	hrli 0,010
	blt 0,0777775(017)
	setzb 010,011
	move 014,1
	movem 2,0777776(017)
	move 013,3
	move 3,(4)
	ldb 012,[POINT 7,3,17]
	lsh 3,-031
	andi 3,0177
	move 5,012
	add 5,3
	addi 5,1
	hrrz 2,(4)
	caile 012,0100
	jrst %L481
	caile 3,0100
	jrst %L481
	caig 5,0146
	jumpn 2,%L480
%L481:
	seto 1,
	jrst %L477
%L480:
	move 6,5
	addi 6,5
	move 015,6
	move 016,015
	ash 015,-43
	divi 015,6
	move 7,016
	move 4,015
	add 4,(013)
	addi 4,1
	seto 1,
	caile 4,0300
	jrst %L477
	camle 4,0777776(017)
	jrst %L483
	move 4,014
	add 4,(013)
	movem 5,(4)
	move 014,4
	addi 014,1
	move 010,012
	addi 010,5
	move 6,010
	move 7,6
	ash 6,-43
	divi 6,6
	move 010,6
	move 011,7
	move 7,2
	add 7,010
	movem 7,(017)
	movem 3,0777777(017)
	move 1,014
	move 3,012
	movei 4,035
	pushj 17,u_s6_join
%L483:
	move 4,015
	add 4,(013)
	addi 4,1
	movem 4,(013)
	movei 1,0
%L477:
	move 016,0777767(017)
	movei 0,010
	hrli 0,0777770(017)
	blt 0,015
	sub 017,[012,,012]
	popj 17,

dsh_build_run:
	add 017,[010,,010]
	movem 016,0777771(017)
	movei 0,0777772(017)
	hrli 0,010
	blt 0,0777777(017)
	move 011,1
	move 013,2
	move 015,3
	move 016,0777767(017)
	movei 6,6
	movem 6,(017)
	movei 3,(017)
	pushj 17,dsh_append_path
	seto 3,
	jumpn 1,%L488
	movei 012,0
	caml 012,016
	jrst %L519
	move 010,0777766(017)
%L499:
	move 1,011
	move 2,013
	movei 3,(017)
	move 4,(010)
	addi 010,1
	pushj 17,dsh_append_record
	seto 3,
	jumpn 1,%L488
	addi 012,1
	camge 012,016
	jrst %L499
%L519:
	setzb 014,012
	move 010,015
%L511:
	move 4,(010)
	and 4,[0200000000000]
	jumpe 4,%L502
	move 1,011
	move 2,013
	movei 3,(017)
	move 4,010
	pushj 17,dsh_append_env_record
	seto 3,
	jumpn 1,%L488
	addi 014,1
%L502:
	addi 010,1
	addi 012,1
	caig 012,077
	jrst %L511
	movei 2,(017)
	move 4,(017)
	addi 4,3
	seto 3,
	caile 4,0300
	jrst %L488
	move 3,4
	camle 4,013
	jrst %L488
	move 4,011
	add 4,(2)
	move 6,0777765(017)
	andi 6,017
	movem 6,(4)
	aos (2)
	move 3,011
	add 3,(2)
	move 4,0777764(017)
	andi 4,017
	tlo 4,1
	movem 4,(3)
	aos (2)
	move 4,011
	add 4,(2)
	move 6,[02000002]
	movem 6,(4)
	aos (2)
	hrrz 4,(2)
	tlo 4,2
	movem 4,(011)
	move 6,0777763(017)
	movem 6,1(011)
	move 6,0777762(017)
	movem 6,2(011)
	movei 6,3
	movem 6,3(011)
	movem 016,4(011)
	movem 014,5(011)
	move 3,(2)
%L488:
	move 1,3
	move 016,0777771(017)
	movei 0,010
	hrli 0,0777772(017)
	blt 0,015
	sub 017,[010,,010]
	popj 17,

dsh_launch_path:
	add 017,[024,,024]
	movem 016,0777755(017)
	movei 0,0777756(017)
	hrli 0,010
	blt 0,0777763(017)
	move 015,1
	move 012,2
	move 013,3
	move 014,4
	move 016,0777753(017)
	movei 011,dsh_transient_v43
	movem 3,(017)
	movem 4,0777777(017)
	movem 016,0777776(017)
	move 6,0777752(017)
	movem 6,0777775(017)
	move 6,0777751(017)
	movem 6,0777774(017)
	move 6,0777750(017)
	movem 6,0777773(017)
	move 1,011
	movei 2,060
	move 3,015
	move 4,012
	pushj 17,dsh_build_run
	move 010,1
	movei 4,2
	jumpl 1,%L524
	cail 1,0
	cail 1,061
	trna
	jrst %L529
	pushj 17,dsh_heap_alloc
	move 011,1
	movei 4,2
	jumpe 1,%L524
	movem 013,(017)
	movem 014,0777777(017)
	movem 016,0777776(017)
	move 6,0777752(017)
	movem 6,0777775(017)
	move 6,0777751(017)
	movem 6,0777774(017)
	move 6,0777750(017)
	movem 6,0777773(017)
	move 2,010
	move 3,015
	move 4,012
	pushj 17,dsh_build_run
	camn 1,010
	jrst %L529
	move 1,011
	pushj 17,dsh_heap_free
	movei 4,2
	jrst %L524
%L529:
	move 1,011
	pushj 17,dsys_run
	move 010,1
	camn 011,[dsh_transient_v43]
	jrst %L533
	move 1,011
	pushj 17,dsh_heap_free
%L533:
	jumpge 010,%L537
	move 1,012
	movei 2,dsh_transient_v43
	movei 3,022
	pushj 17,dsh_s6_pack
	jumpn 1,%L538
	movei 1,dsh_transient_v43
	movei 2,0777764(017)
	pushj 17,dsys_stat
	movei 4,0176
	jumpe 1,%L524
%L538:
	movei 4,0177
	jrst %L524
%L537:
	skipn 0777747(017)
	jrst %L546
	move 6,0777747(017)
	movem 010,(6)
%L546:
	movei 4,0
%L524:
	move 1,4
	move 016,0777755(017)
	movei 0,010
	hrli 0,0777756(017)
	blt 0,015
	sub 017,[024,,024]
	popj 17,

dsh_make_path:
	push 017,010
	move 010,1
	pushj 17,dsh_copy_range
	seto 4,
	jumpn 1,%L547
	skipn (010)
	jrst %L549
	move 2,(010)
	subi 2,1
	move 1,010
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L549
	move 1,010
	movei 2,057
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L547
%L549:
	move 1,010
	move 2,0777776(017)
	pushj 17,dsh_s6_append_s6
	move 4,1
%L547:
	move 1,4
	pop 017,010
	popj 17,

%LLC0:
	.word	0120101124110
	.word	0
dsh_path_value:
	add 017,[016,,016]
	movem 010,0777763(017)
	movem 011,0777764(017)
	move 010,1
	movei 011,0777765(017)
	move 1,011
	move 2,[POINT 9,%LLC0,8]
	pushj 17,dsh_s6_from_text
	movei 4,0
	jumpn 1,%L551
	move 1,010
	move 2,011
	pushj 17,dsh_var_get
	move 4,1
%L551:
	move 1,4
	move 010,0777763(017)
	move 011,0777764(017)
	sub 017,[016,,016]
	popj 17,

dsh_launch_path_search:
	add 017,[030,,030]
	movem 016,0777751(017)
	movei 0,0777752(017)
	hrli 0,010
	blt 0,0777757(017)
	move 016,1
	move 011,2
	move 015,3
	move 014,4
	setzb 013,010
	skipl 6,(2)
	cail 6,0
	trna
	jrst %L578
%L576:
	camn 010,(011)
	jrst %L570
	move 1,011
	move 2,010
	pushj 17,dsh_s6_get
	caie 1,072
	jrst %L568
%L570:
	movei 012,0777760(017)
	move 6,0777747(017)
	movem 6,(017)
	move 1,012
	move 2,011
	move 3,013
	move 4,010
	pushj 17,dsh_make_path
	movei 4,2
	jumpn 1,%L565
	move 6,0777746(017)
	movem 6,(017)
	move 6,0777745(017)
	movem 6,0777777(017)
	move 6,0777744(017)
	movem 6,0777776(017)
	move 6,0777743(017)
	movem 6,0777775(017)
	move 6,0777742(017)
	movem 6,0777774(017)
	move 1,016
	move 2,012
	move 3,015
	move 4,014
	pushj 17,dsh_launch_path
	move 4,1
	caie 1,0177
	jrst %L565
	move 013,010
	addi 013,1
%L568:
	aos 3,010
	tlc 3,0400000
	move 4,(011)
	tlc 4,0400000
	camg 3,4
	jrst %L576
%L578:
	movei 4,0177
%L565:
	move 1,4
	move 016,0777751(017)
	movei 0,010
	hrli 0,0777752(017)
	blt 0,015
	sub 017,[030,,030]
	popj 17,

dsh_launch_external:
	add 017,[015,,015]
	movem 016,0777764(017)
	movei 0,0777765(017)
	hrli 0,010
	blt 0,0777772(017)
	move 012,1
	move 013,2
	move 014,3
	move 011,4
	move 015,0777762(017)
	move 016,0777761(017)
	movei 010,0
	skipl 6,(4)
	cail 6,1
	trna
	jrst %L589
%L585:
	move 1,011
	move 2,010
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L590
	aos 3,010
	tlc 3,0400000
	move 4,(011)
	tlc 4,0400000
	camge 3,4
	jrst %L585
%L589:
	move 1,012
	pushj 17,dsh_path_value
	move 2,1
	movei 1,0177
	jumpe 2,%L579
	jrst %L587
%L590:
	movem 015,(017)
	movem 016,0777777(017)
	move 6,0777760(017)
	movem 6,0777776(017)
	move 6,0777757(017)
	movem 6,0777775(017)
	move 6,0777756(017)
	movem 6,0777774(017)
	move 1,012
	move 2,011
	move 3,013
	move 4,014
	pushj 17,dsh_launch_path
	jrst %L579
%L587:
	movem 011,(017)
	movem 015,0777777(017)
	movem 016,0777776(017)
	move 6,0777760(017)
	movem 6,0777775(017)
	move 6,0777757(017)
	movem 6,0777774(017)
	move 6,0777756(017)
	movem 6,0777773(017)
	move 1,012
	move 3,013
	move 4,014
	pushj 17,dsh_launch_path_search
%L579:
	move 016,0777764(017)
	movei 0,010
	hrli 0,0777765(017)
	blt 0,015
	sub 017,[015,,015]
	popj 17,

dsh_tty_give:
	push 017,010
	push 017,011
	move 010,1
	move 011,2
	movei 1,027
	move 2,3
	pushj 17,dsys_procctl
	skipn 0136(010)
	jrst %L591
	movei 1,014
	move 2,011
	pop 017,011
	pop 017,010
	jrst dsys_procctl
%L591:
	pop 017,011
	pop 017,010
	popj 17,

dsh_tty_take:
	push 017,010
	move 010,1
	skipn 0136(1)
	jrst %L594
	movei 1,014
	move 2,0135(010)
	pushj 17,dsys_procctl
%L594:
	skipn 0137(010)
	jrst %L593
	movei 1,027
	movei 2,0
	pop 017,010
	jrst dsys_procctl
%L593:
	pop 017,010
	popj 17,

dsh_tty_mode:
	movei 1,026
	movei 2,0
	pushj 17,dsys_procctl
	move 4,1
	andi 4,7
	jumpge 1,%L598
	movei 4,017
%L598:
	move 1,4
	popj 17,

dsh_run_external:
	add 017,[014,,014]
	movei 0,0777765(017)
	hrli 0,010
	blt 0,0777771(017)
	move 012,1
	move 014,4
	move 6,0777763(017)
	movem 6,(017)
	move 6,0777762(017)
	movem 6,0777777(017)
	movei 6,1
	movem 6,0777776(017)
	setzm 0777775(017)
	movei 011,0777772(017)
	movem 011,0777774(017)
	pushj 17,dsh_launch_external
	move 010,1
	jumpn 1,%L599
	skipn 0137(012)
	jrst %L602
	move 1,012
	move 2,(011)
	movei 3,7
	pushj 17,dsh_tty_give
%L602:
	move 1,(011)
	movei 2,0777773(017)
	movei 3,0
	pushj 17,dsys_wait
	move 010,1
	movei 013,017
	came 1,(011)
	jrst %L604
	skipn 0136(012)
	jrst %L604
	pushj 17,dsh_tty_mode
	move 013,1
%L604:
	skipn 0137(012)
	jrst %L605
	move 1,012
	pushj 17,dsh_tty_take
%L605:
	movei 1,2
	came 010,(011)
	jrst %L599
	movei 1,0777773(017)
	ldb 011,[POINT 2,(1),17]
	caie 011,1
	jrst %L607
	hrrz 1,(1)
	jrst %L599
%L607:
	caie 011,2
	jrst %L608
	setzm (017)
	movei 6,1
	movem 6,0777777(017)
	movem 013,0777776(017)
	movem 014,0777775(017)
	move 1,012
	move 2,010
	move 3,010
	movei 4,1
	pushj 17,dsh_job_store
	skipge 1
	tdza 1,1
	movei 1,1
	sub 011,1
	move 1,011
	jrst %L599
%L608:
	movei 1,2
%L599:
	movei 0,010
	hrli 0,0777765(017)
	blt 0,014
	sub 017,[014,,014]
	popj 17,

dsh_wild_match:
	add 017,[010,,010]
	movem 016,0777771(017)
	movei 0,0777772(017)
	hrli 0,010
	blt 0,0777777(017)
	move 013,1
	movem 2,(017)
	move 014,3
	movei 012,0
	move 010,4
	seto 016,
	movei 015,0
	caml 012,(1)
	jrst %L621
%L620:
	caml 010,0777767(017)
	jrst %L614
	move 1,(017)
	move 2,010
	pushj 17,dsh_s6_get
	move 011,1
	caie 1,052
	jrst %L615
	move 1,014
	move 2,010
	pushj 17,dsh_mask_test
	jumpn 1,%L615
	move 016,010
	addi 010,1
	move 015,012
	jrst %L611
%L615:
	caie 011,077
	jrst %L618
	move 1,014
	move 2,010
	pushj 17,dsh_mask_test
	jumpe 1,%L617
%L618:
	move 1,013
	move 2,012
	pushj 17,dsh_s6_get
	came 011,1
	jrst %L614
%L617:
	addi 010,1
	aoja 012,%L611
%L614:
	movei 1,0
	jumpl 016,%L610
	move 010,016
	addi 010,1
	aos 012,015
%L611:
	camge 012,(013)
	jrst %L620
	jrst %L621
%L625:
	addi 010,1
%L621:
	caml 010,0777767(017)
	jrst %L622
	move 1,(017)
	move 2,010
	pushj 17,dsh_s6_get
	caie 1,052
	jrst %L622
	move 1,014
	move 2,010
	pushj 17,dsh_mask_test
	jumpe 1,%L625
%L622:
	came 010,0777767(017)
	tdza 1,1
	movei 1,1
%L610:
	move 016,0777771(017)
	movei 0,010
	hrli 0,0777772(017)
	blt 0,015
	sub 017,[010,,010]
	popj 17,

dsh_argv_init:
	move 6,1
	addi 6,034
	movem 6,(1)
	setzm 3(1)
	setzm 1(1)
	movei 6,030
	movem 6,2(1)
	popj 17,

dsh_argv_store:
	add 017,[7,,7]
	movem 016,0777772(017)
	movei 0,0777773(017)
	hrli 0,010
	blt 0,(017)
	move 010,1
	move 014,2
	move 016,3
	move 4,(3)
	addi 4,5
	move 6,4
	move 7,6
	ash 6,-43
	divi 6,6
	move 013,6
	aos 011,013
	add 011,1(1)
	camg 011,2(1)
	jrst %L632
	addi 011,017
	andcmi 011,017
	move 015,1
	addi 015,034
	move 1,(1)
	camn 1,015
	jrst %L633
	move 2,011
	pushj 17,dsh_heap_grow
	jumpn 1,%L661
%L633:
	move 1,011
	pushj 17,dsh_heap_alloc
	move 012,1
	seto 4,
	jumpe 1,%L631
	movei 2,0
	caml 2,1(010)
	jrst %L658
	move 3,1
	move 1,1(010)
	move 4,(010)
%L644:
	move 7,(4)
	movem 7,(3)
	addi 4,1
	addi 3,1
	addi 2,1
	camge 2,1
	jrst %L644
%L658:
	skipg 3(010)
	jrst %L660
	move 3,010
	move 2,3(010)
	addi 2,0
%L651:
	skipn 4,4(3)
	jrst %L647
	sub 4,(010)
	add 4,012
	movem 4,4(3)
%L647:
	addi 3,1
	sojn 2,%L651	; decrement_and_branch_until_zero
%L660:
	move 1,(010)
	came 1,015
	pushj 17,dsh_heap_free
	movem 012,(010)
%L661:
	movem 011,2(010)
%L632:
	move 012,(010)
	add 012,1(010)
	move 1,016
	move 2,012
	move 3,013
	pushj 17,dsh_s6_pack
	seto 4,
	jumpn 1,%L631
	add 014,010
	movem 012,4(014)
	addm 013,1(010)
	movei 4,0
%L631:
	move 1,4
	move 016,0777772(017)
	movei 0,010
	hrli 0,0777773(017)
	blt 0,015
	sub 017,[7,,7]
	popj 17,

dsh_argv_insert:
	move 4,3(1)
	caile 4,027
	jrst %L669
	move 6,4
	camg 4,2
	jrst %L671
	add 4,1
	addi 4,4
%L668:
	move 7,0777777(4)
	movem 7,(4)
	subi 4,1
	subi 6,1
	camle 6,2
	jrst %L668
%L671:
	move 4,1
	add 4,2
	setzm 4(4)
	aos 3(1)
	jrst dsh_argv_store
%L669:
	seto 1,
	popj 17,

dsh_argv_erase:
	push 017,010
	move 3,1
	add 3,2
	move 010,4(3)
	move 4,(010)
	addi 4,5
	move 6,4
	move 7,6
	ash 6,-43
	divi 6,6
	move 7,6
	addi 7,1
	move 6,(1)
	add 6,1(1)
	move 3,010
	sub 6,7
	caml 010,6
	jrst %L694
	move 4,010
	add 4,7
%L680:
	move 5,(4)
	movem 5,(3)
	addi 4,1
	addi 3,1
	camge 3,6
	jrst %L680
%L694:
	move 4,1(1)
	sub 4,7
	movem 4,1(1)
	addi 2,1
	caml 2,3(1)
	jrst %L696
	move 4,3(1)
	move 3,2
	add 3,1
	addi 3,3
	sub 4,2
	move 2,4
%L685:
	move 6,1(3)
	movem 6,(3)
	addi 3,1
	sojn 2,%L685	; decrement_and_branch_until_zero
%L696:
	sosg 3(1)	; decrement_and_branch_until_zero
	jrst %L698
	move 4,1
	move 2,3(1)
	addi 2,0
%L692:
	move 3,4(4)
	camg 3,010
	jrst %L688
	sub 3,7
	movem 3,4(4)
%L688:
	addi 4,1
	sojn 2,%L692	; decrement_and_branch_until_zero
%L698:
	pop 017,010
	popj 17,

%LLC1:
	.word	0101114111101
	.word	0123000000000
dsh_alias_expand:
	add 017,[023,,023]
	movem 016,0777756(017)
	movei 0,0777757(017)
	hrli 0,010
	blt 0,0777764(017)
	move 011,1
	move 012,2
	move 013,3
	movei 4,0
	skipn 3(2)
	jrst %L699
	movei 010,0777765(017)
	move 1,010
	move 2,4(2)
	pushj 17,dsh_s6_from_counted
	move 1,010
	move 2,[POINT 9,%LLC1,8]
	pushj 17,dsh_s6_eq_text
	movei 4,0
	jumpn 1,%L699
	move 1,011
	move 2,010
	pushj 17,dsh_alias_find
	move 010,1
	movei 4,0
	cain 1,010
	jrst %L699
	add 011,1
	move 011,0100(011)
	addi 011,014
	move 1,012
	movei 2,0
	pushj 17,dsh_argv_erase
	skipg 3(012)
	jrst %L763
	move 3,013
	move 010,3(012)
%L731:
	move 4,3(3)
	move 6,2(3)
	movem 6,(3)
	movem 4,1(3)
	addi 3,2
	sojn 010,%L731	; decrement_and_branch_until_zero
%L763:
	setzb 015,010
	caml 010,(011)
	jrst %L765
	move 014,013
%L759:
	movei 016,0777765(017)
	move 1,016
	pushj 17,dsh_s6_clear
	caml 015,(011)
	jrst %L738
%L744:
	move 2,015
	addi 015,1
	move 1,011
	pushj 17,dsh_s6_get
	move 2,1
	cain 1,040
	jrst %L738
	move 1,016
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L699
	camge 015,(011)
	jrst %L744
%L738:
	skipn 0777765(017)
	jrst %L732
	move 1,012
	move 2,010
	movei 3,0777765(017)
	pushj 17,dsh_argv_insert
	seto 4,
	jumpn 1,%L699
	move 2,3(012)
	subi 2,1
	camg 2,010
	jrst %L768
	move 1,2
	lsh 1,1
	add 1,013
%L756:
	move 4,2
	lsh 4,1
	subi 013,2
	add 4,013
	addi 013,2
	move 3,1(4)
	move 4,(4)
	movem 4,(1)
	movem 3,1(1)
	subi 1,2
	subi 2,1
	camle 2,010
	jrst %L756
%L768:
	move 1,014
	addi 014,2
	addi 010,1
	pushj 17,dsh_mask_clear
%L732:
	camge 015,(011)
	jrst %L759
%L765:
	skipe 4,010
	movei 4,1
	subi 4,1
%L699:
	move 1,4
	move 016,0777756(017)
	movei 0,010
	hrli 0,0777757(017)
	blt 0,015
	sub 017,[023,,023]
	popj 17,

dsh_has_wild:
	push 017,010
	push 017,011
	push 017,012
	move 010,1
	move 012,2
	movei 011,0
	hrrz 4,(1)
	cail 4,0
	cail 4,1
	trna
	jrst %L780
%L778:
	move 1,010
	move 2,011
	pushj 17,dsh_record_get
	cain 1,052
	jrst %L777
	caie 1,077
	jrst %L774
%L777:
	move 1,012
	move 2,011
	pushj 17,dsh_mask_test
	movei 4,1
	jumpe 1,%L771
%L774:
	addi 011,1
	hrrz 4,(010)
	move 3,011
	tlc 3,0400000
	tlc 4,0400000
	camge 3,4
	jrst %L778
%L780:
	movei 4,0
%L771:
	move 1,4
	pop 017,012
	pop 017,011
	pop 017,010
	popj 17,

dsh_path_join:
	push 017,010
	push 017,011
	move 010,1
	move 1,2
	move 011,3
	camn 010,2
	jrst %L782
	movei 4,(010)
	hrl 4,2
	blt 4,013(010)
%L782:
	skipn 4,(1)
	jrst %L784
	caie 4,1
	jrst %L785
	movei 2,0
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L784
%L785:
	move 1,010
	movei 2,057
	pushj 17,dsh_s6_append
	jumpn 1,%L786
%L784:
	move 1,010
	move 2,011
	pop 017,011
	pop 017,010
	jrst dsh_s6_append_s6
%L786:
	seto 1,
	pop 017,011
	pop 017,010
	popj 17,

dsh_glob_walk:
	add 017,[0117,,0117]
	movem 016,0777662(017)
	movei 0,0777663(017)
	hrli 0,010
	blt 0,0777670(017)
	move 012,1
	movem 2,0777774(017)
	move 011,3
	movei 1,0777721(017)
	hrl 1,4
	blt 1,0777734(017)
	movei 014,0777721(017)
%L790:
	jrst %L791
%L795:
	addi 011,1
%L791:
	caml 011,(012)
	jrst %L858
	move 1,012
	move 2,011
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L795
	camge 011,(012)
	jrst %L796
%L858:
	skipn 0777660(017)
	jrst %L797
	movei 010,0777752(017)
	move 1,014
	move 2,010
	movei 3,022
	pushj 17,dsh_s6_pack
	jumpn 1,%L864
	move 1,010
	movei 2,0777743(017)
	pushj 17,dsys_stat
	jumpn 1,%L864
%L797:
	move 1,0777657(017)
	move 6,0777656(017)
	move 2,(6)
	move 3,014
	pushj 17,dsh_argv_insert
	seto 4,
	jumpn 1,%L787
	move 6,0777656(017)
	aos (6)
	jrst %L864
%L796:
	move 016,011
	movei 010,0
	caml 011,(012)
	jrst %L805
%L810:
	move 1,012
	move 2,011
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L805
	cain 1,052
	jrst %L809
	caie 1,077
	jrst %L808
%L809:
	move 1,0777774(017)
	move 2,011
	pushj 17,dsh_mask_test
	jumpn 1,%L808
	movei 010,1
%L808:
	addi 011,1
	camge 011,(012)
	jrst %L810
%L805:
	jumpn 010,%L811
	skipn 4,0777721(017)
	jrst %L812
	caie 4,1
	jrst %L813
	movei 1,0777721(017)
	movei 2,0
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L812
%L813:
	movei 1,0777721(017)
	movei 2,057
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L787
%L812:
	move 010,016
	caml 016,011
	jrst %L791
%L823:
	move 1,012
	move 2,010
	pushj 17,dsh_s6_get
	move 2,1
	movei 1,0777721(017)
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L787
	addi 010,1
	camge 010,011
	jrst %L823
	jrst %L791
%L811:
	skipe (014)
	jrst %L824
	movei 6,1
	movem 6,0777752(017)
	movsi 6,0160000
	movem 6,0777753(017)
	jrst %L825
%L824:
	move 1,014
	movei 2,0777752(017)
	movei 3,022
	pushj 17,dsh_s6_pack
	movei 4,0
	jumpn 1,%L787
%L825:
	movei 6,0777752(017)
	movem 6,0777775(017)
	move 1,6
	movei 2,0
	pushj 17,dsys_open
	move 013,1
	movei 4,0
	jumpl 1,%L787
%L830:
	move 1,013
	movei 2,0777735(017)
	pushj 17,dsys_dirread
	jumple 1,%L831
	move 4,0777735(017)
	cail 4,0
	cail 4,031
	jrst %L830
	movem 4,0777752(017)
	movei 010,0
%L840:
	movei 3,0777671(017)
	add 3,010
	move 4,045(3)
	movem 4,062(3)
	addi 010,1
	caig 010,3
	jrst %L840
	movei 010,0777705(017)
	move 1,010
	move 2,0777775(017)
	pushj 17,dsh_s6_from_counted
	jumpn 1,%L830
	movem 011,(017)
	move 1,010
	move 2,012
	move 3,0777774(017)
	move 4,016
	pushj 17,dsh_wild_match
	jumpe 1,%L830
	movei 015,0777671(017)
	move 1,015
	move 2,014
	move 3,010
	pushj 17,dsh_path_join
	jumpn 1,%L849
	movei 6,1
	movem 6,(017)
	move 6,0777657(017)
	movem 6,0777777(017)
	move 6,0777656(017)
	movem 6,0777776(017)
	move 1,012
	move 2,0777774(017)
	move 3,011
	move 4,015
	pushj 17,dsh_glob_walk
	jumpe 1,%L830
%L849:
	move 1,013
	pushj 17,dsys_close
	seto 4,
	jrst %L787
%L831:
	move 1,013
	pushj 17,dsys_close
%L864:
	movei 4,0
%L787:
	move 1,4
	move 016,0777662(017)
	movei 0,010
	hrli 0,0777663(017)
	blt 0,015
	sub 017,[0117,,0117]
	popj 17,

dsh_glob_argv:
	add 017,[046,,046]
	movem 016,0777733(017)
	movei 0,0777734(017)
	hrli 0,010
	blt 0,0777741(017)
	move 011,1
	move 6,3(1)
	movem 6,0777774(017)
	setzm 0777772(017)
	setzb 6,0777773(017)
	caml 6,0777774(017)
	jrst %L904
	move 012,2
	move 015,2
%L902:
	move 4,011
	add 4,0777772(017)
	move 1,4(4)
	move 2,012
	pushj 17,dsh_has_wild
	jumpn 1,%L870
	aos 0777772(017)
	jrst %L868
%L870:
	movei 016,0777742(017)
	move 4,011
	add 4,0777772(017)
	move 1,016
	move 2,4(4)
	pushj 17,dsh_s6_from_counted
	move 1,011
	move 2,0777772(017)
	pushj 17,dsh_argv_erase
	movei 013,0777756(017)
	move 1,013
	pushj 17,dsh_s6_clear
	setzm 0777775(017)
	skipn 0777742(017)
	jrst %L881
	move 1,016
	movei 2,0
	pushj 17,dsh_s6_get
	caie 1,057
	jrst %L881
	move 1,013
	movei 2,057
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L865
	movei 6,1
	movem 6,0777775(017)
%L881:
	move 014,0777772(017)
	setzm (017)
	movem 011,0777777(017)
	movei 010,0777772(017)
	movem 010,0777776(017)
	move 1,016
	move 2,015
	move 3,0777775(017)
	move 4,013
	pushj 17,dsh_glob_walk
	seto 4,
	jumpn 1,%L865
	move 2,(010)
	came 2,014
	jrst %L868
	move 1,011
	move 3,016
	pushj 17,dsh_argv_insert
	seto 4,
	jumpn 1,%L865
	aos (010)
%L868:
	addi 015,2
	addi 012,2
	aos 6,0777773(017)
	camge 6,0777774(017)
	jrst %L902
%L904:
	movei 4,0
%L865:
	move 1,4
	move 016,0777733(017)
	movei 0,010
	hrli 0,0777734(017)
	blt 0,015
	sub 017,[046,,046]
	popj 17,

dsh_builtin_fds_restore:
	push 017,010
	push 017,011
	move 011,1
	move 010,2
	jumpl 1,%L906
	movei 2,0
	pushj 17,dsys_dup2
	move 1,011
	pushj 17,dsys_close
%L906:
	jumpl 010,%L905
	move 1,010
	movei 2,1
	pushj 17,dsys_dup2
	move 1,010
	pop 017,011
	pop 017,010
	jrst dsys_close
%L905:
	pop 017,011
	pop 017,010
	popj 17,

dsh_builtin_fds:
	add 017,[4,,4]
	movei 0,0777775(017)
	hrli 0,010
	blt 0,(017)
	move 012,1
	move 013,2
	move 011,3
	move 010,4
	setom (3)
	setom (4)
	jumpe 1,%L909
	movei 1,0
	pushj 17,dsys_dup
	movem 1,(011)
	jumpl 1,%L912
	move 1,012
	movei 2,0
	pushj 17,dsys_dup2
	jumpl 1,%L912
%L909:
	cain 013,1
	jrst %L913
	movei 1,1
	pushj 17,dsys_dup
	movem 1,(010)
	jumpl 1,%L912
	move 1,013
	movei 2,1
	pushj 17,dsys_dup2
	jumpl 1,%L912
%L913:
	movei 1,0
	jrst %L908
%L912:
	move 1,(011)
	move 2,(010)
	pushj 17,dsh_builtin_fds_restore
	setom (010)
	setom (011)
	seto 1,
%L908:
	movei 0,010
	hrli 0,0777775(017)
	blt 0,013
	sub 017,[4,,4]
	popj 17,

dsh_record_path:
	setzb 2,3
	move 6,(1)
	hrrzm 6,dsh_transient_v43
	hrrz 4,(1)
	addi 4,5
	move 3,4
	move 2,4
	lsh 2,-43
	tlz 3,0400000
	divi 2,6
	movei 6,1
	tlc 2,0400000
	camge 2,[-0377777777777]
	jrst %L924
	addi 1,1
%L922:
	move 7,(1)
	movem 7,dsh_transient_v43(6)
	addi 1,1
	aos 4,6
	tlc 4,0400000
	camg 4,2
	jrst %L922
%L924:
	popj 17,

dsh_open_node_fds:
	add 017,[5,,5]
	movei 0,0777774(017)
	hrli 0,010
	blt 0,(017)
	move 013,1
	move 010,2
	move 014,3
	move 011,3
	move 012,4
	trnn 1,1
	jrst %L926
	move 1,2
	pushj 17,dsh_record_path
	movei 1,dsh_transient_v43
	movei 2,0
	pushj 17,dsys_open
	move 011,1
	seto 1,
	jumpl 011,%L925
	move 1,010
	pushj 17,dsh_record_words
	add 010,1
%L926:
	trnn 013,2
	jrst %L932
	move 1,010
	pushj 17,dsh_record_path
	movei 2,015
	trnn 013,4
	movei 2,031
	movei 1,dsh_transient_v43
	pushj 17,dsys_open
	move 012,1
	jumpge 1,%L932
	camn 011,014
	jrst %L939
	move 1,011
	pushj 17,dsys_close
%L939:
	seto 1,
	jrst %L925
%L932:
	movem 011,@0777772(017)
	movem 012,@0777771(017)
	movei 1,0
%L925:
	movei 0,010
	hrli 0,0777774(017)
	blt 0,014
	sub 017,[5,,5]
	popj 17,

dsh_close_node_fds:
	push 017,010
	push 017,011
	push 017,012
	move 010,1
	move 011,3
	move 1,4
	move 012,0777774(017)
	trnn 010,1
	jrst %L941
	came 4,2
	pushj 17,dsys_close
%L941:
	trnn 010,2
	jrst %L940
	camn 012,011
	jrst %L940
	move 1,012
	pushj 17,dsys_close
%L940:
	pop 017,012
	pop 017,011
	pop 017,010
	popj 17,

path%1:
	.long	16
	.long	16976919845
	.long	48579971427
	.long	16723640320
	.space	32
	.data
	.align	2
identity%2:
	.long	3
	.long	39520829440
	.align	2
capture%3:
	.long	2
	.long	14814281728
	.align	2
wire%4:
	.long	7
	.long	14659673494
	.long	19327352832
	.text
dsh_launch_worker:
	add 017,[010,,010]
	movei 6,identity%2
	movem 6,0777771(017)
	movei 7,wire%4
	movem 7,0777772(017)
	jumpe 2,%L949
	movei 6,capture%3
	movem 6,0777772(017)
	movem 2,0777773(017)
	movei 6,3
	jrst %L950
%L949:
	movei 6,2
%L950:
	movem 3,(017)
	movem 4,0777777(017)
	movei 7,1
	movem 7,0777776(017)
	setzm 0777775(017)
	move 7,0777767(017)
	movem 7,0777774(017)
	movei 2,path%1
	move 3,6
	movei 4,0777771(017)
	pushj 17,dsh_launch_path
	sub 017,[010,,010]
	popj 17,

dsh_capture_subst:
	add 017,[050,,050]
	movei 0,0777731(017)
	hrli 0,010
	blt 0,0777736(017)
	move 014,1
	move 010,2
	move 013,3
	hrrz 4,(2)
	cail 4,0
	cail 4,0101
	jrst %L989
	move 4,(2)
	lsh 4,-027
	jumpn 4,%L989
	movei 011,0777762(017)
	move 1,2
	move 2,011
	pushj 17,dsh_record_copy
	move 010,(010)
	hrrzm 010,0777762(017)
	pushj 17,dsys_pipe
	movei 3,2
	camn 1,[-1]
	jrst %L952
	hlrz 012,1
	hrrz 010,1
	movei 015,0777776(017)
	movem 015,(017)
	move 1,014
	move 2,011
	movei 3,0
	move 4,010
	pushj 17,dsh_launch_worker
	move 011,1
	move 1,010
	pushj 17,dsys_close
	jumpe 011,%L960
	move 1,012
	pushj 17,dsys_close
	move 3,011
	jrst %L952
%L960:
	move 1,013
	pushj 17,dsh_s6_clear
	setzb 010,011
	movei 014,0777737(017)
	move 1,014
	move 2,012
	pushj 17,u_text_open_fd
	jrst %L963
%L982:
	jumpn 010,%L963
	jumpe 011,%L972
%L976:
	move 1,013
	movei 2,040
	pushj 17,dsh_s6_append
	jumpe 1,%L975
	movei 010,1
%L975:
	soje 011,%L972	; decrement_and_branch_until_zero
	jumpe 010,%L976
	jrst %L977
%L972:
	jumpn 010,%L977
	move 1,013
	move 2,012
	pushj 17,dsh_s6_append_record
	jumpe 1,%L977
	movei 010,1
%L977:
	addi 011,1
%L963:
	movei 012,0777762(017)
	move 1,014
	move 2,012
	movei 3,014
	pushj 17,u_text_gets6
	jumpge 1,%L982
	came 1,[-1]
	movei 010,1
	move 1,014
	pushj 17,u_text_close
	move 1,(015)
	movei 2,0777777(017)
	movei 3,0
	pushj 17,dsys_wait
	move 011,1
	came 1,(015)
	jrst %L989
	jumpn 010,%L989
	movei 3,0777777(017)
	ldb 4,[POINT 2,(3),17]
	caie 4,1
	jrst %L989
	hrrz 4,(3)
	movei 3,0
	jumpe 4,%L952
%L989:
	movei 3,2
%L952:
	move 1,3
	movei 0,010
	hrli 0,0777731(017)
	blt 0,015
	sub 017,[050,,050]
	popj 17,

dsh_expand_node_argv:
	add 017,[0103,,0103]
	movem 016,0777676(017)
	movei 0,0777677(017)
	hrli 0,010
	blt 0,0777704(017)
	move 015,1
	move 014,3
	move 016,4
	ldb 013,[POINT 5,(2),15]
	move 3,(2)
	ldb 012,[POINT 4,(2),10]
	move 4,3
	lsh 4,-031
	andi 4,0760
	lsh 4,4
	ior 012,4
	move 010,2
	addi 010,1
	lsh 3,-5
	andi 3,01777
	sub 010,3
	seto 4,
	caile 013,030
	jrst %L991
	movei 011,0
	caml 011,013
	jrst %L1031
%L1022:
	trnn 012,010
	jrst %L998
	move 4,012
	lsh 4,-010
	andi 4,037
	came 011,4
	jrst %L998
	move 1,015
	move 2,010
	movei 3,0777765(017)
	pushj 17,dsh_capture_subst
	jumpn 1,%L1033
	movei 1,0777705(017)
	move 4,011
	lsh 4,1
	add 1,4
	pushj 17,dsh_mask_clear
	jrst %L1006
%L998:
	movei 4,0777705(017)
	move 3,011
	lsh 3,1
	add 4,3
	move 1,015
	move 2,010
	movei 3,0777765(017)
	pushj 17,dsh_expand_record
	jumpn 1,%L1033
%L1006:
	move 1,010
	pushj 17,dsh_record_words
	add 010,1
	move 1,014
	move 2,3(014)
	movei 3,0777765(017)
	pushj 17,dsh_argv_insert
	seto 4,
	jumpn 1,%L991
	addi 011,1
	camge 011,013
	jrst %L1022
%L1031:
	movem 010,(016)
	movei 010,0777705(017)
	move 1,015
	move 2,014
	move 3,010
	pushj 17,dsh_alias_expand
	seto 4,
	jumpn 1,%L991
	jrst %L1023
%L1033:
	seto 4,
	jrst %L991
%L1023:
	move 1,014
	move 2,010
	pushj 17,dsh_glob_argv
	move 4,1
%L991:
	move 1,4
	move 016,0777676(017)
	movei 0,010
	hrli 0,0777677(017)
	blt 0,015
	sub 017,[0103,,0103]
	popj 17,

dsh_exec_assignment:
	add 017,[033,,033]
	movem 010,0777746(017)
	movem 011,0777747(017)
	movem 012,0777750(017)
	move 012,1
	move 1,2
	move 2,3
	movei 6,0176
	jumpn 4,%L1035
	movei 010,0777751(017)
	movei 011,0777765(017)
	move 3,010
	move 4,011
	pushj 17,dsh_split_assignment
	movei 6,2
	jumpn 1,%L1035
	move 1,012
	move 2,010
	move 3,011
	movei 4,0
	pushj 17,dsh_var_set
	skipe 6,1
	movei 6,1
%L1035:
	move 1,6
	move 010,0777746(017)
	move 011,0777747(017)
	move 012,0777750(017)
	sub 017,[033,,033]
	popj 17,

%LLC2:
	.word	0104123110072
	.word	040116117124
	.word	040106117125
	.word	0116104072040
	.word	0
dsh_exec_simple_expanded:
	add 017,[035,,035]
	movem 016,0777744(017)
	movei 0,0777745(017)
	hrli 0,010
	blt 0,0777752(017)
	move 014,1
	movem 2,0777773(017)
	move 010,3
	move 012,4
	move 011,0777737(017)
	jumpn 4,%L1051
	movei 1,0176
	jumpn 011,%L1098
	movei 1,0
	jrst %L1098
%L1051:
	movei 013,0777753(017)
	move 1,013
	move 6,0777742(017)
	move 2,(6)
	pushj 17,dsh_s6_from_counted
	movei 4,2
	jumpn 1,%L1050
	move 1,013
	pushj 17,dsh_find_function
	move 2,1
	jumpe 1,%L1059
	movei 4,0176
	jumpn 011,%L1050
	movem 013,(017)
	move 1,014
	move 3,012
	move 4,0777742(017)
	pushj 17,dsh_exec_function
	jrst %L1098
%L1059:
	caie 012,1
	jrst %L1063
	move 1,013
	pushj 17,dsh_find_equal
	move 3,1
	jumple 1,%L1063
	move 1,014
	move 2,013
	move 4,011
	pushj 17,dsh_exec_assignment
%L1098:
	move 4,1
	jrst %L1050
%L1063:
	movei 015,0777767(017)
	movem 015,(017)
	movei 016,0777770(017)
	movem 016,0777777(017)
	move 1,0777773(017)
	move 2,010
	move 3,0777741(017)
	move 4,0777740(017)
	pushj 17,dsh_open_node_fds
	movei 4,1
	jumpn 1,%L1050
	move 1,013
	pushj 17,dsh_builtin_id
	move 010,1
	jumpe 011,%L1073
	movei 011,0176
	came 1,[-1]
	jrst %L1078
	move 015,(015)
	movem 015,(017)
	move 016,(016)
	movem 016,0777777(017)
	move 6,0777736(017)
	movem 6,0777776(017)
	move 6,0777735(017)
	movem 6,0777775(017)
	move 6,0777734(017)
	movem 6,0777774(017)
	move 1,014
	move 2,012
	move 3,0777742(017)
	move 4,013
	pushj 17,dsh_launch_external
	jrst %L1097
%L1073:
	move 1,(015)
	move 2,(016)
	movei 3,0777771(017)
	movei 4,0777772(017)
	pushj 17,dsh_builtin_fds
	movei 011,2
	jumpn 1,%L1082
	seto 011,
	camn 010,[-1]
	jrst %L1084
	cail 010,010
	cail 010,012
	jrst %L1085
	move 1,014
	move 2,012
	move 3,0777742(017)
	pushj 17,dsh_builtin_source
	jrst %L1096
%L1085:
	move 1,014
	move 2,012
	move 3,0777742(017)
	move 4,010
	pushj 17,dsh_builtin_counted
%L1096:
	move 011,1
%L1084:
	movei 4,0777771(017)
	move 1,(4)
	movei 4,0777772(017)
	move 2,(4)
	pushj 17,dsh_builtin_fds_restore
%L1082:
	jumpge 011,%L1078
	move 015,(015)
	movem 015,(017)
	move 016,(016)
	movem 016,0777777(017)
	move 1,014
	move 2,012
	move 3,0777742(017)
	move 4,013
	pushj 17,dsh_run_external
%L1097:
	move 011,1
%L1078:
	movei 4,0777770(017)
	move 4,(4)
	movem 4,(017)
	move 1,0777773(017)
	move 2,0777741(017)
	move 3,0777740(017)
	movei 4,0777767(017)
	move 4,(4)
	pushj 17,dsh_close_node_fds
	caie 011,0177
	jrst %L1090
	movei 1,2
	move 2,[POINT 9,%LLC2,8]
	pushj 17,u_puts
	movei 1,2
	movei 2,0777753(017)
	pushj 17,dsh_s6_put
	movei 1,2
	pushj 17,u_crlf
%L1090:
	move 4,011
%L1050:
	move 1,4
	move 016,0777744(017)
	movei 0,010
	hrli 0,0777745(017)
	blt 0,015
	sub 017,[035,,035]
	popj 17,

dsh_exec_simple_node:
	add 017,[0102,,0102]
	movei 0,0777677(017)
	hrli 0,010
	blt 0,0777704(017)
	move 013,1
	move 012,2
	move 014,3
	move 015,4
	movei 011,0777705(017)
	move 1,011
	pushj 17,dsh_argv_init
	move 1,013
	move 2,012
	move 3,011
	movei 4,0777771(017)
	pushj 17,dsh_expand_node_argv
	movei 010,2
	jumpn 1,%L1104
	move 4,011
	addi 4,034
	move 1,0777705(017)
	camn 1,4
	jrst %L1105
	move 2,0777706(017)
	pushj 17,dsh_heap_trim
%L1105:
	move 4,(012)
	lsh 4,-031
	move 2,4
	andi 2,017
	andi 4,0760
	lsh 4,4
	ior 2,4
	move 6,011
	addi 6,4
	movem 6,(017)
	movem 014,0777777(017)
	movem 015,0777776(017)
	move 6,0777675(017)
	movem 6,0777775(017)
	move 6,0777674(017)
	movem 6,0777774(017)
	move 6,0777673(017)
	movem 6,0777773(017)
	move 6,0777672(017)
	movem 6,0777772(017)
	move 1,013
	movei 4,0777771(017)
	move 3,(4)
	move 4,0777710(017)
	pushj 17,dsh_exec_simple_expanded
	move 010,1
%L1104:
	move 4,011
	addi 4,034
	move 1,0777705(017)
	came 1,4
	pushj 17,dsh_heap_free
	move 1,010
	movei 0,010
	hrli 0,0777677(017)
	blt 0,015
	sub 017,[0102,,0102]
	popj 17,

dsh_job_status:
	move 1,3(1)
	andi 1,0377
	popj 17,

dsh_job_state:
	ldb 1,[POINT 2,3(1),27]
	popj 17,

dsh_job_tty_mode:
	ldb 1,[POINT 4,3(1),25]
	popj 17,

dsh_job_serial:
	ldb 1,[POINT 18,3(1),21]
	popj 17,

dsh_job_meta_set:
	andi 2,0377
	andi 3,3
	lsh 3,010
	ior 2,3
	andi 4,017
	lsh 4,012
	ior 2,4
	hrrz 4,0777777(017)
	lsh 4,016
	ior 2,4
	movem 2,3(1)
	popj 17,

dsh_job_set_state:
	hrroi 6,0776377
	andm 6,3(1)
	andi 2,3
	lsh 2,010
	iorm 2,3(1)
	popj 17,

dsh_job_set_status:
	hrroi 6,0777400
	andm 6,3(1)
	andi 2,0377
	iorm 2,3(1)
	popj 17,

dsh_job_set_tty:
	hrroi 6,0741777
	andm 6,3(1)
	andi 2,017
	lsh 2,012
	iorm 2,3(1)
	popj 17,

dsh_job_release:
	push 017,010
	move 010,1
	add 010,2
	move 1,0110(010)
	pushj 17,dsh_heap_free
	setzm 0110(010)
	pop 017,010
	popj 17,

dsh_job_store:
	add 017,[010,,010]
	movem 016,0777771(017)
	movei 0,0777772(017)
	hrli 0,010
	blt 0,0777777(017)
	move 010,1
	move 014,2
	move 015,3
	move 016,4
	movei 012,0
	move 4,1
	addi 4,0110
%L1133:
	move 3,(4)
	addi 4,1
	jumpe 3,%L1130
	move 3,(3)
	camn 3,014
	jrst %L1129
%L1130:
	addi 012,1
	cail 012,0
	cail 012,4
	trna
	jrst %L1133
%L1129:
	caie 012,4
	jrst %L1141
	movei 012,0
	move 3,010
	addi 3,0110
%L1140:
	move 4,(3)
	addi 3,1
	jumpe 4,%L1134
	addi 012,1
	cail 012,0
	cail 012,4
	trna
	jrst %L1140
%L1134:
	seto 4,
	cain 012,4
	jrst %L1127
%L1141:
	move 011,010
	add 011,012
	move 1,0110(011)
	skipe 013,1
	movei 013,1
	jumpn 013,%L1154
	movei 1,020
	pushj 17,dsh_heap_alloc
	movem 1,0110(011)
	seto 4,
	jumpe 1,%L1127
	jrst %L1145
%L1154:
	pushj 17,dsh_job_serial
	jrst %L1146
%L1145:
	aos 0145(010)
	hrrz 1,0145(010)
%L1146:
	jumpn 1,%L1148
	aos 0145(010)
	hrrz 1,0145(010)
%L1148:
	move 4,0110(011)
	movem 014,(4)
	movem 015,1(4)
	movem 016,2(4)
	movem 1,(017)
	move 1,0110(011)
	move 2,0777767(017)
	move 3,0777766(017)
	move 4,0777765(017)
	pushj 17,dsh_job_meta_set
	skipn 0777764(017)
	jrst %L1149
	move 1,0110(011)
	addi 1,4
	move 2,0777764(017)
	pushj 17,dsh_s6_copy
	jrst %L1151
%L1149:
	jumpn 013,%L1151
	move 1,0110(011)
	addi 1,4
	pushj 17,dsh_s6_clear
%L1151:
	move 4,012
%L1127:
	move 1,4
	move 016,0777771(017)
	movei 0,010
	hrli 0,0777772(017)
	blt 0,015
	sub 017,[010,,010]
	popj 17,

dsh_wait_pgrp:
	add 017,[012,,012]
	movei 0,0777767(017)
	hrli 0,010
	blt 0,0777773(017)
	move 014,1
	move 012,2
	move 013,3
	move 010,4
	move 011,0777765(017)
	jumpe 4,%L1169
%L1167:
	move 1,012
	iori 1,0400
	movei 2,0777774(017)
	movei 3,0
	pushj 17,dsys_wait
	movei 4,2
	jumpl 1,%L1157
	movei 3,0777774(017)
	ldb 4,[POINT 2,(3),17]
	caie 4,1
	jrst %L1163
	subi 010,1
	came 1,013
	jrst %L1158
	hrrz 011,(3)
	jrst %L1158
%L1163:
	caie 4,2
	jrst %L1158
	skipn 0777764(017)
	jrst %L1166
	movem 011,(017)
	movei 6,1
	movem 6,0777777(017)
	movei 6,017
	movem 6,0777776(017)
	setzm 0777775(017)
	move 1,014
	move 2,012
	move 3,013
	move 4,010
	pushj 17,dsh_job_store
	movei 4,2
	jumpl 1,%L1157
%L1166:
	movei 4,1
	jrst %L1157
%L1158:
	jumpn 010,%L1167
%L1169:
	move 4,011
%L1157:
	move 1,4
	movei 0,010
	hrli 0,0777767(017)
	blt 0,014
	sub 017,[012,,012]
	popj 17,

dsh_job_find:
	add 017,[012,,012]
	movem 016,0777767(017)
	movei 0,0777770(017)
	hrli 0,010
	blt 0,0777775(017)
	move 011,1
	move 014,2
	move 010,3
	movem 4,0777777(017)
	hrroi 4,0777776
	cail 2,0
	cail 2,3
	jrst %L1170
	seto 015,
	setzm (017)
	setzm 0777776(017)
	caie 2,2
	jrst %L1172
	move 1,3
	movei 2,0
	pushj 17,dsh_s6_get
	caie 1,045
	jrst %L1173
	move 1,010
	movei 2,1
	movei 3,0777776(017)
	pushj 17,dsh_parse_uint
	jumpn 1,%L1176
	movei 3,0777776(017)
	skipn 4,(3)
	jrst %L1176
	cail 4,0
	cail 4,5
	trna
	jrst %L1175
%L1176:
	hrroi 4,0777776
	jrst %L1170
%L1175:
	move 015,(3)
	soja 015,%L1172
%L1173:
	move 1,010
	movei 2,0
	movei 3,0777776(017)
	pushj 17,dsh_parse_uint
	hrroi 4,0777776
	jumpn 1,%L1170
	jrst %L1180
%L1201:
	move 4,012
	jrst %L1170
%L1180:
	movei 6,1
	movem 6,(017)
%L1172:
	seto 013,
	setzb 016,012
	addi 011,0110
%L1198:
	move 010,(011)
	addi 011,1
	jumpe 010,%L1185
	jumpl 015,%L1189
	came 012,015
	jrst %L1185
%L1189:
	skipn (017)
	jrst %L1187
	movei 4,0777776(017)
	move 6,(010)
	came 6,(4)
	jrst %L1185
%L1187:
	move 1,010
	pushj 17,dsh_job_state
	skipe 0777765(017)
	jrst %L1193
	cain 1,2
	jrst %L1185
%L1193:
	skipn 0777777(017)
	jrst %L1191
	caie 1,1
	jrst %L1185
%L1191:
	cain 014,2
	jrst %L1201
	move 1,010
	pushj 17,dsh_job_serial
	jumpl 013,%L1197
	move 3,1
	tlc 3,0400000
	move 4,016
	tlc 4,0400000
	camg 3,4
	jrst %L1185
%L1197:
	move 013,012
	move 016,1
%L1185:
	addi 012,1
	caig 012,3
	jrst %L1198
	move 4,013
%L1170:
	move 1,4
	move 016,0777767(017)
	movei 0,010
	hrli 0,0777770(017)
	blt 0,015
	sub 017,[012,,012]
	popj 17,

dsh_job_poll_one:
	add 017,[2,,2]
	movem 010,0777777(017)
	add 1,2
	skipn 010,0110(1)
	jrst %L1202
%L1204:
	move 1,(010)
	iori 1,0400
	movei 2,(017)
	movei 3,1
	pushj 17,dsys_wait
	jumple 1,%L1202
	movei 3,(017)
	ldb 4,[POINT 2,(3),17]
	caie 4,1
	jrst %L1210
	skipe 2(010)
	sos 2(010)
	came 1,1(010)
	jrst %L1212
	hrrz 2,(3)
	move 1,010
	pushj 17,dsh_job_set_status
%L1212:
	skipe 2(010)
	jrst %L1204
	move 1,010
	movei 2,2
	pushj 17,dsh_job_set_state
	jrst %L1202
%L1210:
	caie 4,2
	jrst %L1215
	move 1,010
	movei 2,1
	jrst %L1218
%L1215:
	caie 4,3
	jrst %L1204
	move 1,010
	movei 2,0
%L1218:
	pushj 17,dsh_job_set_state
	jrst %L1204
%L1202:
	move 010,0777777(017)
	sub 017,[2,,2]
	popj 17,

%LLC5:
	.word	0123124117120
	.word	0120105104000
%LLC3:
	.word	0104117116105
	.word	0
%LLC4:
	.word	0122125116116
	.word	0111116107000
dsh_builtin_jobs:
	add 017,[4,,4]
	movei 0,0777775(017)
	hrli 0,010
	blt 0,(017)
	move 013,1
	movei 1,2
	caie 2,1
	jrst %L1219
	movei 011,0
%L1225:
	move 1,013
	move 2,011
	pushj 17,dsh_job_poll_one
	addi 011,1
	cail 011,0
	cail 011,4
	trna
	jrst %L1225
	movei 011,0
	move 010,013
%L1270:
	skipn 1,0110(010)
	jrst %L1228
	pushj 17,dsh_job_state
	move 012,1
	movei 1,1
	movei 2,045
	pushj 17,u_putc
	move 2,011
	addi 2,1
	movei 1,1
	pushj 17,u_put_uint
	movei 1,1
	movei 2,040
	pushj 17,u_putc
	move 2,[POINT 9,%LLC5,8]
	cain 012,1
	jrst %L1249
	move 2,[POINT 9,%LLC3,8]
	caie 012,2
	move 2,[POINT 9,%LLC4,8]
%L1249:
	movei 1,1
	pushj 17,u_puts
	caie 012,2
	jrst %L1261
	movei 1,1
	movei 2,040
	pushj 17,u_putc
	move 1,0110(010)
	pushj 17,dsh_job_status
	move 2,1
	movei 1,1
	pushj 17,u_put_uint
%L1261:
	move 4,0110(010)
	skipn 4(4)
	jrst %L1264
	movei 1,1
	movei 2,040
	pushj 17,u_putc
	move 2,0110(010)
	addi 2,4
	movei 1,1
	pushj 17,dsh_s6_put
%L1264:
	movei 1,1
	pushj 17,u_crlf
	caie 012,2
	jrst %L1228
	move 1,013
	move 2,011
	pushj 17,dsh_job_release
%L1228:
	addi 010,1
	addi 011,1
	cail 011,0
	cail 011,4
	trna
	jrst %L1270
	movei 1,0
%L1219:
	movei 0,010
	hrli 0,0777775(017)
	blt 0,013
	sub 017,[4,,4]
	popj 17,

dsh_wait_job_slot:
	add 017,[7,,7]
	movei 0,0777772(017)
	hrli 0,010
	blt 0,0777776(017)
	move 011,1
	move 014,2
	move 012,3
	move 4,1
	add 4,2
	movei 3,0
	skipn 010,0110(4)
	jrst %L1275
	pushj 17,dsh_job_poll_one
	move 1,010
	pushj 17,dsh_job_state
	caie 1,2
	jrst %L1277
	move 1,010
	pushj 17,dsh_job_status
	move 013,1
	jrst %L1300
%L1277:
	jumpe 012,%L1282
	skipn 0136(011)
	jrst %L1282
	move 1,010
	pushj 17,dsh_job_tty_mode
	move 3,1
	cain 1,017
	movei 3,7
	move 1,011
	move 2,(010)
	pushj 17,dsh_tty_give
%L1282:
	move 1,010
	pushj 17,dsh_job_state
	caie 1,1
	jrst %L1286
	movei 3,1
	jumpe 012,%L1275
%L1286:
	move 1,010
	pushj 17,dsh_job_state
	caie 1,1
	jrst %L1289
	move 2,(010)
	andi 2,0377
	iori 2,02000
	movei 1,7
	pushj 17,dsys_procctl
	jumpge 1,%L1292
	jumpe 012,%L1293
	skipn 0136(011)
	jrst %L1293
	move 1,011
	pushj 17,dsh_tty_take
%L1293:
	movei 3,1
	jrst %L1275
%L1292:
	move 1,010
	movei 2,0
	pushj 17,dsh_job_set_state
%L1289:
	move 1,010
	pushj 17,dsh_job_status
	movem 1,(017)
	movei 6,1
	movem 6,0777777(017)
	move 1,011
	move 2,(010)
	move 3,1(010)
	move 4,2(010)
	pushj 17,dsh_wait_pgrp
	move 013,1
	jumpe 012,%L1295
	skipn 0136(011)
	jrst %L1295
	pushj 17,dsh_tty_mode
	move 012,1
	cain 1,017
	jrst %L1296
	move 1,010
	pushj 17,dsh_job_state
	caie 1,1
	jrst %L1296
	move 1,010
	move 2,012
	pushj 17,dsh_job_set_tty
%L1296:
	move 1,011
	pushj 17,dsh_tty_take
%L1295:
	caie 013,1
	jrst %L1300
	move 1,010
	pushj 17,dsh_job_state
	cain 1,1
	jrst %L1299
%L1300:
	move 1,011
	move 2,014
	pushj 17,dsh_job_release
%L1299:
	move 3,013
%L1275:
	move 1,3
	movei 0,010
	hrli 0,0777772(017)
	blt 0,014
	sub 017,[7,,7]
	popj 17,

dsh_builtin_job_control:
	add 017,[4,,4]
	movem 010,0777775(017)
	movem 011,0777776(017)
	movem 012,0777777(017)
	move 011,1
	move 6,3
	move 010,4
	movei 4,2
	cail 2,0
	cail 2,3
	jrst %L1303
	caie 010,014
	jrst %L1305
	caie 2,1
	jrst %L1305
	setzb 1,012
	move 010,011
	addi 010,0110
%L1311:
	move 4,(010)
	addi 010,1
	jumpe 4,%L1308
	move 1,011
	move 2,012
	movei 3,0
	pushj 17,dsh_wait_job_slot
%L1308:
	addi 012,1
	move 4,1
	cail 012,0
	cail 012,4
	jrst %L1303
	jrst %L1311
%L1305:
	movei 7,016
	came 010,7
	tdza 4,4
	movei 4,1
	movei 7,014
	came 010,7
	tdza 3,3
	movei 3,1
	movem 3,(017)
	move 1,011
	move 3,6
	pushj 17,dsh_job_find
	move 2,1
	movei 4,2
	camn 1,[-2]
	jrst %L1303
	movei 4,1
	jumpl 1,%L1303
	cain 010,016
	jrst %L1314
	movei 6,015
	came 010,6
	tdza 3,3
	movei 3,1
	move 1,011
	move 010,0777775(017)
	move 011,0777776(017)
	move 012,0777777(017)
	sub 017,[4,,4]
	jrst dsh_wait_job_slot
%L1314:
	add 011,1
	move 010,0110(011)
	move 2,(010)
	andi 2,0377
	iori 2,02000
	movei 1,7
	pushj 17,dsys_procctl
	movei 4,1
	jumpl 1,%L1303
	move 1,010
	movei 2,0
	pushj 17,dsh_job_set_state
	movei 4,0
%L1303:
	move 1,4
	move 010,0777775(017)
	move 011,0777776(017)
	move 012,0777777(017)
	sub 017,[4,,4]
	popj 17,

dsh_pipeline_collect:
	push 017,010
	push 017,011
	push 017,012
	move 012,1
	move 011,2
	move 010,3
	move 4,(1)
	andi 4,037
	caie 4,5
	jrst %L1319
	movei 2,0
	pushj 17,pf62_child
	move 2,011
	move 3,010
	pushj 17,dsh_pipeline_collect
	jumpn 1,%L1324
	move 1,012
	movei 2,1
	pushj 17,pf62_child
	move 2,011
	move 3,010
	pushj 17,dsh_pipeline_collect
	movei 4,0
	jumpe 1,%L1318
	jrst %L1324
%L1319:
	caie 4,1
	jrst %L1324
	move 4,(3)
	cail 4,0
	cail 4,010
	trna
	jrst %L1323
%L1324:
	seto 4,
	jrst %L1318
%L1323:
	add 011,4
	movem 1,(011)
	aos (3)
	movei 4,0
%L1318:
	move 1,4
	pop 017,012
	pop 017,011
	pop 017,010
	popj 17,

dsh_pipeline_label:
	add 017,[4,,4]
	movei 0,0777775(017)
	hrli 0,010
	blt 0,(017)
	move 011,1
	move 012,2
	move 010,3
	move 1,3
	pushj 17,dsh_s6_clear
	movei 013,0
	tlc 012,0400000
	camge 012,[-0377777777777]
	jrst %L1326
	skipl 6,(010)
	cail 6,0100
	jrst %L1326
%L1342:
	jumpe 013,%L1332
	move 1,010
	movei 2,040
	pushj 17,dsh_s6_append
	jumpn 1,%L1326
	move 1,010
	movei 2,041
	pushj 17,dsh_s6_append
	jumpn 1,%L1326
	move 1,010
	movei 2,040
	pushj 17,dsh_s6_append
	jumpn 1,%L1326
%L1332:
	move 2,(011)
	addi 011,1
	ldb 4,[POINT 10,(2),30]
	addi 2,1
	sub 2,4
	move 1,010
	pushj 17,dsh_s6_append_record
	jumpn 1,%L1326
	aos 4,013
	tlc 4,0400000
	caml 4,012
	jrst %L1326
	skipl 6,(010)
	cail 6,0100
	trna
	jrst %L1342
%L1326:
	movei 0,010
	hrli 0,0777775(017)
	blt 0,013
	sub 017,[4,,4]
	popj 17,

dsh_s6_from_text:
	push 017,010
	push 017,011
	push 017,012
	move 012,1
	move 010,2
	pushj 17,dsh_s6_clear
	movei 011,0
	jrst %L1345
%L1359:
	move 2,7
	add 6,010
	move 4,010
	hrr 4,6
	jumpe 7,%L1358
	hllz 3,4
%L1357:
	ibp 3
	sojn 2,%L1357	; decrement_and_branch_until_zero
	add 4,3
	hll 4,3
%L1358:
	ldb 2,4
	move 1,012
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L1344
	addi 011,1
%L1345:
	move 1,011
	andi 1,3
	move 7,1
	move 6,011
	ash 6,-2	; ashrsi3_pointer
	move 4,010
	add 4,6
	move 2,010
	hrr 2,4
	jumpe 1,%L1351
	hllz 3,2
%L1350:
	ibp 3
	sojn 1,%L1350	; decrement_and_branch_until_zero
	move 4,2
	add 4,3
	hll 4,3
	move 2,4
%L1351:
	ldb 2,2
	jumpn 2,%L1359
	movei 4,0
%L1344:
	move 1,4
	pop 017,012
	pop 017,011
	pop 017,010
	popj 17,

dsh_cancel_group:
	add 017,[6,,6]
	movei 0,0777773(017)
	hrli 0,010
	blt 0,0777776(017)
	move 011,1
	move 010,2
	move 012,3
	move 013,4
	andi 2,0377
	iori 2,0400
	movei 1,7
	pushj 17,dsys_procctl
	setzm (017)
	setzm 0777777(017)
	move 1,011
	move 2,010
	move 3,012
	move 4,013
	pushj 17,dsh_wait_pgrp
	movei 0,010
	hrli 0,0777773(017)
	blt 0,013
	sub 017,[6,,6]
	popj 17,

%LLC6:
	.word	0104123110072
	.word	040112117102
	.word	040124101102
	.word	0114105040106
	.word	0125114114000
dsh_publish_background:
	add 017,[011,,011]
	movei 0,0777770(017)
	hrli 0,010
	blt 0,0777774(017)
	move 011,1
	move 012,2
	move 013,3
	move 014,4
	setzm (017)
	setzm 0777777(017)
	movei 6,017
	movem 6,0777776(017)
	move 6,0777766(017)
	movem 6,0777775(017)
	pushj 17,dsh_job_store
	move 010,1
	jumpge 1,%L1362
	movei 1,2
	move 2,[POINT 9,%LLC6,8]
	pushj 17,u_puts
	movei 1,2
	pushj 17,u_crlf
	move 1,011
	move 2,012
	move 3,013
	move 4,014
	pushj 17,dsh_cancel_group
	movei 1,2
	jrst %L1361
%L1362:
	movei 1,1
	movei 2,045
	pushj 17,u_putc
	move 2,010
	addi 2,1
	movei 1,1
	pushj 17,u_put_uint
	movei 1,1
	pushj 17,u_crlf
	movei 1,0
%L1361:
	movei 0,010
	hrli 0,0777770(017)
	blt 0,014
	sub 017,[011,,011]
	popj 17,

shape:
	.long	16
	.long	20
	.long	18
	.long	18
	.long	18
	.long	18
	.long	17
	.long	19
	.long	21
	.long	18
	.long	18
	.long	17
	.long	0
	.long	29
	.long	29
	.long	22
	.long	17
children:
	move 4,1
	move 3,1
	andi 3,037
	move 1,shape(3)
	andi 1,3
	cain 3,7
	jrst %L1368
	caie 3,017
	jrst %L1367
%L1368:
	lsh 4,-031
	trnn 4,1
	subi 1,1
%L1367:
	popj 17,

	.globl	pf62_child
pf62_child:
	push 017,010
	push 017,011
	move 011,1
	move 010,2
	move 1,(1)
	pushj 17,children
	tlc 010,0400000
	move 4,1
	tlc 4,0400000
	movei 3,0
	caml 010,4
	jrst %L1369
	subi 011,1
	sos 4,1
	tlc 4,0400000
	camg 4,010
	jrst %L1377
%L1375:
	ldb 4,[POINT 10,(011),30]
	sub 011,4
	sos 4,1
	tlc 4,0400000
	camle 4,010
	jrst %L1375
%L1377:
	move 3,011
%L1369:
	move 1,3
	pop 017,011
	pop 017,010
	popj 17,

check:
	add 017,[013,,013]
	movem 016,0777766(017)
	movei 0,0777767(017)
	hrli 0,010
	blt 0,0777774(017)
	movem 1,0777775(017)
	move 7,3
	move 016,4
	jumpe 2,%L1422
	skipn (4)
	jrst %L1422
	sos 5,(4)
	movem 5,0777776(017)
	move 6,0777775(017)
	subi 6,1
	movem 6,0777777(017)
	move 4,6
	add 4,2
	move 014,(4)
	move 015,014
	andi 015,037
	move 012,014
	lsh 012,-024
	andi 012,037
	move 013,014
	lsh 013,-031
	andi 013,0777
	cail 015,0
	cail 015,021
	jrst %L1422
	skipn 1,shape(015)
	jrst %L1422
	move 4,014
	lsh 4,-042
	jumpn 4,%L1422
	move 4,014
	lsh 4,-5
	andi 4,01777
	came 4,2
	jrst %L1422
	move 6,012
	tlc 6,0400000
	camle 6,[-0377777777750]
	jrst %L1422
	movei 5,017
	came 015,5
	tdza 3,3
	movei 3,1
	skipe 4,7
	movei 4,1
	came 3,4
	jrst %L1422
	trnn 1,4
	jrst %L1384
	jumpn 012,%L1385
	jrst %L1422
%L1384:
	jumpn 012,%L1422
%L1385:
	trnn 1,010
	jrst %L1382
	caie 012,1
	jrst %L1422
%L1382:
	caie 015,1
	jrst %L1386
	move 4,013
	andi 4,6
	cain 4,4
	jrst %L1422
	trnn 013,010
	jrst %L1389
	move 4,013
	lsh 4,-4
	tlc 4,0400000
	caml 4,6
	jrst %L1422
	jrst %L1387
%L1389:
	move 4,013
	lsh 4,-4
	jumpn 4,%L1422
%L1387:
	move 4,013
	andi 4,1
	add 012,4
	move 4,013
	lsh 4,-1
	andi 4,1
	add 012,4
	jrst %L1391
%L1386:
	cain 015,7
	jrst %L1395
	caie 015,017
	jrst %L1393
%L1395:
	cail 013,0
	cail 013,2
	jrst %L1422
	jrst %L1391
%L1393:
	jumpn 013,%L1422
%L1391:
	move 010,2
	subi 010,1
	move 1,014
	pushj 17,children
	move 011,1
	jumpe 1,%L1429
%L1411:
	subi 011,1
	jumpe 010,%L1422
	move 4,0777777(017)
	add 4,010
	ldb 2,[POINT 10,(4),30]
	jumpe 2,%L1422
	move 3,2
	tlc 3,0400000
	move 4,010
	tlc 4,0400000
	camle 3,4
	jrst %L1422
	sub 010,2
	move 1,0777775(017)
	add 1,010
	movei 3,0
	cain 015,016
	jrst %L1410
	caie 015,017
	jrst %L1409
	cain 011,1
%L1410:
	movei 3,1
%L1409:
	move 6,0777764(017)
	movem 6,(017)
	move 4,016
	pushj 17,check
	seto 2,
	jumpn 1,%L1378
	jumpn 011,%L1411
%L1429:
	move 3,014
	lsh 3,-017
	andi 3,037
	move 4,0777776(017)
	sub 4,(016)
	addi 4,1
	seto 2,
	came 3,4
	jrst %L1378
	move 011,0777775(017)
	movei 014,0
	tlc 012,0400000
	camge 012,[-0377777777777]
	jrst %L1431
%L1425:
	jumpe 010,%L1422
	move 5,0777764(017)
	skipn (5)
	jrst %L1422
	move 6,0777764(017)
	sos (6)
	hrrz 4,(011)
	cail 4,0
	cail 4,0101
	jrst %L1422
	move 3,(011)
	ldb 4,[POINT 4,3,17]
	caie 4,1
	jrst %L1422
	lsh 3,-027
	cail 3,0
	cail 3,020
	jrst %L1422
	caie 015,1
	jrst %L1421
	trnn 013,010
	jrst %L1421
	move 4,013
	lsh 4,-4
	came 014,4
	jrst %L1421
	move 4,(011)
	and 4,[020000000]
	jumpn 4,%L1422
	jumpe 3,%L1421
%L1422:
	seto 2,
	jrst %L1378
%L1421:
	move 1,011
	pushj 17,dsh_record_words
	move 3,1
	tlc 3,0400000
	move 4,010
	tlc 4,0400000
	camle 3,4
	jrst %L1422
	sub 010,1
	add 011,1
	aos 4,014
	tlc 4,0400000
	camge 4,012
	jrst %L1425
%L1431:
	skipe 010
	tdza 4,4
	movei 4,1
	move 2,4
	subi 2,1
%L1378:
	move 1,2
	move 016,0777766(017)
	movei 0,010
	hrli 0,0777767(017)
	blt 0,015
	sub 017,[013,,013]
	popj 17,

	.globl	pf62_validate
pf62_validate:
	add 017,[3,,3]
	movei 6,020
	movem 6,0777777(017)
	movei 6,040
	movem 6,0777776(017)
	jumpe 1,%L1437
	jumpe 2,%L1437
	cail 2,0
	cail 2,01021
	trna
	jrst %L1436
%L1437:
	seto 1,
	jrst %L1435
%L1436:
	movei 4,0777776(017)
	movem 4,(017)
	movei 3,0
	movei 4,0777777(017)
	pushj 17,check
%L1435:
	sub 017,[3,,3]
	popj 17,

ir60_run_records:
	push 017,010
	push 017,011
	move 011,1
	move 010,2
	move 4,(2)
	andi 4,037
	caie 4,2
	jrst %L1448
%L1446:
	move 1,010
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,011
	pushj 17,ir60_run_records
	skipe 0140(011)
	jrst %L1440
	move 1,010
	movei 2,1
	pushj 17,pf62_child
	move 010,1
	move 4,(1)
	andi 4,037
	cain 4,2
	jrst %L1446
%L1448:
	ldb 4,[POINT 5,(010),20]
	movem 4,dsh_nodes_active
	move 1,011
	move 2,010
	pushj 17,dsh_exec_node
	setzm dsh_nodes_active
%L1440:
	pop 017,011
	pop 017,010
	popj 17,

ir59_transfer:
	add 017,[4,,4]
	movei 0,0777775(017)
	hrli 0,010
	blt 0,(017)
	move 012,1
	move 011,2
	move 010,3
	move 013,4
	jumpe 3,%L1460
%L1458:
	jumpe 013,%L1453
	move 1,012
	move 2,011
	move 3,010
	pushj 17,dsys_write_words
	jrst %L1454
%L1453:
	move 1,012
	move 2,011
	move 3,010
	pushj 17,dsys_read_words
%L1454:
	jumple 1,%L1456
	move 3,1
	tlc 3,0400000
	move 4,010
	tlc 4,0400000
	camg 3,4
	jrst %L1455
%L1456:
	seto 1,
	jrst %L1449
%L1455:
	add 011,1
	sub 010,1
	jumpn 010,%L1458
%L1460:
	movei 1,0
%L1449:
	movei 0,010
	hrli 0,0777775(017)
	blt 0,013
	sub 017,[4,,4]
	popj 17,

	.globl	dsh_ir_worker_v62
dsh_ir_worker_v62:
	add 017,[6,,6]
	movei 0,0777773(017)
	hrli 0,010
	blt 0,0777776(017)
	move 012,1
	movei 013,2
	movei 1,0
	movei 2,0777777(017)
	movei 3,1
	movei 4,0
	pushj 17,ir59_transfer
	jumpn 1,%L1463
	movei 4,0777777(017)
	skipn 010,(4)
	jrst %L1463
	cail 010,0
	cail 010,01021
	trna
	jrst %L1462
%L1463:
	movei 1,2
	jrst %L1461
%L1462:
	move 1,010
	pushj 17,dsh_heap_alloc
	move 011,1
	movei 1,2
	jumpe 011,%L1461
	movei 1,0
	move 2,011
	move 3,010
	movei 4,0
	pushj 17,ir59_transfer
	jumpn 1,%L1467
	movei 2,(017)
	movei 3,1
	pushj 17,dsys_read_words
	jumpn 1,%L1467
	move 1,011
	move 2,010
	pushj 17,pf62_validate
	jumpn 1,%L1467
	add 010,011
	subi 010,1
	move 1,012
	move 2,010
	pushj 17,ir60_run_records
	move 013,1
%L1467:
	move 1,011
	pushj 17,dsh_heap_free
	move 1,013
%L1461:
	movei 0,010
	hrli 0,0777773(017)
	blt 0,013
	sub 017,[6,,6]
	popj 17,

%LLC7:
	.word	0102105107111
	.word	0116000000000
dsh_exec_background_group:
	add 017,[026,,026]
	movem 016,0777753(017)
	movei 0,0777754(017)
	hrli 0,010
	blt 0,0777761(017)
	move 014,1
	move 010,2
	movei 016,0777762(017)
	move 1,016
	move 2,[POINT 9,%LLC7,8]
	pushj 17,dsh_s6_from_text
	movei 4,2
	jumpn 1,%L1476
	move 1,010
	movei 2,0
	pushj 17,pf62_child
	move 012,1
	ldb 4,[POINT 10,(1),30]
	movem 4,0777777(017)
	pushj 17,dsys_pipe
	movei 4,2
	camn 1,[-1]
	jrst %L1476
	hlrz 010,1
	hrrz 013,1
	movei 015,0777776(017)
	movem 015,(017)
	move 1,014
	movei 2,0
	move 3,010
	movei 4,1
	pushj 17,dsh_launch_worker
	move 011,1
	move 1,010
	pushj 17,dsys_close
	jumpe 011,%L1488
	move 1,013
	pushj 17,dsys_close
	move 4,011
	jrst %L1476
%L1488:
	move 1,013
	movei 2,0777777(017)
	movei 3,1
	movei 4,1
	pushj 17,ir59_transfer
	move 011,1
	jumpn 1,%L1491
	ldb 4,[POINT 10,(012),30]
	addi 012,1
	sub 012,4
	move 1,013
	move 2,012
	movei 4,0777777(017)
	move 3,(4)
	movei 4,1
	pushj 17,ir59_transfer
	move 011,1
%L1491:
	move 1,013
	pushj 17,dsys_close
	jumpe 011,%L1496
	move 1,014
	move 2,(015)
	move 3,2
	movei 4,1
	pushj 17,dsh_cancel_group
	movei 4,2
	jrst %L1476
%L1496:
	movem 016,(017)
	move 1,014
	move 2,(015)
	move 3,2
	movei 4,1
	pushj 17,dsh_publish_background
	move 4,1
%L1476:
	move 1,4
	move 016,0777753(017)
	movei 0,010
	hrli 0,0777754(017)
	blt 0,015
	sub 017,[026,,026]
	popj 17,

dsh_exec_pipeline:
	add 017,[047,,047]
	movem 016,0777732(017)
	movei 0,0777733(017)
	hrli 0,010
	blt 0,0777740(017)
	move 011,1
	movem 3,0777767(017)
	setzm 0777765(017)
	movei 010,0777755(017)
	move 1,2
	move 2,010
	movei 3,0777765(017)
	pushj 17,dsh_pipeline_collect
	jumpn 1,%L1501
	movei 6,0777765(017)
	movem 6,0777774(017)
	skipe 2,(6)
	jrst %L1500
%L1501:
	movei 1,0176
	jrst %L1499
%L1500:
	movei 7,0777741(017)
	movem 7,0777772(017)
	move 1,010
	move 3,7
	pushj 17,dsh_pipeline_label
	movei 015,0
	setom 0777771(017)
	setom 0777770(017)
	movei 014,0
	move 6,0777774(017)
	move 2,(6)
	cail 2,0
	cail 2,1
	trna
	jrst %L1555
%L1529:
	skipe 010,014
	movei 010,1
	addi 010,1
	seto 016,
	seto 013,
	move 7,014
	addi 7,1
	movem 7,0777773(017)
	move 3,7
	tlc 3,0400000
	move 4,2
	tlc 4,0400000
	caml 3,4
	jrst %L1518
	pushj 17,dsys_pipe
	camn 1,[-1]
	jrst %L1557
	hlrz 016,1
	hrrz 013,1
%L1518:
	move 3,0777770(017)
	caige 3,0
	movei 3,0
	move 6,013
	jumpge 013,%L1521
	movei 6,1
%L1521:
	setom 0777766(017)
	movei 4,0777741(017)
	add 4,014
	movei 7,1
	movem 7,(017)
	movem 010,0777777(017)
	movem 015,0777776(017)
	movei 010,0777766(017)
	movem 010,0777775(017)
	move 1,011
	move 2,014(4)
	move 4,6
	pushj 17,dsh_exec_simple_node
	move 012,1
	jumpn 1,%L1520
	skipge (010)
	jrst %L1557
	skipge 0777770(017)
	jrst %L1525
	move 1,0777770(017)
	pushj 17,dsys_close
%L1525:
	jumpl 013,%L1526
	move 1,013
	pushj 17,dsys_close
%L1526:
	movem 016,0777770(017)
	jumpn 014,%L1527
	move 015,(010)
	skipe 0777767(017)
	jrst %L1527
	skipn 0137(011)
	jrst %L1527
	skipn 0136(011)
	jrst %L1527
	move 1,011
	move 2,015
	movei 3,7
	pushj 17,dsh_tty_give
%L1527:
	movei 4,0777766(017)
	move 4,(4)
	movem 4,0777771(017)
	move 014,0777773(017)
	move 3,014
	tlc 3,0400000
	move 6,0777774(017)
	move 2,(6)
	move 4,2
	tlc 4,0400000
	camge 3,4
	jrst %L1529
%L1555:
	skipn 0777767(017)
	jrst %L1530
	move 7,0777772(017)
	movem 7,(017)
	move 1,011
	move 2,015
	move 3,0777771(017)
	movei 4,0777765(017)
	move 4,(4)
	pushj 17,dsh_publish_background
	jrst %L1499
%L1530:
	setzm (017)
	movei 6,1
	movem 6,0777777(017)
	move 1,011
	move 2,015
	move 3,0777771(017)
	movei 4,0777765(017)
	move 4,(4)
	pushj 17,dsh_wait_pgrp
	move 012,1
	caie 1,1
	jrst %L1533
	movei 014,0
	move 010,011
%L1547:
	skipn 1,0110(010)
	jrst %L1536
	move 7,(1)
	came 7,015
	jrst %L1536
	addi 1,4
	move 2,0777772(017)
	pushj 17,dsh_s6_copy
	skipn 0137(011)
	jrst %L1533
	skipn 0136(011)
	jrst %L1533
	pushj 17,dsh_tty_mode
	move 2,1
	cain 1,017
	jrst %L1533
	move 1,0110(010)
	pushj 17,dsh_job_set_tty
	jrst %L1533
%L1536:
	addi 010,1
	addi 014,1
	cail 014,0
	cail 014,4
	trna
	jrst %L1547
%L1533:
	skipn 0137(011)
	jrst %L1553
	jrst %L1559
%L1557:
	movei 012,2
%L1520:
	skipge 0777770(017)
	jrst %L1549
	move 1,0777770(017)
	pushj 17,dsys_close
%L1549:
	jumpl 016,%L1550
	move 1,016
	pushj 17,dsys_close
%L1550:
	jumpl 013,%L1551
	move 1,013
	pushj 17,dsys_close
%L1551:
	jumpe 015,%L1552
	move 1,011
	move 2,015
	move 3,0777771(017)
	move 4,014
	pushj 17,dsh_cancel_group
%L1552:
	skipe 0777767(017)
	jrst %L1553
	skipn 0137(011)
	jrst %L1553
	skipn 0136(011)
	jrst %L1553
%L1559:
	move 1,011
	pushj 17,dsh_tty_take
%L1553:
	move 1,012
%L1499:
	move 016,0777732(017)
	movei 0,010
	hrli 0,0777733(017)
	blt 0,015
	sub 017,[047,,047]
	popj 17,

dsh_exec_loop:
	add 017,[4,,4]
	movei 0,0777775(017)
	hrli 0,010
	blt 0,(017)
	move 010,1
	move 011,2
	move 013,3
	movei 012,0
%L1561:
	move 1,011
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,010
	pushj 17,dsh_exec_node
	jumpn 013,%L1569
	jumpn 1,%L1560
	jrst %L1564
%L1569:
	jumpe 1,%L1560
%L1564:
	move 1,011
	movei 2,1
	pushj 17,pf62_child
	move 2,1
	move 1,010
	pushj 17,dsh_exec_node
	move 012,1
	skipe 0140(010)
	jrst %L1560
	skipn 0142(010)
	jrst %L1561
%L1560:
	move 1,012
	movei 0,010
	hrli 0,0777775(017)
	blt 0,013
	sub 017,[4,,4]
	popj 17,

dsh_exec_for:
	add 017,[036,,036]
	movei 0,0777743(017)
	hrli 0,010
	blt 0,0777750(017)
	move 012,1
	move 011,2
	move 1,2
	movei 2,0
	pushj 17,ir58_arg
	move 2,1
	movei 015,0777765(017)
	move 1,015
	pushj 17,dsh_s6_from_counted
	move 1,011
	movei 2,1
	pushj 17,ir58_arg
	move 010,1
	movei 1,0
	movei 014,1
	ldb 4,[POINT 5,(011),15]
	cail 4,0
	cail 4,2
	trna
	jrst %L1570
%L1594:
	movei 013,0777751(017)
	move 1,012
	move 2,010
	move 3,013
	movei 4,0
	pushj 17,dsh_expand_record
	jumpn 1,%L1578
	move 1,012
	move 2,015
	move 3,013
	movei 4,0
	pushj 17,dsh_var_set
	jumpe 1,%L1577
%L1578:
	movei 1,2
	jrst %L1570
%L1577:
	move 1,010
	pushj 17,dsh_record_words
	add 010,1
	move 1,011
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,012
	pushj 17,dsh_exec_node
	skipe 0140(012)
	jrst %L1570
	skipe 0142(012)
	jrst %L1570
	addi 014,1
	ldb 4,[POINT 5,(011),15]
	move 3,014
	tlc 3,0400000
	tlc 4,0400000
	camge 3,4
	jrst %L1594
%L1570:
	movei 0,010
	hrli 0,0777743(017)
	blt 0,015
	sub 017,[036,,036]
	popj 17,

dsh_case_select:
	add 017,[042,,042]
	movem 016,0777737(017)
	movei 0,0777740(017)
	hrli 0,010
	blt 0,0777745(017)
	move 014,1
	move 010,2
	move 015,3
	ldb 4,[POINT 5,(2),15]
	caie 4,1
	jrst %L1635
	move 1,2
	movei 2,0
	pushj 17,ir58_arg
	move 2,1
	movei 016,0777746(017)
	move 1,014
	move 3,016
	movei 4,0
	pushj 17,dsh_expand_record
	jumpe 1,%L1598
%L1635:
	seto 1,
	jrst %L1597
%L1636:
	move 1,010
	movei 2,0
	pushj 17,pf62_child
	movem 1,(015)
	jrst %L1637
%L1598:
	move 1,010
	movei 2,0
	pushj 17,pf62_child
	move 010,1
	jumpe 1,%L1631
%L1629:
	move 4,(010)
	andi 4,037
	caie 4,017
	jrst %L1635
	ldb 4,[POINT 10,(010),30]
	aos 011,010
	sub 011,4
	subi 010,1
	movei 012,0
	ldb 4,[POINT 5,(010),15]
	cail 4,0
	cail 4,1
	trna
	jrst %L1633
%L1628:
	movei 013,0777762(017)
	move 1,014
	move 2,011
	move 3,013
	movei 4,0777776(017)
	pushj 17,dsh_expand_record
	jumpn 1,%L1635
	move 6,0777762(017)
	movem 6,(017)
	move 1,016
	move 2,013
	movei 3,0777776(017)
	movei 4,0
	pushj 17,dsh_wild_match
	jumpn 1,%L1636
	move 1,011
	pushj 17,dsh_record_words
	add 011,1
	addi 012,1
	ldb 4,[POINT 5,(010),15]
	move 3,012
	tlc 3,0400000
	tlc 4,0400000
	camge 3,4
	jrst %L1628
%L1633:
	move 1,010
	movei 2,1
	pushj 17,pf62_child
	move 010,1
	jumpn 1,%L1629
%L1631:
	setzm (015)
%L1637:
	movei 1,0
%L1597:
	move 016,0777737(017)
	movei 0,010
	hrli 0,0777740(017)
	blt 0,015
	sub 017,[042,,042]
	popj 17,

dsh_exec_node_raw:
	add 017,[7,,7]
	movem 010,0777772(017)
	movem 011,0777773(017)
	move 011,1
	movem 2,0777774(017)
%L1639:
	movei 3,2
	skipn 2,0777774(017)
	jrst %L1638
	move 4,(2)
	andi 4,037
	jumpl 4,%L1674
	caile 4,020
	jrst %L1674
	jrst @%L1675(4)
%L1675:
	.word	.1644
	.word	.1645
	.word	.1649
	.word	.1649
	.word	.1649
	.word	.1667
	.word	.1657
	.word	.1649
	.word	.1658
	.word	.1660
	.word	.1660
	.word	.1668
	.word	.1673
	.word	.1672
	.word	.1661
	.word	.1674
	.word	.1666
%L1644:
	movei 3,0
	jrst %L1638
%L1645:
	setzm (017)
	setzm 0777777(017)
	setzm 0777776(017)
	setzm 0777775(017)
	move 1,011
	movei 3,0
	movei 4,1
	pushj 17,dsh_exec_simple_node
	jrst %L1676
%L1649:
	move 1,0777774(017)
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,011
	pushj 17,dsh_exec_node
	move 2,1
	skipe 0140(011)
	jrst %L1651
	skipn 0142(011)
	jrst %L1650
%L1651:
	move 3,2
	jrst %L1638
%L1650:
	move 1,0777774(017)
	move 4,(1)
	andi 4,037
	caie 4,3
	jrst %L1652
	move 3,2
	jumpn 2,%L1638
%L1652:
	move 4,(1)
	andi 4,037
	caie 4,4
	jrst %L1653
	movei 3,0
	jumpe 2,%L1638
%L1653:
	move 4,(1)
	andi 4,037
	caie 4,7
	jrst %L1654
	jumpe 2,%L1654
	movei 2,2
	pushj 17,pf62_child
	movem 1,0777774(017)
	movei 3,0
	jumpe 1,%L1638
	jrst %L1639
%L1654:
	move 1,0777774(017)
	movei 2,1
	pushj 17,pf62_child
	movem 1,0777774(017)
	jrst %L1639
%L1657:
	move 1,0777774(017)
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,011
	pushj 17,dsh_exec_node
	skipe 1
	tdza 3,3
	movei 3,1
	jrst %L1638
%L1658:
	move 1,011
	move 2,0777774(017)
	pushj 17,dsh_exec_for
	jrst %L1676
%L1660:
	move 3,(2)
	andi 3,037
	movei 6,012
	came 3,6
	tdza 3,3
	movei 3,1
	move 1,011
	pushj 17,dsh_exec_loop
	jrst %L1676
%L1661:
	move 1,011
	move 2,0777774(017)
	movei 3,0777774(017)
	pushj 17,dsh_case_select
	movei 3,2
	jumpn 1,%L1638
	movei 3,0
	movei 4,0777774(017)
	skipn (4)
	jrst %L1638
	jrst %L1639
%L1666:
	movei 010,0777774(017)
	move 1,(010)
	movei 2,0
	pushj 17,pf62_child
	movem 1,(010)
	jrst %L1639
%L1667:
	move 1,011
	movei 4,0777774(017)
	move 2,(4)
	movei 3,0
	jrst %L1677
%L1668:
	movei 010,0777774(017)
	move 1,(010)
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	movem 1,(010)
	move 3,1
	move 4,(1)
	andi 4,037
	cain 4,5
	jrst %L1670
	caie 4,1
	jrst %L1669
%L1670:
	move 1,011
	move 2,3
	movei 3,1
%L1677:
	pushj 17,dsh_exec_pipeline
	jrst %L1676
%L1669:
	caie 4,020
	jrst %L1673
	move 1,011
	pushj 17,dsh_exec_background_group
	jrst %L1676
%L1672:
	move 1,011
	movei 4,0777774(017)
	move 2,(4)
	pushj 17,dsh_define_function
%L1676:
	move 3,1
	jrst %L1638
%L1673:
	movei 3,0176
	jrst %L1638
%L1674:
	movei 3,2
%L1638:
	move 1,3
	move 010,0777772(017)
	move 011,0777773(017)
	sub 017,[7,,7]
	popj 17,

dsh_exec_node:
	push 017,010
	move 010,1
	pushj 17,dsh_exec_node_raw
	movem 1,0134(010)
	pop 017,010
	popj 17,

dsh_script_depth:
	add 017,[6,,6]
	movei 0,0777773(017)
	hrli 0,010
	blt 0,(017)
	move 015,1
	move 011,2
	move 013,3
	move 010,3(1)
	movei 014,0
	tlc 013,0400000
	camge 013,[-0377777777777]
	jrst %L1691
%L1689:
	move 1,011
	pushj 17,dsh_record_kw
	move 012,1
	move 1,011
	pushj 17,dsh_record_words
	add 011,1
	cail 012,1
	cail 012,010
	jrst %L1685
	aoja 010,%L1682
%L1685:
	cail 012,010
	cail 012,014
	jrst %L1682
	hrroi 1,0777772
	sojl 010,%L1679	; decrement_and_branch_until_zero
%L1682:
	aos 4,014
	tlc 4,0400000
	camge 4,013
	jrst %L1689
%L1691:
	movem 010,3(015)
	movei 1,0
%L1679:
	movei 0,010
	hrli 0,0777773(017)
	blt 0,015
	sub 017,[6,,6]
	popj 17,

	.globl	dsh_script_init
dsh_script_init:
	push 017,010
	move 010,1
	jumpe 1,%L1692
	move 1,(1)
	pushj 17,dsh_heap_free
	setzm (010)
	setzm 1(010)
	setzm 2(010)
	setzm 3(010)
%L1692:
	pop 017,010
	popj 17,

dsh_script_append:
	add 017,[020,,020]
	movem 016,0777761(017)
	movei 0,0777762(017)
	hrli 0,010
	blt 0,0777767(017)
	move 013,1
	movem 2,0777774(017)
	skipn 012,2(1)
	jrst %L1697
	hrroi 1,0777773
	cail 012,0
	cail 012,040
	jrst %L1696
	addi 012,1
%L1697:
	movei 2,040
	sub 2,012
	setzm (017)
	movei 6,0777770(017)
	movem 6,0777775(017)
	movem 6,0777777(017)
	move 1,0777774(017)
	movei 3,0777771(017)
	movei 4,0
	pushj 17,pf63_lex
	move 011,1
	jumpn 1,%L1702
	movei 7,0777771(017)
	movem 7,0777776(017)
	skipe (7)
	jrst %L1701
%L1702:
	move 1,011
	jrst %L1696
%L1701:
	move 011,1(013)
	move 4,011
	move 6,0777775(017)
	add 4,(6)
	skipe 014,012
	movei 014,1
	add 014,4
	move 010,(013)
	move 015,010
	move 1,010
	move 2,014
	pushj 17,dsh_heap_grow
	jumpn 1,%L1704
	move 1,014
	pushj 17,dsh_heap_alloc
	move 010,1
	hrroi 1,0777773
	jumpe 010,%L1696
	movei 1,0
	move 6,011
	tlc 6,0400000
	camge 6,[-0377777777777]
	jrst %L1704
	move 2,010
	move 3,015
%L1712:
	move 7,(3)
	movem 7,(2)
	addi 3,1
	addi 2,1
	aos 4,1
	tlc 4,0400000
	camge 4,6
	jrst %L1712
%L1704:
	jumpe 012,%L1713
	move 4,010
	add 4,011
	movsi 6,2
	movem 6,(4)
	addi 011,1
%L1713:
	add 011,010
	movem 011,(017)
	movei 016,0777772(017)
	movem 016,0777777(017)
	move 1,0777774(017)
	move 7,0777776(017)
	move 2,(7)
	movei 3,0777773(017)
	movei 4,0
	pushj 17,pf63_lex
	move 011,1
	jumpn 1,%L1719
	movei 4,0777773(017)
	move 4,(4)
	move 6,0777776(017)
	came 4,(6)
	jrst %L1719
	move 016,(016)
	move 7,0777775(017)
	camn 016,(7)
	jrst %L1718
%L1719:
	camn 010,015
	jrst %L1720
	move 1,010
	pushj 17,dsh_heap_free
	jrst %L1721
%L1720:
	move 1,010
	move 2,1(013)
	pushj 17,dsh_heap_trim
%L1721:
	skipe 1,011
	jrst %L1696
	seto 1,
	jrst %L1696
%L1718:
	camn 010,015
	jrst %L1723
	move 1,015
	pushj 17,dsh_heap_free
%L1723:
	movem 010,(013)
	move 6,0777776(017)
	add 012,(6)
	movem 012,2(013)
	movem 014,1(013)
	movei 1,0
%L1696:
	move 016,0777761(017)
	movei 0,010
	hrli 0,0777762(017)
	blt 0,015
	sub 017,[020,,020]
	popj 17,

dsh_script_execute:
	add 017,[024,,024]
	movem 016,0777755(017)
	movei 0,0777756(017)
	hrli 0,010
	blt 0,0777763(017)
	movem 1,0777767(017)
	move 012,2
	move 016,3
	skipe 2,2(2)
	jrst %L1727
	move 1,012
	pushj 17,dsh_script_init
	setzb 1,(016)
	jrst %L1726
%L1727:
	move 014,dsh_nodes_active
	hrroi 1,0777773
	cail 014,0
	cail 014,020
	jrst %L1726
	move 010,2
	lsh 010,1
	movei 4,020
	sub 4,014
	move 2,010
	tlc 2,0400000
	move 3,4
	tlc 3,0400000
	camle 2,3
	move 010,4
	move 013,010
	add 013,1(012)
	move 011,(012)
	move 015,011
	move 1,011
	move 2,013
	pushj 17,dsh_heap_grow
	jumpe 1,%L1731
	skipn 4,1(012)
	jrst %L1754
	move 3,010
	add 3,011
	add 3,4
	add 4,011
	move 2,011
%L1737:
	subi 3,1
	subi 4,1
	move 6,(4)
	movem 6,(3)
	came 4,2
	jrst %L1737
%L1754:
	move 015,011
	add 015,010
	setzm (012)
	jrst %L1739
%L1731:
	move 1,013
	pushj 17,dsh_heap_alloc
	move 011,1
	hrroi 1,0777773
	jumpe 011,%L1726
%L1739:
	movem 010,(017)
	movei 7,0777764(017)
	movem 7,0777770(017)
	movem 7,0777777(017)
	movei 6,0777765(017)
	movem 6,0777771(017)
	movem 6,0777776(017)
	setzm 0777775(017)
	movei 010,0777766(017)
	movem 010,0777774(017)
	setzm 0777773(017)
	movei 7,dsh_transient_v43
	movem 7,0777772(017)
	move 1,015
	move 2,2(012)
	move 3,011
	move 4,013
	pushj 17,pf63_parse
	move 013,1
	move 1,012
	pushj 17,dsh_script_init
	jumpn 013,%L1748
	move 1,011
	move 2,(010)
	pushj 17,dsh_heap_trim
	move 7,014
	move 6,0777771(017)
	add 7,(6)
	movem 7,dsh_nodes_active
	move 010,dsh_script_workspace
	movem 012,dsh_script_workspace
	move 2,011
	move 6,0777770(017)
	add 2,(6)
	move 1,0777767(017)
	pushj 17,dsh_exec_node
	movem 1,(016)
	movem 010,dsh_script_workspace
	movem 014,dsh_nodes_active
	move 016,(016)
	move 7,0777767(017)
	movem 016,0134(7)
%L1748:
	move 1,011
	pushj 17,dsh_heap_free
	move 1,013
%L1726:
	move 016,0777755(017)
	movei 0,010
	hrli 0,0777756(017)
	blt 0,015
	sub 017,[024,,024]
	popj 17,

	.globl	dsh_script_feed
dsh_script_feed:
	add 017,[6,,6]
	movei 0,0777773(017)
	hrli 0,010
	blt 0,(017)
	move 013,1
	move 010,2
	move 2,3
	move 012,4
	move 015,0777771(017)
	jumpe 1,%L1757
	jumpe 010,%L1757
	jumpe 3,%L1757
	jumpe 4,%L1757
	jumpn 015,%L1756
%L1757:
	seto 4,
	jrst %L1755
%L1756:
	setzm (015)
	move 6,0134(1)
	movem 6,(4)
	move 011,2(010)
	move 014,1(010)
	move 1,010
	pushj 17,dsh_script_append
	move 4,1
	jumpn 1,%L1755
	came 011,2(010)
	jrst %L1759
	skipe 4,3(010)
	movei 4,1
	movem 4,(015)
	jrst %L1765
%L1759:
	skipe 4,011
	movei 4,1
	add 4,011
	move 3,014
	add 3,(010)
	skipe 2,011
	movei 2,1
	add 2,3
	move 3,2(010)
	sub 3,4
	move 1,010
	pushj 17,dsh_script_depth
	move 4,1
	jumpn 1,%L1755
	skipn 3(010)
	jrst %L1764
	movei 6,1
	movem 6,(015)
%L1765:
	movei 4,0
	jrst %L1755
%L1764:
	move 1,013
	move 2,010
	move 3,012
	pushj 17,dsh_script_execute
	move 4,1
%L1755:
	move 1,4
	movei 0,010
	hrli 0,0777773(017)
	blt 0,015
	sub 017,[6,,6]
	popj 17,

	.globl	dsh_script_finish
dsh_script_finish:
	jumpe 1,%L1768
	jumpe 2,%L1768
	jumpn 3,%L1767
%L1768:
	seto 4,
	jrst %L1766
%L1767:
	hrroi 4,0777772
	skipn 3(2)
	jrst dsh_script_execute
%L1766:
	move 1,4
	popj 17,

%LLC8:
	.word	0104123110072
	.word	040123131116
	.word	0124101130000
	.globl	dsh_execute_line
dsh_execute_line:
	add 017,[4,,4]
	movem 010,0777775(017)
	movem 011,0777776(017)
	movem 012,0777777(017)
	move 012,1
	move 010,2
	move 011,3
	move 1,3
	pushj 17,dsh_script_init
	move 1,011
	move 2,010
	pushj 17,dsh_script_append
	move 010,1
	jumpn 1,%L1771
	move 1,012
	move 2,011
	movei 3,(017)
	pushj 17,dsh_script_execute
	move 010,1
%L1771:
	move 1,011
	pushj 17,dsh_script_init
	jumpn 010,%L1774
	movei 4,(017)
	move 1,(4)
	jrst %L1770
%L1774:
	movei 1,2
	move 2,[POINT 9,%LLC8,8]
	pushj 17,u_puts
	movei 1,2
	pushj 17,u_crlf
	movei 1,2
%L1770:
	move 010,0777775(017)
	move 011,0777776(017)
	move 012,0777777(017)
	sub 017,[4,,4]
	popj 17,

	.bss
dsh_nodes_active:
	.space	4
dsh_script_workspace:
	.space	4
dsh_functions:
	.space	48
dsh_function_nodes_used:
	.space	4
