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
	caml 010,011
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
	addi 010,1
	camge 010,011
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
	caml 011,(1)
	jrst %L94
%L92:
	move 1,010
	move 2,011
	pushj 17,dsh_s6_get
	move 4,011
	cain 1,075
	jrst %L86
	addi 011,1
	camge 011,(010)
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
	jumpl 1,%L101
	movem 1,(010)
	movei 4,0
%L101:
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
	jrst %L103
	move 013,0133(1)
	move 011,0131(1)
	move 012,0132(1)
	camg 4,[-0377777777776]
	jrst %L105
	setzm 0131(1)
	move 6,3
	addi 6,2
	movem 6,0132(1)
	subi 2,2
	movem 2,0133(1)
%L105:
	move 2,1(3)
	pushj 17,dsh_execute_counted_file
	movem 011,0131(010)
	movem 012,0132(010)
	movem 013,0133(010)
	move 6,1
%L103:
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
%L116:
	move 2,(010)
	addi 010,1
	jumpe 2,%L109
	move 1,012
	pushj 17,dsh_s6_equal
	jumpn 1,%L108
%L109:
	addi 011,1
	cail 011,0
	cail 011,010
	trna
	jrst %L116
%L108:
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
	jrst %L119
	move 6,1(1)
	came 6,[-0122136232637]
	jrst %L133
	move 4,2(1)
	lsh 4,-036
	movei 1,020
	cain 4,063
	jrst %L118
	jrst %L133
%L119:
	cail 5,1
	cail 5,7
	jrst %L133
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
	jumpe 2,%L133
%L129:
	move 1,6
	camn 3,names%0(6)
	jrst %L118
	addi 6,1
	cail 6,0
	cail 6,020
	trna
	jrst %L129
%L133:
	seto 1,
%L118:
	popj 17,

dsh_builtin_counted:
	add 017,[054,,054]
	movei 0,0777725(017)
	hrli 0,010
	blt 0,0777731(017)
	setzb 010,011
	move 013,1
	move 014,3
	move 012,4
	move 4,2
	tlc 4,0400000
	movei 3,0
	camle 4,[-0377777777777]
	move 3,1(014)
	jumpl 012,%L377
	caile 012,020
	jrst %L377
	jrst @%L378(012)
%L378:
	.word	.140
	.word	.147
	.word	.150
	.word	.194
	.word	.203
	.word	.252
	.word	.261
	.word	.272
	.word	.377
	.word	.377
	.word	.140
	.word	.298
	.word	.301
	.word	.301
	.word	.301
	.word	.302
	.word	.363
%L140:
	camle 4,[-0377777777776]
	jrst %L365
	caie 012,012
	jrst %L141
	skipn 0144(013)
	jrst %L365
%L141:
	move 6,0134(013)
	movem 6,0777776(017)
	caie 2,2
	jrst %L143
	move 1,3
	movei 2,0
	movei 3,0777776(017)
	pushj 17,dsh_parse_uint
	movei 6,2
	jumpn 1,%L134
%L143:
	movei 4,0777776(017)
	move 1,(4)
	andi 1,0377
	movem 1,(4)
	caie 012,012
	jrst %L146
	movei 6,1
	movem 6,0142(013)
	movem 1,0143(013)
	jrst %L386
%L146:
	movei 6,1
	movem 6,0140(013)
	movem 1,0141(013)
	jrst %L374
%L147:
	caie 2,2
	jrst %L184
	move 1,1(014)
	pushj 17,dsys_chdir
	movei 6,0
	jumpe 1,%L134
	jrst %L184
%L150:
	cain 2,2
	jrst %L152
	caie 2,3
	jrst %L153
	movei 011,0777732(017)
	move 1,011
	move 2,3
	pushj 17,dsh_s6_from_counted
	jumpn 1,%L365
	movei 010,0777746(017)
	move 1,010
	move 2,2(014)
	pushj 17,dsh_s6_from_counted
	jumpn 1,%L365
	move 1,013
	move 2,011
	move 3,010
	jrst %L389
%L153:
	movei 6,2
	caie 2,1
	jrst %L134
	movei 011,0
%L193:
	movei 010,0777732(017)
	movei 012,0777746(017)
	move 1,013
	move 2,011
	move 3,010
	move 4,012
	pushj 17,dsh_var_at
	movei 6,1
	jumpl 1,%L134
	jumpe 1,%L173
	movei 1,1
	move 2,010
	pushj 17,dsh_s6_put
	jumpn 1,%L184
	movei 1,1
	movei 2,075
	pushj 17,u_putc
	jumpn 1,%L184
	movei 1,1
	move 2,012
	pushj 17,dsh_s6_put
	jumpn 1,%L184
	movei 1,1
	pushj 17,u_crlf
	jumpe 1,%L173
%L184:
	movei 6,1
	jrst %L134
%L173:
	addi 011,1
	movei 6,0
	cail 011,0
	cail 011,0100
	jrst %L134
	jrst %L193
%L194:
	caie 2,2
	jrst %L365
	movei 010,0777732(017)
	move 1,010
	move 2,3
	pushj 17,dsh_s6_from_counted
	jumpn 1,%L365
	move 1,013
	move 2,010
	pushj 17,dsh_var_unset
	jrst %L388
%L203:
	movei 6,2
	caie 2,2
	jrst %L134
%L152:
	movei 014,0777762(017)
	move 1,014
	move 2,3
	pushj 17,dsh_s6_from_counted
	movei 6,2
	jumpn 1,%L134
	move 1,014
	pushj 17,dsh_find_equal
	move 2,1
	jumpl 1,%L212
	cain 012,2
	jumpe 1,%L365
	movei 010,0777732(017)
	movei 011,0777746(017)
	move 1,014
	move 3,010
	move 4,011
	pushj 17,dsh_split_assignment
	jumpn 1,%L365
	movei 6,4
	came 012,6
	tdza 4,4
	movei 4,1
	move 1,013
	move 2,010
	move 3,011
	jrst %L387
%L212:
	movei 6,2
	cain 012,2
	jrst %L134
	move 1,013
	move 2,014
	pushj 17,dsh_var_get
	move 010,1
	movei 011,0777746(017)
	move 1,011
	pushj 17,dsh_s6_clear
	jumpe 010,%L241
	move 1,011
	move 2,010
	pushj 17,dsh_s6_copy
%L241:
	move 1,013
	move 2,014
	move 3,011
	movei 4,1
	jrst %L387
%L252:
	caie 2,1
	jrst %L253
	movei 1,031
	movei 2,0
	pushj 17,dsys_procctl
	move 010,1
	movei 6,1
	jumpl 1,%L134
	movei 1,031
	move 2,010
	pushj 17,dsys_procctl
	movei 011,0
	movei 1,1
	move 2,010
	movei 3,3
	pushj 17,u_put_octal
	jumpn 1,%L256
	movei 1,1
	pushj 17,u_crlf
	jumpe 1,%L255
%L256:
	movei 011,1
%L255:
	move 6,011
	jrst %L134
%L253:
	caie 2,2
	jrst %L365
	move 1,3
	movei 2,0777777(017)
	pushj 17,dsh_parse_octal
	jumpn 1,%L365
	movei 4,0777777(017)
	move 2,(4)
	andi 2,0777
	movei 1,031
	pushj 17,dsys_procctl
	move 6,1
	lsh 6,-043
	jrst %L134
%L261:
	movei 6,2
	camle 4,[-0377777777776]
	jrst %L134
	movei 6,1
	movem 6,(017)
	caie 2,2
	jrst %L263
	move 1,3
	movei 2,0
	movei 3,(017)
	pushj 17,dsh_parse_uint
	movei 6,2
	jumpn 1,%L134
%L263:
	movei 7,(017)
	move 2,(7)
	move 3,2
	tlc 3,0400000
	move 1,0133(013)
	move 4,1
	tlc 4,0400000
	movei 6,1
	camle 3,4
	jrst %L134
	jumpe 2,%L374
	skipn 0131(013)
	jrst %L268
	move 010,2
	muli 010,014
	trne 010,1
	tloa 011,0400000
	tlz 011,0400000
	addm 011,0131(013)
	jrst %L270
%L268:
	move 7,(7)
	addm 7,0132(013)
%L270:
	movei 4,(017)
	sub 1,(4)
	movem 1,0133(013)
	jrst %L374
%L272:
	caie 2,2
	jrst %L365
	movei 011,0777732(017)
	move 1,011
	move 2,3
	pushj 17,dsh_s6_from_counted
	jumpn 1,%L365
	movei 010,0777746(017)
	move 1,010
	pushj 17,dsh_s6_clear
%L279:
	movei 1,0
	pushj 17,dsys_readchar
	move 2,1
	camn 1,[-2]
	jrst %L279
	movei 6,1
	jumpl 1,%L134
	cain 1,015
	jrst %L280
	cain 1,012
	jrst %L280
	cail 1,0141
	cail 1,0173
	jrst %L286
	subi 2,040
%L286:
	cail 2,040
	cail 2,0140
	jrst %L279
	move 1,010
	pushj 17,dsh_s6_append
	movei 6,1
	jumpn 1,%L134
	jrst %L279
%L280:
	move 1,013
	move 2,011
	movei 3,0777746(017)
%L389:
	movei 4,0
%L387:
	pushj 17,dsh_var_set
%L388:
	skipe 6,1
	movei 6,1
	jrst %L134
%L298:
	move 1,013
	pushj 17,dsh_builtin_jobs
	jrst %L386
%L301:
	move 1,013
	move 4,012
	pushj 17,dsh_builtin_job_control
%L386:
	move 6,1
	jrst %L134
%L302:
	caie 2,1
	jrst %L303
	movei 011,0
	move 010,013
%L317:
	skipn 2,0100(010)
	jrst %L306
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
%L306:
	addi 010,1
	addi 011,1
	movei 6,0
	cail 011,0
	cail 011,010
	jrst %L134
	jrst %L317
%L303:
	caie 2,2
	jrst %L365
	movei 010,0777762(017)
	move 1,010
	move 2,3
	pushj 17,dsh_s6_from_counted
	jumpn 1,%L365
	move 1,010
	pushj 17,dsh_find_equal
	move 2,1
	jumple 1,%L365
	movei 012,0777732(017)
	movei 014,0777746(017)
	move 1,010
	move 3,012
	move 4,014
	pushj 17,dsh_split_assignment
	movei 6,2
	jumpn 1,%L134
	move 1,013
	move 2,012
	pushj 17,dsh_alias_find
	move 011,1
	caie 1,010
	jrst %L341
	movei 011,0
	move 3,013
	addi 3,0100
%L347:
	move 4,(3)
	addi 3,1
	jumpe 4,%L343
	addi 011,1
	cail 011,0
	cail 011,010
	trna
	jrst %L347
%L343:
	movei 6,1
	cain 011,010
	jrst %L134
	move 010,013
	add 010,011
	movei 1,030
	pushj 17,dsh_heap_alloc
	movem 1,0100(010)
	movei 6,1
	jumpe 1,%L134
%L341:
	move 010,013
	add 010,011
	move 1,0100(010)
	move 2,012
	pushj 17,dsh_s6_copy
	move 1,0100(010)
	addi 1,014
	move 2,014
	pushj 17,dsh_s6_copy
	jrst %L374
%L363:
	caie 2,2
	jrst %L365
	movei 010,0777732(017)
	move 1,010
	move 2,3
	pushj 17,dsh_s6_from_counted
	jumpe 1,%L364
%L365:
	movei 6,2
	jrst %L134
%L364:
	move 1,013
	move 2,010
	pushj 17,dsh_alias_find
	move 011,1
	cain 1,010
	jrst %L374
	move 010,013
	add 010,1
	move 1,0100(010)
	pushj 17,dsh_heap_free
	setzm 0100(010)
%L374:
	movei 6,0
	jrst %L134
%L377:
	seto 6,
%L134:
	move 1,6
	movei 0,010
	hrli 0,0777725(017)
	blt 0,014
	sub 017,[054,,054]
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
	jumpl 010,%L390
	movei 013,0777753(017)
	move 1,013
	move 2,010
	pushj 17,u_text_open_fd
	jumpe 1,%L392
	move 1,010
	pushj 17,dsys_close
	movei 1,1
	jrst %L390
%L416:
	movei 010,1
	jrst %L396
%L417:
	movei 010,2
	jrst %L396
%L392:
	move 1,012
	pushj 17,dsh_script_init
	setzb 010,0777777(017)
%L395:
	move 1,013
	pushj 17,dsh_read_line
	camn 1,[-1]
	jrst %L396
	jumpl 1,%L416
	setzm 0777776(017)
	movei 4,0777776(017)
	movem 4,(017)
	move 1,011
	move 2,012
	movei 3,dsh_transient_v43
	movei 4,0777777(017)
	pushj 17,dsh_script_feed
	move 010,1
	jumpn 1,%L417
	movei 4,0777777(017)
	move 4,(4)
	movem 4,0134(011)
	skipn 0140(011)
	jrst %L395
%L396:
	jumpn 010,%L409
	skipe 0140(011)
	jrst %L409
	move 1,011
	move 2,012
	movei 3,0777777(017)
	pushj 17,dsh_script_finish
	jumpn 1,%L412
	movei 4,0777777(017)
	move 010,(4)
	jrst %L409
%L412:
	movei 010,2
%L409:
	move 1,012
	pushj 17,dsh_script_init
	move 1,013
	pushj 17,u_text_close
	move 1,010
%L390:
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
	jumpn 1,%L437
	move 1,010
	movei 2,dsh_transient_v43
	pop 017,010
	jrst dsh_execute_counted_file
%L437:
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
	jrst %L439
	camle 4,014
	jrst %L441
	add 011,(010)
	move 1,012
	move 2,011
	pushj 17,dsh_record_copy
%L441:
	addm 013,(010)
	movei 1,0
%L439:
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
	jrst %L444
	camle 3,2
	jrst %L446
	add 5,(011)
	move 2,5
	move 3,010
	pushj 17,dsh_s6_pack
	seto 4,
	jumpn 1,%L444
%L446:
	addm 010,(011)
	movei 4,0
%L444:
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
	jrst %L453
	caile 3,0100
	jrst %L453
	caig 5,0146
	jumpn 2,%L452
%L453:
	seto 1,
	jrst %L449
%L452:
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
	jrst %L449
	camle 4,0777776(017)
	jrst %L455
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
%L455:
	move 4,015
	add 4,(013)
	addi 4,1
	movem 4,(013)
	movei 1,0
%L449:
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
	jumpn 1,%L460
	movei 012,0
	caml 012,016
	jrst %L491
	move 010,0777766(017)
%L471:
	move 1,011
	move 2,013
	movei 3,(017)
	move 4,(010)
	addi 010,1
	pushj 17,dsh_append_record
	seto 3,
	jumpn 1,%L460
	addi 012,1
	camge 012,016
	jrst %L471
%L491:
	setzb 014,012
	move 010,015
%L483:
	move 4,(010)
	and 4,[0200000000000]
	jumpe 4,%L474
	move 1,011
	move 2,013
	movei 3,(017)
	move 4,010
	pushj 17,dsh_append_env_record
	seto 3,
	jumpn 1,%L460
	addi 014,1
%L474:
	addi 010,1
	addi 012,1
	caig 012,077
	jrst %L483
	movei 2,(017)
	move 4,(017)
	addi 4,3
	seto 3,
	caile 4,0300
	jrst %L460
	move 3,4
	camle 4,013
	jrst %L460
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
%L460:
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
	jumpl 1,%L496
	cail 1,0
	cail 1,061
	trna
	jrst %L501
	pushj 17,dsh_heap_alloc
	move 011,1
	movei 4,2
	jumpe 1,%L496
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
	jrst %L501
	move 1,011
	pushj 17,dsh_heap_free
	movei 4,2
	jrst %L496
%L501:
	move 1,011
	pushj 17,dsys_run
	move 010,1
	camn 011,[dsh_transient_v43]
	jrst %L505
	move 1,011
	pushj 17,dsh_heap_free
%L505:
	jumpge 010,%L509
	move 1,012
	movei 2,dsh_transient_v43
	movei 3,022
	pushj 17,dsh_s6_pack
	jumpn 1,%L510
	movei 1,dsh_transient_v43
	movei 2,0777764(017)
	pushj 17,dsys_stat
	movei 4,0176
	jumpe 1,%L496
%L510:
	movei 4,0177
	jrst %L496
%L509:
	skipn 0777747(017)
	jrst %L518
	move 6,0777747(017)
	movem 010,(6)
%L518:
	movei 4,0
%L496:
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
	jumpn 1,%L519
	skipn (010)
	jrst %L521
	move 2,(010)
	subi 2,1
	move 1,010
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L521
	move 1,010
	movei 2,057
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L519
%L521:
	move 1,010
	move 2,0777776(017)
	pushj 17,dsh_s6_append_s6
	move 4,1
%L519:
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
	jumpn 1,%L523
	move 1,010
	move 2,011
	pushj 17,dsh_var_get
	move 4,1
%L523:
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
	setzb 012,010
	camle 010,(2)
	jrst %L550
%L548:
	camn 010,(011)
	jrst %L542
	move 1,011
	move 2,010
	pushj 17,dsh_s6_get
	caie 1,072
	jrst %L540
%L542:
	movei 013,0777760(017)
	move 6,0777747(017)
	movem 6,(017)
	move 1,013
	move 2,011
	move 3,012
	move 4,010
	pushj 17,dsh_make_path
	movei 4,2
	jumpn 1,%L537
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
	move 2,013
	move 3,015
	move 4,014
	pushj 17,dsh_launch_path
	move 4,1
	caie 1,0177
	jrst %L537
	move 012,010
	addi 012,1
%L540:
	addi 010,1
	camg 010,(011)
	jrst %L548
%L550:
	movei 4,0177
%L537:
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
	caml 010,(4)
	jrst %L561
%L557:
	move 1,011
	move 2,010
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L562
	addi 010,1
	camge 010,(011)
	jrst %L557
%L561:
	move 1,012
	pushj 17,dsh_path_value
	move 2,1
	movei 1,0177
	jumpe 2,%L551
	jrst %L559
%L562:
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
	jrst %L551
%L559:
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
%L551:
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
	jrst %L563
	movei 1,014
	move 2,011
	pop 017,011
	pop 017,010
	jrst dsys_procctl
%L563:
	pop 017,011
	pop 017,010
	popj 17,

dsh_tty_take:
	push 017,010
	move 010,1
	skipn 0136(1)
	jrst %L566
	movei 1,014
	move 2,0135(010)
	pushj 17,dsys_procctl
%L566:
	skipn 0137(010)
	jrst %L565
	movei 1,027
	movei 2,0
	pop 017,010
	jrst dsys_procctl
%L565:
	pop 017,010
	popj 17,

dsh_tty_mode:
	movei 1,026
	movei 2,0
	pushj 17,dsys_procctl
	move 4,1
	andi 4,7
	jumpge 1,%L570
	movei 4,017
%L570:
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
	jumpn 1,%L571
	skipn 0137(012)
	jrst %L574
	move 1,012
	move 2,(011)
	movei 3,7
	pushj 17,dsh_tty_give
%L574:
	move 1,(011)
	movei 2,0777773(017)
	movei 3,0
	pushj 17,dsys_wait
	move 010,1
	movei 013,017
	came 1,(011)
	jrst %L576
	skipn 0136(012)
	jrst %L576
	pushj 17,dsh_tty_mode
	move 013,1
%L576:
	skipn 0137(012)
	jrst %L577
	move 1,012
	pushj 17,dsh_tty_take
%L577:
	movei 1,2
	came 010,(011)
	jrst %L571
	movei 1,0777773(017)
	ldb 011,[POINT 2,(1),17]
	caie 011,1
	jrst %L579
	hrrz 1,(1)
	jrst %L571
%L579:
	caie 011,2
	jrst %L580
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
	jrst %L571
%L580:
	movei 1,2
%L571:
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
	jrst %L593
%L592:
	caml 010,0777767(017)
	jrst %L586
	move 1,(017)
	move 2,010
	pushj 17,dsh_s6_get
	move 011,1
	caie 1,052
	jrst %L587
	move 1,014
	move 2,010
	pushj 17,dsh_mask_test
	jumpn 1,%L587
	move 016,010
	addi 010,1
	move 015,012
	jrst %L583
%L587:
	caie 011,077
	jrst %L590
	move 1,014
	move 2,010
	pushj 17,dsh_mask_test
	jumpe 1,%L589
%L590:
	move 1,013
	move 2,012
	pushj 17,dsh_s6_get
	came 011,1
	jrst %L586
%L589:
	addi 010,1
	aoja 012,%L583
%L586:
	movei 1,0
	jumpl 016,%L582
	move 010,016
	addi 010,1
	aos 012,015
%L583:
	camge 012,(013)
	jrst %L592
	jrst %L593
%L597:
	addi 010,1
%L593:
	caml 010,0777767(017)
	jrst %L594
	move 1,(017)
	move 2,010
	pushj 17,dsh_s6_get
	caie 1,052
	jrst %L594
	move 1,014
	move 2,010
	pushj 17,dsh_mask_test
	jumpe 1,%L597
%L594:
	came 010,0777767(017)
	tdza 1,1
	movei 1,1
%L582:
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
	jrst %L604
	addi 011,017
	andcmi 011,017
	move 015,1
	addi 015,034
	move 1,(1)
	camn 1,015
	jrst %L605
	move 2,011
	pushj 17,dsh_heap_grow
	jumpn 1,%L633
%L605:
	move 1,011
	pushj 17,dsh_heap_alloc
	move 012,1
	seto 4,
	jumpe 1,%L603
	movei 2,0
	caml 2,1(010)
	jrst %L630
	move 3,1
	move 1,1(010)
	move 4,(010)
%L616:
	move 7,(4)
	movem 7,(3)
	addi 4,1
	addi 3,1
	addi 2,1
	camge 2,1
	jrst %L616
%L630:
	skipg 3(010)
	jrst %L632
	move 3,010
	move 2,3(010)
	addi 2,0
%L623:
	skipn 4,4(3)
	jrst %L619
	sub 4,(010)
	add 4,012
	movem 4,4(3)
%L619:
	addi 3,1
	sojn 2,%L623	; decrement_and_branch_until_zero
%L632:
	move 1,(010)
	came 1,015
	pushj 17,dsh_heap_free
	movem 012,(010)
%L633:
	movem 011,2(010)
%L604:
	move 012,(010)
	add 012,1(010)
	move 1,016
	move 2,012
	move 3,013
	pushj 17,dsh_s6_pack
	seto 4,
	jumpn 1,%L603
	add 014,010
	movem 012,4(014)
	addm 013,1(010)
	movei 4,0
%L603:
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
	jrst %L641
	move 6,4
	camg 4,2
	jrst %L643
	add 4,1
	addi 4,4
%L640:
	move 7,0777777(4)
	movem 7,(4)
	subi 4,1
	subi 6,1
	camle 6,2
	jrst %L640
%L643:
	move 4,1
	add 4,2
	setzm 4(4)
	aos 3(1)
	jrst dsh_argv_store
%L641:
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
	jrst %L666
	move 4,010
	add 4,7
%L652:
	move 5,(4)
	movem 5,(3)
	addi 4,1
	addi 3,1
	camge 3,6
	jrst %L652
%L666:
	move 4,1(1)
	sub 4,7
	movem 4,1(1)
	addi 2,1
	caml 2,3(1)
	jrst %L668
	move 4,3(1)
	move 3,2
	add 3,1
	addi 3,3
	sub 4,2
	move 2,4
%L657:
	move 6,1(3)
	movem 6,(3)
	addi 3,1
	sojn 2,%L657	; decrement_and_branch_until_zero
%L668:
	sosg 3(1)	; decrement_and_branch_until_zero
	jrst %L670
	move 4,1
	move 2,3(1)
	addi 2,0
%L664:
	move 3,4(4)
	camg 3,010
	jrst %L660
	sub 3,7
	movem 3,4(4)
%L660:
	addi 4,1
	sojn 2,%L664	; decrement_and_branch_until_zero
%L670:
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
	jrst %L671
	movei 010,0777765(017)
	move 1,010
	move 2,4(2)
	pushj 17,dsh_s6_from_counted
	move 1,010
	move 2,[POINT 9,%LLC1,8]
	pushj 17,dsh_s6_eq_text
	movei 4,0
	jumpn 1,%L671
	move 1,011
	move 2,010
	pushj 17,dsh_alias_find
	move 010,1
	movei 4,0
	cain 1,010
	jrst %L671
	add 011,1
	move 011,0100(011)
	addi 011,014
	move 1,012
	movei 2,0
	pushj 17,dsh_argv_erase
	skipg 3(012)
	jrst %L735
	move 3,013
	move 010,3(012)
%L703:
	move 4,3(3)
	move 6,2(3)
	movem 6,(3)
	movem 4,1(3)
	addi 3,2
	sojn 010,%L703	; decrement_and_branch_until_zero
%L735:
	setzb 015,010
	caml 010,(011)
	jrst %L737
	move 014,013
%L731:
	movei 016,0777765(017)
	move 1,016
	pushj 17,dsh_s6_clear
	caml 015,(011)
	jrst %L710
%L716:
	move 2,015
	addi 015,1
	move 1,011
	pushj 17,dsh_s6_get
	move 2,1
	cain 1,040
	jrst %L710
	move 1,016
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L671
	camge 015,(011)
	jrst %L716
%L710:
	skipn 0777765(017)
	jrst %L704
	move 1,012
	move 2,010
	movei 3,0777765(017)
	pushj 17,dsh_argv_insert
	seto 4,
	jumpn 1,%L671
	move 2,3(012)
	subi 2,1
	camg 2,010
	jrst %L740
	move 1,2
	lsh 1,1
	add 1,013
%L728:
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
	jrst %L728
%L740:
	move 1,014
	addi 014,2
	addi 010,1
	pushj 17,dsh_mask_clear
%L704:
	camge 015,(011)
	jrst %L731
%L737:
	skipe 4,010
	movei 4,1
	subi 4,1
%L671:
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
	jrst %L752
%L750:
	move 1,010
	move 2,011
	pushj 17,dsh_record_get
	cain 1,052
	jrst %L749
	caie 1,077
	jrst %L746
%L749:
	move 1,012
	move 2,011
	pushj 17,dsh_mask_test
	movei 4,1
	jumpe 1,%L743
%L746:
	addi 011,1
	hrrz 4,(010)
	move 3,011
	tlc 3,0400000
	tlc 4,0400000
	camge 3,4
	jrst %L750
%L752:
	movei 4,0
%L743:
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
	jrst %L754
	movei 4,(010)
	hrl 4,2
	blt 4,013(010)
%L754:
	skipn 4,(1)
	jrst %L756
	caie 4,1
	jrst %L757
	movei 2,0
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L756
%L757:
	move 1,010
	movei 2,057
	pushj 17,dsh_s6_append
	jumpn 1,%L758
%L756:
	move 1,010
	move 2,011
	pop 017,011
	pop 017,010
	jrst dsh_s6_append_s6
%L758:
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
%L762:
	jrst %L763
%L767:
	addi 011,1
%L763:
	caml 011,(012)
	jrst %L830
	move 1,012
	move 2,011
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L767
	camge 011,(012)
	jrst %L768
%L830:
	skipn 0777660(017)
	jrst %L769
	movei 010,0777752(017)
	move 1,014
	move 2,010
	movei 3,022
	pushj 17,dsh_s6_pack
	jumpn 1,%L836
	move 1,010
	movei 2,0777743(017)
	pushj 17,dsys_stat
	jumpn 1,%L836
%L769:
	move 1,0777657(017)
	move 6,0777656(017)
	move 2,(6)
	move 3,014
	pushj 17,dsh_argv_insert
	seto 4,
	jumpn 1,%L759
	move 6,0777656(017)
	aos (6)
	jrst %L836
%L768:
	move 016,011
	movei 010,0
	caml 011,(012)
	jrst %L777
%L782:
	move 1,012
	move 2,011
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L777
	cain 1,052
	jrst %L781
	caie 1,077
	jrst %L780
%L781:
	move 1,0777774(017)
	move 2,011
	pushj 17,dsh_mask_test
	jumpn 1,%L780
	movei 010,1
%L780:
	addi 011,1
	camge 011,(012)
	jrst %L782
%L777:
	jumpn 010,%L783
	skipn 4,0777721(017)
	jrst %L784
	caie 4,1
	jrst %L785
	movei 1,0777721(017)
	movei 2,0
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L784
%L785:
	movei 1,0777721(017)
	movei 2,057
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L759
%L784:
	move 010,016
	caml 016,011
	jrst %L763
%L795:
	move 1,012
	move 2,010
	pushj 17,dsh_s6_get
	move 2,1
	movei 1,0777721(017)
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L759
	addi 010,1
	camge 010,011
	jrst %L795
	jrst %L763
%L783:
	skipe (014)
	jrst %L796
	movei 6,1
	movem 6,0777752(017)
	movsi 6,0160000
	movem 6,0777753(017)
	jrst %L797
%L796:
	move 1,014
	movei 2,0777752(017)
	movei 3,022
	pushj 17,dsh_s6_pack
	movei 4,0
	jumpn 1,%L759
%L797:
	movei 6,0777752(017)
	movem 6,0777775(017)
	move 1,6
	movei 2,0
	pushj 17,dsys_open
	move 013,1
	movei 4,0
	jumpl 1,%L759
%L802:
	move 1,013
	movei 2,0777735(017)
	pushj 17,dsys_dirread
	jumple 1,%L803
	move 4,0777735(017)
	cail 4,0
	cail 4,031
	jrst %L802
	movem 4,0777752(017)
	movei 010,0
%L812:
	movei 3,0777671(017)
	add 3,010
	move 4,045(3)
	movem 4,062(3)
	addi 010,1
	caig 010,3
	jrst %L812
	movei 010,0777705(017)
	move 1,010
	move 2,0777775(017)
	pushj 17,dsh_s6_from_counted
	jumpn 1,%L802
	movem 011,(017)
	move 1,010
	move 2,012
	move 3,0777774(017)
	move 4,016
	pushj 17,dsh_wild_match
	jumpe 1,%L802
	movei 015,0777671(017)
	move 1,015
	move 2,014
	move 3,010
	pushj 17,dsh_path_join
	jumpn 1,%L821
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
	jumpe 1,%L802
%L821:
	move 1,013
	pushj 17,dsys_close
	seto 4,
	jrst %L759
%L803:
	move 1,013
	pushj 17,dsys_close
%L836:
	movei 4,0
%L759:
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
	jrst %L876
	move 012,2
	move 015,2
%L874:
	move 4,011
	add 4,0777772(017)
	move 1,4(4)
	move 2,012
	pushj 17,dsh_has_wild
	jumpn 1,%L842
	aos 0777772(017)
	jrst %L840
%L842:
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
	jrst %L853
	move 1,016
	movei 2,0
	pushj 17,dsh_s6_get
	caie 1,057
	jrst %L853
	move 1,013
	movei 2,057
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L837
	movei 6,1
	movem 6,0777775(017)
%L853:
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
	jumpn 1,%L837
	move 2,(010)
	came 2,014
	jrst %L840
	move 1,011
	move 3,016
	pushj 17,dsh_argv_insert
	seto 4,
	jumpn 1,%L837
	aos (010)
%L840:
	addi 015,2
	addi 012,2
	aos 6,0777773(017)
	camge 6,0777774(017)
	jrst %L874
%L876:
	movei 4,0
%L837:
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
	jumpl 1,%L878
	movei 2,0
	pushj 17,dsys_dup2
	move 1,011
	pushj 17,dsys_close
%L878:
	jumpl 010,%L877
	move 1,010
	movei 2,1
	pushj 17,dsys_dup2
	move 1,010
	pop 017,011
	pop 017,010
	jrst dsys_close
%L877:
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
	jumpe 1,%L881
	movei 1,0
	pushj 17,dsys_dup
	movem 1,(011)
	jumpl 1,%L884
	move 1,012
	movei 2,0
	pushj 17,dsys_dup2
	jumpl 1,%L884
%L881:
	cain 013,1
	jrst %L885
	movei 1,1
	pushj 17,dsys_dup
	movem 1,(010)
	jumpl 1,%L884
	move 1,013
	movei 2,1
	pushj 17,dsys_dup2
	jumpl 1,%L884
%L885:
	movei 1,0
	jrst %L880
%L884:
	move 1,(011)
	move 2,(010)
	pushj 17,dsh_builtin_fds_restore
	setom (010)
	setom (011)
	seto 1,
%L880:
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
	jrst %L896
	addi 1,1
%L894:
	move 7,(1)
	movem 7,dsh_transient_v43(6)
	addi 1,1
	aos 4,6
	tlc 4,0400000
	camg 4,2
	jrst %L894
%L896:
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
	jrst %L898
	move 1,2
	pushj 17,dsh_record_path
	movei 1,dsh_transient_v43
	movei 2,0
	pushj 17,dsys_open
	move 011,1
	seto 1,
	jumpl 011,%L897
	move 1,010
	pushj 17,dsh_record_words
	add 010,1
%L898:
	trnn 013,2
	jrst %L904
	move 1,010
	pushj 17,dsh_record_path
	movei 2,015
	trnn 013,4
	movei 2,031
	movei 1,dsh_transient_v43
	pushj 17,dsys_open
	move 012,1
	jumpge 1,%L904
	camn 011,014
	jrst %L911
	move 1,011
	pushj 17,dsys_close
%L911:
	seto 1,
	jrst %L897
%L904:
	movem 011,@0777772(017)
	movem 012,@0777771(017)
	movei 1,0
%L897:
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
	jrst %L913
	came 4,2
	pushj 17,dsys_close
%L913:
	trnn 010,2
	jrst %L912
	camn 012,011
	jrst %L912
	move 1,012
	pushj 17,dsys_close
%L912:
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
	jumpe 2,%L921
	movei 6,capture%3
	movem 6,0777772(017)
	movem 2,0777773(017)
	movei 6,3
	jrst %L922
%L921:
	movei 6,2
%L922:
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
	jrst %L961
	move 4,(2)
	lsh 4,-027
	jumpn 4,%L961
	movei 011,0777762(017)
	move 1,2
	move 2,011
	pushj 17,dsh_record_copy
	move 010,(010)
	hrrzm 010,0777762(017)
	pushj 17,dsys_pipe
	movei 3,2
	camn 1,[-1]
	jrst %L924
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
	jumpe 011,%L932
	move 1,012
	pushj 17,dsys_close
	move 3,011
	jrst %L924
%L932:
	move 1,013
	pushj 17,dsh_s6_clear
	setzb 010,011
	movei 014,0777737(017)
	move 1,014
	move 2,012
	pushj 17,u_text_open_fd
	jrst %L935
%L954:
	jumpn 010,%L935
	jumpe 011,%L944
%L948:
	move 1,013
	movei 2,040
	pushj 17,dsh_s6_append
	jumpe 1,%L947
	movei 010,1
%L947:
	soje 011,%L944	; decrement_and_branch_until_zero
	jumpe 010,%L948
	jrst %L949
%L944:
	jumpn 010,%L949
	move 1,013
	move 2,012
	pushj 17,dsh_s6_append_record
	jumpe 1,%L949
	movei 010,1
%L949:
	addi 011,1
%L935:
	movei 012,0777762(017)
	move 1,014
	move 2,012
	movei 3,014
	pushj 17,u_text_gets6
	jumpge 1,%L954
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
	jrst %L961
	jumpn 010,%L961
	movei 3,0777777(017)
	ldb 4,[POINT 2,(3),17]
	caie 4,1
	jrst %L961
	hrrz 4,(3)
	movei 3,0
	jumpe 4,%L924
%L961:
	movei 3,2
%L924:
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
	jrst %L963
	movei 011,0
	caml 011,013
	jrst %L1003
%L994:
	trnn 012,010
	jrst %L970
	move 4,012
	lsh 4,-010
	andi 4,037
	came 011,4
	jrst %L970
	move 1,015
	move 2,010
	movei 3,0777765(017)
	pushj 17,dsh_capture_subst
	jumpn 1,%L1005
	movei 1,0777705(017)
	move 4,011
	lsh 4,1
	add 1,4
	pushj 17,dsh_mask_clear
	jrst %L978
%L970:
	movei 4,0777705(017)
	move 3,011
	lsh 3,1
	add 4,3
	move 1,015
	move 2,010
	movei 3,0777765(017)
	pushj 17,dsh_expand_record
	jumpn 1,%L1005
%L978:
	move 1,010
	pushj 17,dsh_record_words
	add 010,1
	move 1,014
	move 2,3(014)
	movei 3,0777765(017)
	pushj 17,dsh_argv_insert
	seto 4,
	jumpn 1,%L963
	addi 011,1
	camge 011,013
	jrst %L994
%L1003:
	movem 010,(016)
	movei 010,0777705(017)
	move 1,015
	move 2,014
	move 3,010
	pushj 17,dsh_alias_expand
	seto 4,
	jumpn 1,%L963
	jrst %L995
%L1005:
	seto 4,
	jrst %L963
%L995:
	move 1,014
	move 2,010
	pushj 17,dsh_glob_argv
	move 4,1
%L963:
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
	jumpn 4,%L1007
	movei 010,0777751(017)
	movei 011,0777765(017)
	move 3,010
	move 4,011
	pushj 17,dsh_split_assignment
	movei 6,2
	jumpn 1,%L1007
	move 1,012
	move 2,010
	move 3,011
	movei 4,0
	pushj 17,dsh_var_set
	skipe 6,1
	movei 6,1
%L1007:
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
	jumpn 4,%L1023
	movei 1,0176
	jumpn 011,%L1070
	movei 1,0
	jrst %L1070
%L1023:
	movei 013,0777753(017)
	move 1,013
	move 6,0777742(017)
	move 2,(6)
	pushj 17,dsh_s6_from_counted
	movei 4,2
	jumpn 1,%L1022
	move 1,013
	pushj 17,dsh_find_function
	move 2,1
	jumpe 1,%L1031
	movei 4,0176
	jumpn 011,%L1022
	movem 013,(017)
	move 1,014
	move 3,012
	move 4,0777742(017)
	pushj 17,dsh_exec_function
	jrst %L1070
%L1031:
	caie 012,1
	jrst %L1035
	move 1,013
	pushj 17,dsh_find_equal
	move 3,1
	jumple 1,%L1035
	move 1,014
	move 2,013
	move 4,011
	pushj 17,dsh_exec_assignment
%L1070:
	move 4,1
	jrst %L1022
%L1035:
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
	jumpn 1,%L1022
	move 1,013
	pushj 17,dsh_builtin_id
	move 010,1
	jumpe 011,%L1045
	movei 011,0176
	came 1,[-1]
	jrst %L1050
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
	jrst %L1069
%L1045:
	move 1,(015)
	move 2,(016)
	movei 3,0777771(017)
	movei 4,0777772(017)
	pushj 17,dsh_builtin_fds
	movei 011,2
	jumpn 1,%L1054
	seto 011,
	camn 010,[-1]
	jrst %L1056
	cail 010,010
	cail 010,012
	jrst %L1057
	move 1,014
	move 2,012
	move 3,0777742(017)
	pushj 17,dsh_builtin_source
	jrst %L1068
%L1057:
	move 1,014
	move 2,012
	move 3,0777742(017)
	move 4,010
	pushj 17,dsh_builtin_counted
%L1068:
	move 011,1
%L1056:
	movei 4,0777771(017)
	move 1,(4)
	movei 4,0777772(017)
	move 2,(4)
	pushj 17,dsh_builtin_fds_restore
%L1054:
	jumpge 011,%L1050
	move 015,(015)
	movem 015,(017)
	move 016,(016)
	movem 016,0777777(017)
	move 1,014
	move 2,012
	move 3,0777742(017)
	move 4,013
	pushj 17,dsh_run_external
%L1069:
	move 011,1
%L1050:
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
	jrst %L1062
	movei 1,2
	move 2,[POINT 9,%LLC2,8]
	pushj 17,u_puts
	movei 1,2
	movei 2,0777753(017)
	pushj 17,dsh_s6_put
	movei 1,2
	pushj 17,u_crlf
%L1062:
	move 4,011
%L1022:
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
	jumpn 1,%L1076
	move 4,011
	addi 4,034
	move 1,0777705(017)
	camn 1,4
	jrst %L1077
	move 2,0777706(017)
	pushj 17,dsh_heap_trim
%L1077:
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
%L1076:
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
%L1105:
	move 3,(4)
	addi 4,1
	jumpe 3,%L1102
	move 3,(3)
	camn 3,014
	jrst %L1101
%L1102:
	addi 012,1
	cail 012,0
	cail 012,4
	trna
	jrst %L1105
%L1101:
	caie 012,4
	jrst %L1113
	movei 012,0
	move 3,010
	addi 3,0110
%L1112:
	move 4,(3)
	addi 3,1
	jumpe 4,%L1106
	addi 012,1
	cail 012,0
	cail 012,4
	trna
	jrst %L1112
%L1106:
	seto 4,
	cain 012,4
	jrst %L1099
%L1113:
	move 011,010
	add 011,012
	move 1,0110(011)
	skipe 013,1
	movei 013,1
	jumpn 013,%L1126
	movei 1,020
	pushj 17,dsh_heap_alloc
	movem 1,0110(011)
	seto 4,
	jumpe 1,%L1099
	jrst %L1117
%L1126:
	pushj 17,dsh_job_serial
	jrst %L1118
%L1117:
	aos 0145(010)
	hrrz 1,0145(010)
%L1118:
	jumpn 1,%L1120
	aos 0145(010)
	hrrz 1,0145(010)
%L1120:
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
	jrst %L1121
	move 1,0110(011)
	addi 1,4
	move 2,0777764(017)
	pushj 17,dsh_s6_copy
	jrst %L1123
%L1121:
	jumpn 013,%L1123
	move 1,0110(011)
	addi 1,4
	pushj 17,dsh_s6_clear
%L1123:
	move 4,012
%L1099:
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
	jumpe 4,%L1141
%L1139:
	move 1,012
	iori 1,0400
	movei 2,0777774(017)
	movei 3,0
	pushj 17,dsys_wait
	movei 4,2
	jumpl 1,%L1129
	movei 3,0777774(017)
	ldb 4,[POINT 2,(3),17]
	caie 4,1
	jrst %L1135
	subi 010,1
	came 1,013
	jrst %L1130
	hrrz 011,(3)
	jrst %L1130
%L1135:
	caie 4,2
	jrst %L1130
	skipn 0777764(017)
	jrst %L1138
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
	jumpl 1,%L1129
%L1138:
	movei 4,1
	jrst %L1129
%L1130:
	jumpn 010,%L1139
%L1141:
	move 4,011
%L1129:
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
	jrst %L1142
	seto 015,
	setzm (017)
	setzm 0777776(017)
	caie 2,2
	jrst %L1144
	move 1,3
	movei 2,0
	pushj 17,dsh_record_get
	caie 1,045
	jrst %L1145
	move 1,010
	movei 2,1
	movei 3,0777776(017)
	pushj 17,dsh_parse_uint
	jumpn 1,%L1147
	movei 3,0777776(017)
	skipn 4,(3)
	jrst %L1147
	cail 4,0
	cail 4,5
	trna
	jrst %L1146
%L1147:
	hrroi 4,0777776
	jrst %L1142
%L1146:
	move 015,(3)
	soja 015,%L1144
%L1145:
	move 1,010
	movei 2,0
	movei 3,0777776(017)
	pushj 17,dsh_parse_uint
	hrroi 4,0777776
	jumpn 1,%L1142
	jrst %L1150
%L1170:
	move 4,012
	jrst %L1142
%L1150:
	movei 6,1
	movem 6,(017)
%L1144:
	seto 013,
	setzb 016,012
	addi 011,0110
%L1167:
	move 010,(011)
	addi 011,1
	jumpe 010,%L1154
	jumpl 015,%L1158
	came 012,015
	jrst %L1154
%L1158:
	skipn (017)
	jrst %L1156
	movei 4,0777776(017)
	move 6,(010)
	came 6,(4)
	jrst %L1154
%L1156:
	move 1,010
	pushj 17,dsh_job_state
	skipe 0777765(017)
	jrst %L1162
	cain 1,2
	jrst %L1154
%L1162:
	skipn 0777777(017)
	jrst %L1160
	caie 1,1
	jrst %L1154
%L1160:
	cain 014,2
	jrst %L1170
	move 1,010
	pushj 17,dsh_job_serial
	jumpl 013,%L1166
	move 3,1
	tlc 3,0400000
	move 4,016
	tlc 4,0400000
	camg 3,4
	jrst %L1154
%L1166:
	move 013,012
	move 016,1
%L1154:
	addi 012,1
	caig 012,3
	jrst %L1167
	move 4,013
%L1142:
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
	jrst %L1171
%L1173:
	move 1,(010)
	iori 1,0400
	movei 2,(017)
	movei 3,1
	pushj 17,dsys_wait
	jumple 1,%L1171
	movei 3,(017)
	ldb 4,[POINT 2,(3),17]
	caie 4,1
	jrst %L1179
	skipe 2(010)
	sos 2(010)
	came 1,1(010)
	jrst %L1181
	hrrz 2,(3)
	move 1,010
	pushj 17,dsh_job_set_status
%L1181:
	skipe 2(010)
	jrst %L1173
	move 1,010
	movei 2,2
	pushj 17,dsh_job_set_state
	jrst %L1171
%L1179:
	caie 4,2
	jrst %L1184
	move 1,010
	movei 2,1
	jrst %L1187
%L1184:
	caie 4,3
	jrst %L1173
	move 1,010
	movei 2,0
%L1187:
	pushj 17,dsh_job_set_state
	jrst %L1173
%L1171:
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
	jrst %L1188
	movei 011,0
%L1194:
	move 1,013
	move 2,011
	pushj 17,dsh_job_poll_one
	addi 011,1
	cail 011,0
	cail 011,4
	trna
	jrst %L1194
	movei 011,0
	move 010,013
%L1239:
	skipn 1,0110(010)
	jrst %L1197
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
	jrst %L1218
	move 2,[POINT 9,%LLC3,8]
	caie 012,2
	move 2,[POINT 9,%LLC4,8]
%L1218:
	movei 1,1
	pushj 17,u_puts
	caie 012,2
	jrst %L1230
	movei 1,1
	movei 2,040
	pushj 17,u_putc
	move 1,0110(010)
	pushj 17,dsh_job_status
	move 2,1
	movei 1,1
	pushj 17,u_put_uint
%L1230:
	move 4,0110(010)
	skipn 4(4)
	jrst %L1233
	movei 1,1
	movei 2,040
	pushj 17,u_putc
	move 2,0110(010)
	addi 2,4
	movei 1,1
	pushj 17,dsh_s6_put
%L1233:
	movei 1,1
	pushj 17,u_crlf
	caie 012,2
	jrst %L1197
	move 1,013
	move 2,011
	pushj 17,dsh_job_release
%L1197:
	addi 010,1
	addi 011,1
	cail 011,0
	cail 011,4
	trna
	jrst %L1239
	movei 1,0
%L1188:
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
	jrst %L1244
	pushj 17,dsh_job_poll_one
	move 1,010
	pushj 17,dsh_job_state
	caie 1,2
	jrst %L1246
	move 1,010
	pushj 17,dsh_job_status
	move 013,1
	jrst %L1269
%L1246:
	jumpe 012,%L1251
	skipn 0136(011)
	jrst %L1251
	move 1,010
	pushj 17,dsh_job_tty_mode
	move 3,1
	cain 1,017
	movei 3,7
	move 1,011
	move 2,(010)
	pushj 17,dsh_tty_give
%L1251:
	move 1,010
	pushj 17,dsh_job_state
	caie 1,1
	jrst %L1255
	movei 3,1
	jumpe 012,%L1244
%L1255:
	move 1,010
	pushj 17,dsh_job_state
	caie 1,1
	jrst %L1258
	move 2,(010)
	andi 2,0377
	iori 2,02000
	movei 1,7
	pushj 17,dsys_procctl
	jumpge 1,%L1261
	jumpe 012,%L1262
	skipn 0136(011)
	jrst %L1262
	move 1,011
	pushj 17,dsh_tty_take
%L1262:
	movei 3,1
	jrst %L1244
%L1261:
	move 1,010
	movei 2,0
	pushj 17,dsh_job_set_state
%L1258:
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
	jumpe 012,%L1264
	skipn 0136(011)
	jrst %L1264
	pushj 17,dsh_tty_mode
	move 012,1
	cain 1,017
	jrst %L1265
	move 1,010
	pushj 17,dsh_job_state
	caie 1,1
	jrst %L1265
	move 1,010
	move 2,012
	pushj 17,dsh_job_set_tty
%L1265:
	move 1,011
	pushj 17,dsh_tty_take
%L1264:
	caie 013,1
	jrst %L1269
	move 1,010
	pushj 17,dsh_job_state
	cain 1,1
	jrst %L1268
%L1269:
	move 1,011
	move 2,014
	pushj 17,dsh_job_release
%L1268:
	move 3,013
%L1244:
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
	jrst %L1272
	caie 010,014
	jrst %L1274
	caie 2,1
	jrst %L1274
	setzb 1,012
	move 010,011
	addi 010,0110
%L1280:
	move 4,(010)
	addi 010,1
	jumpe 4,%L1277
	move 1,011
	move 2,012
	movei 3,0
	pushj 17,dsh_wait_job_slot
%L1277:
	addi 012,1
	move 4,1
	cail 012,0
	cail 012,4
	jrst %L1272
	jrst %L1280
%L1274:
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
	jrst %L1272
	movei 4,1
	jumpl 1,%L1272
	cain 010,016
	jrst %L1283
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
%L1283:
	add 011,1
	move 010,0110(011)
	move 2,(010)
	andi 2,0377
	iori 2,02000
	movei 1,7
	pushj 17,dsys_procctl
	movei 4,1
	jumpl 1,%L1272
	move 1,010
	movei 2,0
	pushj 17,dsh_job_set_state
	movei 4,0
%L1272:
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
	jrst %L1288
	movei 2,0
	pushj 17,pf62_child
	move 2,011
	move 3,010
	pushj 17,dsh_pipeline_collect
	jumpn 1,%L1293
	move 1,012
	movei 2,1
	pushj 17,pf62_child
	move 2,011
	move 3,010
	pushj 17,dsh_pipeline_collect
	movei 4,0
	jumpe 1,%L1287
	jrst %L1293
%L1288:
	caie 4,1
	jrst %L1293
	move 4,(3)
	cail 4,0
	cail 4,010
	trna
	jrst %L1292
%L1293:
	seto 4,
	jrst %L1287
%L1292:
	add 011,4
	movem 1,(011)
	aos (3)
	movei 4,0
%L1287:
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
	jrst %L1295
	skipl 6,(010)
	cail 6,0100
	jrst %L1295
%L1311:
	jumpe 013,%L1301
	move 1,010
	movei 2,040
	pushj 17,dsh_s6_append
	jumpn 1,%L1295
	move 1,010
	movei 2,041
	pushj 17,dsh_s6_append
	jumpn 1,%L1295
	move 1,010
	movei 2,040
	pushj 17,dsh_s6_append
	jumpn 1,%L1295
%L1301:
	move 2,(011)
	addi 011,1
	ldb 4,[POINT 10,(2),30]
	addi 2,1
	sub 2,4
	move 1,010
	pushj 17,dsh_s6_append_record
	jumpn 1,%L1295
	aos 4,013
	tlc 4,0400000
	caml 4,012
	jrst %L1295
	skipl 6,(010)
	cail 6,0100
	trna
	jrst %L1311
%L1295:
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
	jrst %L1314
%L1328:
	move 2,7
	add 6,010
	move 4,010
	hrr 4,6
	jumpe 7,%L1327
	hllz 3,4
%L1326:
	ibp 3
	sojn 2,%L1326	; decrement_and_branch_until_zero
	add 4,3
	hll 4,3
%L1327:
	ldb 2,4
	move 1,012
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L1313
	addi 011,1
%L1314:
	move 1,011
	andi 1,3
	move 7,1
	move 6,011
	ash 6,-2	; ashrsi3_pointer
	move 4,010
	add 4,6
	move 2,010
	hrr 2,4
	jumpe 1,%L1320
	hllz 3,2
%L1319:
	ibp 3
	sojn 1,%L1319	; decrement_and_branch_until_zero
	move 4,2
	add 4,3
	hll 4,3
	move 2,4
%L1320:
	ldb 2,2
	jumpn 2,%L1328
	movei 4,0
%L1313:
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
	jumpge 1,%L1331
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
	jrst %L1330
%L1331:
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
%L1330:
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
	jrst %L1337
	caie 3,017
	jrst %L1336
%L1337:
	lsh 4,-031
	trnn 4,1
	subi 1,1
%L1336:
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
	jrst %L1338
	subi 011,1
	sos 4,1
	tlc 4,0400000
	camg 4,010
	jrst %L1346
%L1344:
	ldb 4,[POINT 10,(011),30]
	sub 011,4
	sos 4,1
	tlc 4,0400000
	camle 4,010
	jrst %L1344
%L1346:
	move 3,011
%L1338:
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
	move 6,3
	move 016,4
	jumpe 2,%L1391
	skipn (4)
	jrst %L1391
	sos 7,(4)
	movem 7,0777776(017)
	move 7,0777775(017)
	subi 7,1
	movem 7,0777777(017)
	move 4,7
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
	caile 015,020
	jrst %L1391
	skipn 1,shape(015)
	jrst %L1391
	move 4,014
	lsh 4,-042
	jumpn 4,%L1391
	move 4,014
	lsh 4,-5
	andi 4,01777
	came 4,2
	jrst %L1391
	caile 012,030
	jrst %L1391
	movei 7,017
	came 015,7
	tdza 3,3
	movei 3,1
	skipe 4,6
	movei 4,1
	came 3,4
	jrst %L1391
	trnn 1,4
	jrst %L1353
	jumpn 012,%L1354
	jrst %L1391
%L1353:
	jumpn 012,%L1391
%L1354:
	trnn 1,010
	jrst %L1351
	caie 012,1
	jrst %L1391
%L1351:
	caie 015,1
	jrst %L1355
	move 4,013
	andi 4,6
	cain 4,4
	jrst %L1391
	trnn 013,010
	jrst %L1358
	move 4,013
	ash 4,-4
	caml 4,012
	jrst %L1391
	jrst %L1356
%L1358:
	move 4,013
	ash 4,-4
	jumpn 4,%L1391
%L1356:
	move 4,013
	andi 4,1
	add 012,4
	move 4,013
	lsh 4,-1
	andi 4,1
	add 012,4
	jrst %L1360
%L1355:
	cain 015,7
	jrst %L1364
	caie 015,017
	jrst %L1362
%L1364:
	cail 013,0
	cail 013,2
	jrst %L1391
	jrst %L1360
%L1362:
	jumpn 013,%L1391
%L1360:
	move 010,2
	subi 010,1
	move 1,014
	pushj 17,children
	move 011,1
	jumpe 1,%L1398
%L1380:
	subi 011,1
	jumpe 010,%L1391
	move 4,0777777(017)
	add 4,010
	ldb 2,[POINT 10,(4),30]
	jumpe 2,%L1391
	camle 2,010
	jrst %L1391
	sub 010,2
	move 1,0777775(017)
	add 1,010
	movei 3,0
	cain 015,016
	jrst %L1379
	caie 015,017
	jrst %L1378
	cain 011,1
%L1379:
	movei 3,1
%L1378:
	move 6,0777764(017)
	movem 6,(017)
	move 4,016
	pushj 17,check
	seto 2,
	jumpn 1,%L1347
	jumpn 011,%L1380
%L1398:
	move 3,014
	lsh 3,-017
	andi 3,037
	move 4,0777776(017)
	sub 4,(016)
	addi 4,1
	seto 2,
	came 3,4
	jrst %L1347
	move 011,0777775(017)
	movei 014,0
	caml 014,012
	jrst %L1400
%L1394:
	jumpe 010,%L1391
	move 7,0777764(017)
	skipn (7)
	jrst %L1391
	move 6,0777764(017)
	sos (6)
	hrrz 4,(011)
	cail 4,0
	cail 4,0101
	jrst %L1391
	move 3,(011)
	ldb 4,[POINT 4,3,17]
	caie 4,1
	jrst %L1391
	lsh 3,-027
	cail 3,0
	cail 3,020
	jrst %L1391
	caie 015,1
	jrst %L1390
	trnn 013,010
	jrst %L1390
	move 4,013
	ash 4,-4
	came 014,4
	jrst %L1390
	move 4,(011)
	and 4,[020000000]
	jumpn 4,%L1391
	jumpe 3,%L1390
%L1391:
	seto 2,
	jrst %L1347
%L1390:
	move 1,011
	pushj 17,dsh_record_words
	camle 1,010
	jrst %L1391
	sub 010,1
	add 011,1
	addi 014,1
	camge 014,012
	jrst %L1394
%L1400:
	skipe 010
	tdza 4,4
	movei 4,1
	move 2,4
	subi 2,1
%L1347:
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
	jumpe 1,%L1406
	jumpe 2,%L1406
	cail 2,0
	cail 2,01021
	trna
	jrst %L1405
%L1406:
	seto 1,
	jrst %L1404
%L1405:
	movei 4,0777776(017)
	movem 4,(017)
	movei 3,0
	movei 4,0777777(017)
	pushj 17,check
%L1404:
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
	jrst %L1417
%L1415:
	move 1,010
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,011
	pushj 17,ir60_run_records
	skipe 0140(011)
	jrst %L1409
	move 1,010
	movei 2,1
	pushj 17,pf62_child
	move 010,1
	move 4,(1)
	andi 4,037
	cain 4,2
	jrst %L1415
%L1417:
	ldb 4,[POINT 5,(010),20]
	movem 4,dsh_nodes_active
	move 1,011
	move 2,010
	pushj 17,dsh_exec_node
	setzm dsh_nodes_active
%L1409:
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
	jumpe 3,%L1429
%L1427:
	jumpe 013,%L1422
	move 1,012
	move 2,011
	move 3,010
	pushj 17,dsys_write_words
	jrst %L1423
%L1422:
	move 1,012
	move 2,011
	move 3,010
	pushj 17,dsys_read_words
%L1423:
	jumple 1,%L1425
	move 3,1
	tlc 3,0400000
	move 4,010
	tlc 4,0400000
	camg 3,4
	jrst %L1424
%L1425:
	seto 1,
	jrst %L1418
%L1424:
	add 011,1
	sub 010,1
	jumpn 010,%L1427
%L1429:
	movei 1,0
%L1418:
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
	jumpn 1,%L1432
	movei 4,0777777(017)
	skipn 010,(4)
	jrst %L1432
	cail 010,0
	cail 010,01021
	trna
	jrst %L1431
%L1432:
	movei 1,2
	jrst %L1430
%L1431:
	move 1,010
	pushj 17,dsh_heap_alloc
	move 011,1
	movei 1,2
	jumpe 011,%L1430
	movei 1,0
	move 2,011
	move 3,010
	movei 4,0
	pushj 17,ir59_transfer
	jumpn 1,%L1436
	movei 2,(017)
	movei 3,1
	pushj 17,dsys_read_words
	jumpn 1,%L1436
	move 1,011
	move 2,010
	pushj 17,pf62_validate
	jumpn 1,%L1436
	add 010,011
	subi 010,1
	move 1,012
	move 2,010
	pushj 17,ir60_run_records
	move 013,1
%L1436:
	move 1,011
	pushj 17,dsh_heap_free
	move 1,013
%L1430:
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
	jumpn 1,%L1445
	move 1,010
	movei 2,0
	pushj 17,pf62_child
	move 012,1
	ldb 4,[POINT 10,(1),30]
	movem 4,0777777(017)
	pushj 17,dsys_pipe
	movei 4,2
	camn 1,[-1]
	jrst %L1445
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
	jumpe 011,%L1457
	move 1,013
	pushj 17,dsys_close
	move 4,011
	jrst %L1445
%L1457:
	move 1,013
	movei 2,0777777(017)
	movei 3,1
	movei 4,1
	pushj 17,ir59_transfer
	move 011,1
	jumpn 1,%L1460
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
%L1460:
	move 1,013
	pushj 17,dsys_close
	jumpe 011,%L1465
	move 1,014
	move 2,(015)
	move 3,2
	movei 4,1
	pushj 17,dsh_cancel_group
	movei 4,2
	jrst %L1445
%L1465:
	movem 016,(017)
	move 1,014
	move 2,(015)
	move 3,2
	movei 4,1
	pushj 17,dsh_publish_background
	move 4,1
%L1445:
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
	jumpn 1,%L1470
	movei 6,0777765(017)
	movem 6,0777774(017)
	skipe 2,(6)
	jrst %L1469
%L1470:
	movei 1,0176
	jrst %L1468
%L1469:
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
	jrst %L1524
%L1498:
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
	jrst %L1487
	pushj 17,dsys_pipe
	camn 1,[-1]
	jrst %L1526
	hlrz 016,1
	hrrz 013,1
%L1487:
	move 3,0777770(017)
	caige 3,0
	movei 3,0
	move 6,013
	jumpge 013,%L1490
	movei 6,1
%L1490:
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
	jumpn 1,%L1489
	skipge (010)
	jrst %L1526
	skipge 0777770(017)
	jrst %L1494
	move 1,0777770(017)
	pushj 17,dsys_close
%L1494:
	jumpl 013,%L1495
	move 1,013
	pushj 17,dsys_close
%L1495:
	movem 016,0777770(017)
	jumpn 014,%L1496
	move 015,(010)
	skipe 0777767(017)
	jrst %L1496
	skipn 0137(011)
	jrst %L1496
	skipn 0136(011)
	jrst %L1496
	move 1,011
	move 2,015
	movei 3,7
	pushj 17,dsh_tty_give
%L1496:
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
	jrst %L1498
%L1524:
	skipn 0777767(017)
	jrst %L1499
	move 7,0777772(017)
	movem 7,(017)
	move 1,011
	move 2,015
	move 3,0777771(017)
	movei 4,0777765(017)
	move 4,(4)
	pushj 17,dsh_publish_background
	jrst %L1468
%L1499:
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
	jrst %L1502
	movei 014,0
	move 010,011
%L1516:
	skipn 1,0110(010)
	jrst %L1505
	move 7,(1)
	came 7,015
	jrst %L1505
	addi 1,4
	move 2,0777772(017)
	pushj 17,dsh_s6_copy
	skipn 0137(011)
	jrst %L1502
	skipn 0136(011)
	jrst %L1502
	pushj 17,dsh_tty_mode
	move 2,1
	cain 1,017
	jrst %L1502
	move 1,0110(010)
	pushj 17,dsh_job_set_tty
	jrst %L1502
%L1505:
	addi 010,1
	addi 014,1
	cail 014,0
	cail 014,4
	trna
	jrst %L1516
%L1502:
	skipn 0137(011)
	jrst %L1522
	jrst %L1528
%L1526:
	movei 012,2
%L1489:
	skipge 0777770(017)
	jrst %L1518
	move 1,0777770(017)
	pushj 17,dsys_close
%L1518:
	jumpl 016,%L1519
	move 1,016
	pushj 17,dsys_close
%L1519:
	jumpl 013,%L1520
	move 1,013
	pushj 17,dsys_close
%L1520:
	jumpe 015,%L1521
	move 1,011
	move 2,015
	move 3,0777771(017)
	move 4,014
	pushj 17,dsh_cancel_group
%L1521:
	skipe 0777767(017)
	jrst %L1522
	skipn 0137(011)
	jrst %L1522
	skipn 0136(011)
	jrst %L1522
%L1528:
	move 1,011
	pushj 17,dsh_tty_take
%L1522:
	move 1,012
%L1468:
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
%L1530:
	move 1,011
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,010
	pushj 17,dsh_exec_node
	jumpn 013,%L1538
	jumpn 1,%L1529
	jrst %L1533
%L1538:
	jumpe 1,%L1529
%L1533:
	move 1,011
	movei 2,1
	pushj 17,pf62_child
	move 2,1
	move 1,010
	pushj 17,dsh_exec_node
	move 012,1
	skipe 0140(010)
	jrst %L1529
	skipn 0142(010)
	jrst %L1530
%L1529:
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
	jrst %L1539
%L1563:
	movei 013,0777751(017)
	move 1,012
	move 2,010
	move 3,013
	movei 4,0
	pushj 17,dsh_expand_record
	jumpn 1,%L1547
	move 1,012
	move 2,015
	move 3,013
	movei 4,0
	pushj 17,dsh_var_set
	jumpe 1,%L1546
%L1547:
	movei 1,2
	jrst %L1539
%L1546:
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
	jrst %L1539
	skipe 0142(012)
	jrst %L1539
	addi 014,1
	ldb 4,[POINT 5,(011),15]
	move 3,014
	tlc 3,0400000
	tlc 4,0400000
	camge 3,4
	jrst %L1563
%L1539:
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
	jrst %L1604
	move 1,2
	movei 2,0
	pushj 17,ir58_arg
	move 2,1
	movei 016,0777746(017)
	move 1,014
	move 3,016
	movei 4,0
	pushj 17,dsh_expand_record
	jumpe 1,%L1567
%L1604:
	seto 1,
	jrst %L1566
%L1605:
	move 1,010
	movei 2,0
	pushj 17,pf62_child
	movem 1,(015)
	jrst %L1606
%L1567:
	move 1,010
	movei 2,0
	pushj 17,pf62_child
	move 010,1
	jumpe 1,%L1600
%L1598:
	move 4,(010)
	andi 4,037
	caie 4,017
	jrst %L1604
	ldb 4,[POINT 10,(010),30]
	aos 011,010
	sub 011,4
	subi 010,1
	movei 012,0
	ldb 4,[POINT 5,(010),15]
	cail 4,0
	cail 4,1
	trna
	jrst %L1602
%L1597:
	movei 013,0777762(017)
	move 1,014
	move 2,011
	move 3,013
	movei 4,0777776(017)
	pushj 17,dsh_expand_record
	jumpn 1,%L1604
	move 6,0777762(017)
	movem 6,(017)
	move 1,016
	move 2,013
	movei 3,0777776(017)
	movei 4,0
	pushj 17,dsh_wild_match
	jumpn 1,%L1605
	move 1,011
	pushj 17,dsh_record_words
	add 011,1
	addi 012,1
	ldb 4,[POINT 5,(010),15]
	move 3,012
	tlc 3,0400000
	tlc 4,0400000
	camge 3,4
	jrst %L1597
%L1602:
	move 1,010
	movei 2,1
	pushj 17,pf62_child
	move 010,1
	jumpn 1,%L1598
%L1600:
	setzm (015)
%L1606:
	movei 1,0
%L1566:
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
%L1608:
	movei 3,2
	skipn 2,0777774(017)
	jrst %L1607
	move 4,(2)
	andi 4,037
	jumpl 4,%L1643
	caile 4,020
	jrst %L1643
	jrst @%L1644(4)
%L1644:
	.word	.1613
	.word	.1614
	.word	.1618
	.word	.1618
	.word	.1618
	.word	.1636
	.word	.1626
	.word	.1618
	.word	.1627
	.word	.1629
	.word	.1629
	.word	.1637
	.word	.1642
	.word	.1641
	.word	.1630
	.word	.1643
	.word	.1635
%L1613:
	movei 3,0
	jrst %L1607
%L1614:
	setzm (017)
	setzm 0777777(017)
	setzm 0777776(017)
	setzm 0777775(017)
	move 1,011
	movei 3,0
	movei 4,1
	pushj 17,dsh_exec_simple_node
	jrst %L1645
%L1618:
	move 1,0777774(017)
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,011
	pushj 17,dsh_exec_node
	move 2,1
	skipe 0140(011)
	jrst %L1620
	skipn 0142(011)
	jrst %L1619
%L1620:
	move 3,2
	jrst %L1607
%L1619:
	move 1,0777774(017)
	move 4,(1)
	andi 4,037
	caie 4,3
	jrst %L1621
	move 3,2
	jumpn 2,%L1607
%L1621:
	move 4,(1)
	andi 4,037
	caie 4,4
	jrst %L1622
	movei 3,0
	jumpe 2,%L1607
%L1622:
	move 4,(1)
	andi 4,037
	caie 4,7
	jrst %L1623
	jumpe 2,%L1623
	movei 2,2
	pushj 17,pf62_child
	movem 1,0777774(017)
	movei 3,0
	jumpe 1,%L1607
	jrst %L1608
%L1623:
	move 1,0777774(017)
	movei 2,1
	pushj 17,pf62_child
	movem 1,0777774(017)
	jrst %L1608
%L1626:
	move 1,0777774(017)
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,011
	pushj 17,dsh_exec_node
	skipe 1
	tdza 3,3
	movei 3,1
	jrst %L1607
%L1627:
	move 1,011
	move 2,0777774(017)
	pushj 17,dsh_exec_for
	jrst %L1645
%L1629:
	move 3,(2)
	andi 3,037
	movei 6,012
	came 3,6
	tdza 3,3
	movei 3,1
	move 1,011
	pushj 17,dsh_exec_loop
	jrst %L1645
%L1630:
	move 1,011
	move 2,0777774(017)
	movei 3,0777774(017)
	pushj 17,dsh_case_select
	movei 3,2
	jumpn 1,%L1607
	movei 3,0
	movei 4,0777774(017)
	skipn (4)
	jrst %L1607
	jrst %L1608
%L1635:
	movei 010,0777774(017)
	move 1,(010)
	movei 2,0
	pushj 17,pf62_child
	movem 1,(010)
	jrst %L1608
%L1636:
	move 1,011
	movei 4,0777774(017)
	move 2,(4)
	movei 3,0
	jrst %L1646
%L1637:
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
	jrst %L1639
	caie 4,1
	jrst %L1638
%L1639:
	move 1,011
	move 2,3
	movei 3,1
%L1646:
	pushj 17,dsh_exec_pipeline
	jrst %L1645
%L1638:
	caie 4,020
	jrst %L1642
	move 1,011
	pushj 17,dsh_exec_background_group
	jrst %L1645
%L1641:
	move 1,011
	movei 4,0777774(017)
	move 2,(4)
	pushj 17,dsh_define_function
%L1645:
	move 3,1
	jrst %L1607
%L1642:
	movei 3,0176
	jrst %L1607
%L1643:
	movei 3,2
%L1607:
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
	move 014,3
	move 010,3(1)
	movei 013,0
	caml 013,3
	jrst %L1660
%L1658:
	move 1,011
	pushj 17,dsh_record_kw
	move 012,1
	move 1,011
	pushj 17,dsh_record_words
	add 011,1
	cail 012,1
	cail 012,010
	jrst %L1654
	aoja 010,%L1651
%L1654:
	cail 012,010
	cail 012,014
	jrst %L1651
	hrroi 1,0777772
	sojl 010,%L1648	; decrement_and_branch_until_zero
%L1651:
	addi 013,1
	camge 013,014
	jrst %L1658
%L1660:
	movem 010,3(015)
	movei 1,0
%L1648:
	movei 0,010
	hrli 0,0777773(017)
	blt 0,015
	sub 017,[6,,6]
	popj 17,

	.globl	dsh_script_init
dsh_script_init:
	push 017,010
	move 010,1
	jumpe 1,%L1661
	move 1,(1)
	pushj 17,dsh_heap_free
	setzm (010)
	setzm 1(010)
	setzm 2(010)
	setzm 3(010)
%L1661:
	pop 017,010
	popj 17,

dsh_script_append:
	add 017,[020,,020]
	movem 016,0777761(017)
	movei 0,0777762(017)
	hrli 0,010
	blt 0,0777767(017)
	move 014,1
	movem 2,0777774(017)
	skipn 013,2(1)
	jrst %L1666
	hrroi 1,0777773
	cail 013,0
	cail 013,040
	jrst %L1665
	addi 013,1
%L1666:
	movei 2,040
	sub 2,013
	setzm (017)
	movei 6,0777770(017)
	movem 6,0777775(017)
	movem 6,0777777(017)
	move 1,0777774(017)
	movei 3,0777771(017)
	movei 4,0
	pushj 17,pf63_lex
	move 012,1
	jumpn 1,%L1671
	movei 6,0777771(017)
	movem 6,0777776(017)
	skipe (6)
	jrst %L1670
%L1671:
	move 1,012
	jrst %L1665
%L1670:
	move 011,1(014)
	move 4,011
	move 6,0777775(017)
	add 4,(6)
	skipe 015,013
	movei 015,1
	add 015,4
	move 010,(014)
	move 016,010
	move 1,010
	move 2,015
	pushj 17,dsh_heap_grow
	jumpn 1,%L1673
	move 1,015
	pushj 17,dsh_heap_alloc
	move 010,1
	hrroi 1,0777773
	jumpe 010,%L1665
	caml 012,011
	jrst %L1673
	move 2,010
	move 3,016
	move 4,011
%L1681:
	move 6,(3)
	movem 6,(2)
	addi 3,1
	addi 2,1
	sojn 4,%L1681	; decrement_and_branch_until_zero
%L1673:
	jumpe 013,%L1682
	move 4,010
	add 4,011
	movsi 6,2
	movem 6,(4)
	addi 011,1
%L1682:
	add 011,010
	movem 011,(017)
	movei 011,0777772(017)
	movem 011,0777777(017)
	move 1,0777774(017)
	move 6,0777776(017)
	move 2,(6)
	movei 3,0777773(017)
	movei 4,0
	pushj 17,pf63_lex
	move 012,1
	jumpn 1,%L1688
	movei 4,0777773(017)
	move 4,(4)
	move 6,0777776(017)
	came 4,(6)
	jrst %L1688
	move 011,(011)
	move 6,0777775(017)
	camn 011,(6)
	jrst %L1687
%L1688:
	camn 010,016
	jrst %L1689
	move 1,010
	pushj 17,dsh_heap_free
	jrst %L1690
%L1689:
	move 1,010
	move 2,1(014)
	pushj 17,dsh_heap_trim
%L1690:
	skipe 1,012
	jrst %L1665
	seto 1,
	jrst %L1665
%L1687:
	camn 010,016
	jrst %L1692
	move 1,016
	pushj 17,dsh_heap_free
%L1692:
	movem 010,(014)
	move 6,0777776(017)
	add 013,(6)
	movem 013,2(014)
	movem 015,1(014)
	movei 1,0
%L1665:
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
	jrst %L1696
	move 1,012
	pushj 17,dsh_script_init
	setzb 1,(016)
	jrst %L1695
%L1696:
	move 014,dsh_nodes_active
	hrroi 1,0777773
	cail 014,0
	cail 014,020
	jrst %L1695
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
	jumpe 1,%L1700
	skipn 4,1(012)
	jrst %L1723
	move 3,010
	add 3,011
	add 3,4
	add 4,011
	move 2,011
%L1706:
	subi 3,1
	subi 4,1
	move 6,(4)
	movem 6,(3)
	came 4,2
	jrst %L1706
%L1723:
	move 015,011
	add 015,010
	setzm (012)
	jrst %L1708
%L1700:
	move 1,013
	pushj 17,dsh_heap_alloc
	move 011,1
	hrroi 1,0777773
	jumpe 011,%L1695
%L1708:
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
	jumpn 013,%L1717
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
%L1717:
	move 1,011
	pushj 17,dsh_heap_free
	move 1,013
%L1695:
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
	jumpe 1,%L1726
	jumpe 010,%L1726
	jumpe 3,%L1726
	jumpe 4,%L1726
	jumpn 015,%L1725
%L1726:
	seto 4,
	jrst %L1724
%L1725:
	setzm (015)
	move 6,0134(1)
	movem 6,(4)
	move 011,2(010)
	move 014,1(010)
	move 1,010
	pushj 17,dsh_script_append
	move 4,1
	jumpn 1,%L1724
	came 011,2(010)
	jrst %L1728
	skipe 4,3(010)
	movei 4,1
	movem 4,(015)
	jrst %L1734
%L1728:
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
	jumpn 1,%L1724
	skipn 3(010)
	jrst %L1733
	movei 6,1
	movem 6,(015)
%L1734:
	movei 4,0
	jrst %L1724
%L1733:
	move 1,013
	move 2,010
	move 3,012
	pushj 17,dsh_script_execute
	move 4,1
%L1724:
	move 1,4
	movei 0,010
	hrli 0,0777773(017)
	blt 0,015
	sub 017,[6,,6]
	popj 17,

	.globl	dsh_script_finish
dsh_script_finish:
	jumpe 1,%L1737
	jumpe 2,%L1737
	jumpn 3,%L1736
%L1737:
	seto 4,
	jrst %L1735
%L1736:
	hrroi 4,0777772
	skipn 3(2)
	jrst dsh_script_execute
%L1735:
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
	jumpn 1,%L1740
	move 1,012
	move 2,011
	movei 3,(017)
	pushj 17,dsh_script_execute
	move 010,1
%L1740:
	move 1,011
	pushj 17,dsh_script_init
	jumpn 010,%L1743
	movei 4,(017)
	move 1,(4)
	jrst %L1739
%L1743:
	movei 1,2
	move 2,[POINT 9,%LLC8,8]
	pushj 17,u_puts
	movei 1,2
	pushj 17,u_crlf
	movei 1,2
%L1739:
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
