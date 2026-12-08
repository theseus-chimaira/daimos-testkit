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
	push 017,010
	push 017,011
	push 017,012
	move 012,1
	movei 011,0
	movei 010,dsh_functions
%L19:
	skipn 2,(010)
	jrst %L13
	move 1,012
	pushj 17,dsh_s6_equal_record
	move 4,010
	jumpn 1,%L10
%L13:
	addi 010,1
	addi 011,1
	cail 011,0
	cail 011,4
	trna
	jrst %L19
	movei 4,0
%L10:
	move 1,4
	pop 017,012
	pop 017,011
	pop 017,010
	popj 17,

dsh_define_function:
	add 017,[027,,027]
	movem 016,0777752(017)
	movei 0,0777753(017)
	hrli 0,010
	blt 0,0777760(017)
	setzm 0777777(017)
	setzm (017)
	movem 1,0777775(017)
	move 010,2
	ldb 4,[POINT 5,(2),15]
	jumpe 4,%L73
	move 1,2
	movei 2,0
	pushj 17,pf62_child
	jumpe 1,%L73
	move 1,010
	movei 2,0
	pushj 17,ir58_arg
	move 2,1
	movei 6,0777761(017)
	movem 6,0777776(017)
	move 1,6
	pushj 17,dsh_s6_from_counted
	movei 3,2
	jumpn 1,%L22
	move 1,0777776(017)
	pushj 17,dsh_find_function
	skipe 011,1
	movei 011,1
	jumpe 011,%L32
	move 014,1
	movei 7,dsh_functions
	sub 014,7
	jrst %L33
%L32:
	movei 014,0
%L33:
	jumpe 011,%L35
	move 4,(1)
	ldb 015,[POINT 5,0777777(4),20]
	jrst %L36
%L35:
	movei 015,0
%L36:
	move 1,010
	movei 2,0
	pushj 17,pf62_child
	ldb 016,[POINT 5,(1),20]
	ldb 012,[POINT 10,(1),30]
	move 013,1
	addi 013,1
	sub 013,012
	move 4,dsh_function_nodes_used
	sub 4,015
	add 4,016
	movei 3,2
	caile 4,010
	jrst %L22
	movei 4,0
	jumpe 011,%L46
	move 6,0777775(017)
	skipe 0144(6)
	jrst %L22
	jrst %L47
%L72:
	move 014,4
	movei 011,1
	jrst %L40
%L46:
	skipn dsh_functions(4)
	jrst %L72
	addi 4,1
	caig 4,3
	jrst %L46
%L40:
	movei 3,2
	jumpe 011,%L22
%L47:
	move 010,0777761(017)
	addi 010,5
	move 7,010
	move 6,010
	lsh 6,-43
	tlz 7,0400000
	divi 6,6
	movem 6,0777777(017)
	movem 7,(017)
	move 010,0777777(017)
	addi 010,1
	move 1,012
	add 1,010
	pushj 17,dsh_heap_alloc
	move 011,1
	movei 3,2
	jumpe 1,%L22
	jumpe 012,%L71
	move 3,1
	move 1,013
	move 4,012
%L55:
	move 7,(1)
	movem 7,(3)
	addi 1,1
	addi 3,1
	sojn 4,%L55	; decrement_and_branch_until_zero
%L71:
	add 012,011
	move 1,0777776(017)
	move 2,012
	move 3,010
	pushj 17,dsh_s6_pack
	jumpe 1,%L57
	move 1,011
	pushj 17,dsh_heap_free
%L73:
	movei 3,2
	jrst %L22
%L57:
	jumpe 015,%L62
	move 1,dsh_functions(014)
	ldb 4,[POINT 10,0777777(1),30]
	sub 1,4
	pushj 17,dsh_heap_free
%L62:
	movem 012,dsh_functions(014)
	move 4,dsh_function_nodes_used
	sub 4,015
	add 4,016
	movem 4,dsh_function_nodes_used
	movei 3,0
%L22:
	move 1,3
	move 016,0777752(017)
	movei 0,010
	hrli 0,0777753(017)
	blt 0,015
	sub 017,[027,,027]
	popj 17,

dsh_exec_function:
	add 017,[5,,5]
	movei 0,0777774(017)
	hrli 0,010
	blt 0,(017)
	move 010,1
	skipl 6,0144(1)
	cail 6,3
	jrst %L76
	jumpn 3,%L75
%L76:
	movei 1,2
	jrst %L74
%L75:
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
	jrst %L77
	move 1,0143(010)
	setzm 0142(010)
%L77:
	sos 0144(010)
	movem 011,0131(010)
	movem 013,0132(010)
	movem 012,0130(010)
	movem 014,0133(010)
%L74:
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
	jrst %L86
%L84:
	move 1,012
	move 2,010
	pushj 17,dsh_s6_get
	move 2,1
	move 1,013
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L78
	addi 010,1
	camge 010,011
	jrst %L84
%L86:
	movei 4,0
%L78:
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
	jrst %L95
%L93:
	move 1,010
	move 2,011
	pushj 17,dsh_s6_get
	move 4,011
	cain 1,075
	jrst %L87
	addi 011,1
	camge 011,(010)
	jrst %L93
%L95:
	seto 4,
%L87:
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
	jumpn 1,%L98
	addi 010,1
	move 1,012
	move 2,011
	move 3,010
	move 4,(011)
	pushj 17,dsh_copy_range
	movei 4,0
	jumpe 1,%L96
%L98:
	seto 4,
%L96:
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
	jrst %L99
	addi 1,1
	movei 6,0777
	movem 6,(017)
	movei 3,0
	movei 4,010
	pushj 17,u_s6_uint
	seto 4,
	jumpl 1,%L99
	movem 1,(010)
	movei 4,0
%L99:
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
	jumpl 1,%L102
	movem 1,(010)
	movei 4,0
%L102:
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
	jrst %L104
	move 013,0133(1)
	move 011,0131(1)
	move 012,0132(1)
	camg 4,[-0377777777776]
	jrst %L106
	setzm 0131(1)
	move 6,3
	addi 6,2
	movem 6,0132(1)
	subi 2,2
	movem 2,0133(1)
%L106:
	move 2,1(3)
	pushj 17,dsh_execute_counted_file
	movem 011,0131(010)
	movem 012,0132(010)
	movem 013,0133(010)
	move 6,1
%L104:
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
%L117:
	move 2,(010)
	addi 010,1
	jumpe 2,%L110
	move 1,012
	pushj 17,dsh_s6_equal
	jumpn 1,%L109
%L110:
	addi 011,1
	cail 011,0
	cail 011,010
	trna
	jrst %L117
%L109:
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
	jrst %L120
	move 6,1(1)
	came 6,[-0122136232637]
	jrst %L134
	move 4,2(1)
	lsh 4,-036
	movei 1,020
	cain 4,063
	jrst %L119
	jrst %L134
%L120:
	cail 5,1
	cail 5,7
	jrst %L134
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
	jumpe 2,%L134
%L130:
	move 1,6
	camn 3,names%0(6)
	jrst %L119
	addi 6,1
	cail 6,0
	cail 6,020
	trna
	jrst %L130
%L134:
	seto 1,
%L119:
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
	jumpl 012,%L378
	caile 012,020
	jrst %L378
	jrst @%L379(012)
%L379:
	.word	.141
	.word	.148
	.word	.151
	.word	.195
	.word	.204
	.word	.253
	.word	.262
	.word	.273
	.word	.378
	.word	.378
	.word	.141
	.word	.299
	.word	.302
	.word	.302
	.word	.302
	.word	.303
	.word	.364
%L141:
	camle 4,[-0377777777776]
	jrst %L366
	caie 012,012
	jrst %L142
	skipn 0144(013)
	jrst %L366
%L142:
	move 6,0134(013)
	movem 6,0777776(017)
	caie 2,2
	jrst %L144
	move 1,3
	movei 2,0
	movei 3,0777776(017)
	pushj 17,dsh_parse_uint
	movei 6,2
	jumpn 1,%L135
%L144:
	movei 4,0777776(017)
	move 1,(4)
	andi 1,0377
	movem 1,(4)
	caie 012,012
	jrst %L147
	movei 6,1
	movem 6,0142(013)
	movem 1,0143(013)
	jrst %L387
%L147:
	movei 6,1
	movem 6,0140(013)
	movem 1,0141(013)
	jrst %L375
%L148:
	caie 2,2
	jrst %L185
	move 1,1(014)
	pushj 17,dsys_chdir
	movei 6,0
	jumpe 1,%L135
	jrst %L185
%L151:
	cain 2,2
	jrst %L153
	caie 2,3
	jrst %L154
	movei 011,0777732(017)
	move 1,011
	move 2,3
	pushj 17,dsh_s6_from_counted
	jumpn 1,%L366
	movei 010,0777746(017)
	move 1,010
	move 2,2(014)
	pushj 17,dsh_s6_from_counted
	jumpn 1,%L366
	move 1,013
	move 2,011
	move 3,010
	jrst %L390
%L154:
	movei 6,2
	caie 2,1
	jrst %L135
	movei 011,0
%L194:
	movei 010,0777732(017)
	movei 012,0777746(017)
	move 1,013
	move 2,011
	move 3,010
	move 4,012
	pushj 17,dsh_var_at
	movei 6,1
	jumpl 1,%L135
	jumpe 1,%L174
	movei 1,1
	move 2,010
	pushj 17,dsh_s6_put
	jumpn 1,%L185
	movei 1,1
	movei 2,075
	pushj 17,u_putc
	jumpn 1,%L185
	movei 1,1
	move 2,012
	pushj 17,dsh_s6_put
	jumpn 1,%L185
	movei 1,1
	pushj 17,u_crlf
	jumpe 1,%L174
%L185:
	movei 6,1
	jrst %L135
%L174:
	addi 011,1
	movei 6,0
	cail 011,0
	cail 011,0100
	jrst %L135
	jrst %L194
%L195:
	caie 2,2
	jrst %L366
	movei 010,0777732(017)
	move 1,010
	move 2,3
	pushj 17,dsh_s6_from_counted
	jumpn 1,%L366
	move 1,013
	move 2,010
	pushj 17,dsh_var_unset
	jrst %L389
%L204:
	movei 6,2
	caie 2,2
	jrst %L135
%L153:
	movei 014,0777762(017)
	move 1,014
	move 2,3
	pushj 17,dsh_s6_from_counted
	movei 6,2
	jumpn 1,%L135
	move 1,014
	pushj 17,dsh_find_equal
	move 2,1
	jumpl 1,%L213
	cain 012,2
	jumpe 1,%L366
	movei 010,0777732(017)
	movei 011,0777746(017)
	move 1,014
	move 3,010
	move 4,011
	pushj 17,dsh_split_assignment
	jumpn 1,%L366
	movei 6,4
	came 012,6
	tdza 4,4
	movei 4,1
	move 1,013
	move 2,010
	move 3,011
	jrst %L388
%L213:
	movei 6,2
	cain 012,2
	jrst %L135
	move 1,013
	move 2,014
	pushj 17,dsh_var_get
	move 010,1
	movei 011,0777746(017)
	move 1,011
	pushj 17,dsh_s6_clear
	jumpe 010,%L242
	move 1,011
	move 2,010
	pushj 17,dsh_s6_copy
%L242:
	move 1,013
	move 2,014
	move 3,011
	movei 4,1
	jrst %L388
%L253:
	caie 2,1
	jrst %L254
	movei 1,031
	movei 2,0
	pushj 17,dsys_procctl
	move 010,1
	movei 6,1
	jumpl 1,%L135
	movei 1,031
	move 2,010
	pushj 17,dsys_procctl
	movei 011,0
	movei 1,1
	move 2,010
	movei 3,3
	pushj 17,u_put_octal
	jumpn 1,%L257
	movei 1,1
	pushj 17,u_crlf
	jumpe 1,%L256
%L257:
	movei 011,1
%L256:
	move 6,011
	jrst %L135
%L254:
	caie 2,2
	jrst %L366
	move 1,3
	movei 2,0777777(017)
	pushj 17,dsh_parse_octal
	jumpn 1,%L366
	movei 4,0777777(017)
	move 2,(4)
	andi 2,0777
	movei 1,031
	pushj 17,dsys_procctl
	move 6,1
	lsh 6,-043
	jrst %L135
%L262:
	movei 6,2
	camle 4,[-0377777777776]
	jrst %L135
	movei 6,1
	movem 6,(017)
	caie 2,2
	jrst %L264
	move 1,3
	movei 2,0
	movei 3,(017)
	pushj 17,dsh_parse_uint
	movei 6,2
	jumpn 1,%L135
%L264:
	movei 7,(017)
	move 2,(7)
	move 3,2
	tlc 3,0400000
	move 1,0133(013)
	move 4,1
	tlc 4,0400000
	movei 6,1
	camle 3,4
	jrst %L135
	jumpe 2,%L375
	skipn 0131(013)
	jrst %L269
	move 010,2
	muli 010,014
	trne 010,1
	tloa 011,0400000
	tlz 011,0400000
	addm 011,0131(013)
	jrst %L271
%L269:
	move 7,(7)
	addm 7,0132(013)
%L271:
	movei 4,(017)
	sub 1,(4)
	movem 1,0133(013)
	jrst %L375
%L273:
	caie 2,2
	jrst %L366
	movei 011,0777732(017)
	move 1,011
	move 2,3
	pushj 17,dsh_s6_from_counted
	jumpn 1,%L366
	movei 010,0777746(017)
	move 1,010
	pushj 17,dsh_s6_clear
%L280:
	movei 1,0
	pushj 17,dsys_readchar
	move 2,1
	camn 1,[-2]
	jrst %L280
	movei 6,1
	jumpl 1,%L135
	cain 1,015
	jrst %L281
	cain 1,012
	jrst %L281
	cail 1,0141
	cail 1,0173
	jrst %L287
	subi 2,040
%L287:
	cail 2,040
	cail 2,0140
	jrst %L280
	move 1,010
	pushj 17,dsh_s6_append
	movei 6,1
	jumpn 1,%L135
	jrst %L280
%L281:
	move 1,013
	move 2,011
	movei 3,0777746(017)
%L390:
	movei 4,0
%L388:
	pushj 17,dsh_var_set
%L389:
	skipe 6,1
	movei 6,1
	jrst %L135
%L299:
	move 1,013
	pushj 17,dsh_builtin_jobs
	jrst %L387
%L302:
	move 1,013
	move 4,012
	pushj 17,dsh_builtin_job_control
%L387:
	move 6,1
	jrst %L135
%L303:
	caie 2,1
	jrst %L304
	movei 011,0
	move 010,013
%L318:
	skipn 2,0100(010)
	jrst %L307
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
%L307:
	addi 010,1
	addi 011,1
	movei 6,0
	cail 011,0
	cail 011,010
	jrst %L135
	jrst %L318
%L304:
	caie 2,2
	jrst %L366
	movei 010,0777762(017)
	move 1,010
	move 2,3
	pushj 17,dsh_s6_from_counted
	jumpn 1,%L366
	move 1,010
	pushj 17,dsh_find_equal
	move 2,1
	jumple 1,%L366
	movei 012,0777732(017)
	movei 014,0777746(017)
	move 1,010
	move 3,012
	move 4,014
	pushj 17,dsh_split_assignment
	movei 6,2
	jumpn 1,%L135
	move 1,013
	move 2,012
	pushj 17,dsh_alias_find
	move 011,1
	caie 1,010
	jrst %L342
	movei 011,0
	move 3,013
	addi 3,0100
%L348:
	move 4,(3)
	addi 3,1
	jumpe 4,%L344
	addi 011,1
	cail 011,0
	cail 011,010
	trna
	jrst %L348
%L344:
	movei 6,1
	cain 011,010
	jrst %L135
	move 010,013
	add 010,011
	movei 1,030
	pushj 17,dsh_heap_alloc
	movem 1,0100(010)
	movei 6,1
	jumpe 1,%L135
%L342:
	move 010,013
	add 010,011
	move 1,0100(010)
	move 2,012
	pushj 17,dsh_s6_copy
	move 1,0100(010)
	addi 1,014
	move 2,014
	pushj 17,dsh_s6_copy
	jrst %L375
%L364:
	caie 2,2
	jrst %L366
	movei 010,0777732(017)
	move 1,010
	move 2,3
	pushj 17,dsh_s6_from_counted
	jumpe 1,%L365
%L366:
	movei 6,2
	jrst %L135
%L365:
	move 1,013
	move 2,010
	pushj 17,dsh_alias_find
	move 011,1
	cain 1,010
	jrst %L375
	move 010,013
	add 010,1
	move 1,0100(010)
	pushj 17,dsh_heap_free
	setzm 0100(010)
%L375:
	movei 6,0
	jrst %L135
%L378:
	seto 6,
%L135:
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
	jumpl 010,%L391
	movei 013,0777753(017)
	move 1,013
	move 2,010
	pushj 17,u_text_open_fd
	jumpe 1,%L393
	move 1,010
	pushj 17,dsys_close
	movei 1,1
	jrst %L391
%L417:
	movei 010,1
	jrst %L397
%L418:
	movei 010,2
	jrst %L397
%L393:
	move 1,012
	pushj 17,dsh_script_init
	setzb 010,0777777(017)
%L396:
	move 1,013
	pushj 17,dsh_read_line
	camn 1,[-1]
	jrst %L397
	jumpl 1,%L417
	setzm 0777776(017)
	movei 4,0777776(017)
	movem 4,(017)
	move 1,011
	move 2,012
	movei 3,dsh_transient_v43
	movei 4,0777777(017)
	pushj 17,dsh_script_feed
	move 010,1
	jumpn 1,%L418
	movei 4,0777777(017)
	move 4,(4)
	movem 4,0134(011)
	skipn 0140(011)
	jrst %L396
%L397:
	jumpn 010,%L410
	skipe 0140(011)
	jrst %L410
	move 1,011
	move 2,012
	movei 3,0777777(017)
	pushj 17,dsh_script_finish
	jumpn 1,%L413
	movei 4,0777777(017)
	move 010,(4)
	jrst %L410
%L413:
	movei 010,2
%L410:
	move 1,012
	pushj 17,dsh_script_init
	move 1,013
	pushj 17,u_text_close
	move 1,010
%L391:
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
	jumpn 1,%L438
	move 1,010
	movei 2,dsh_transient_v43
	pop 017,010
	jrst dsh_execute_counted_file
%L438:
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
	jrst %L440
	camle 4,014
	jrst %L442
	add 011,(010)
	move 1,012
	move 2,011
	pushj 17,dsh_record_copy
%L442:
	addm 013,(010)
	movei 1,0
%L440:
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
	jrst %L445
	camle 3,2
	jrst %L447
	add 5,(011)
	move 2,5
	move 3,010
	pushj 17,dsh_s6_pack
	seto 4,
	jumpn 1,%L445
%L447:
	addm 010,(011)
	movei 4,0
%L445:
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
	jrst %L454
	caile 3,0100
	jrst %L454
	caig 5,0146
	jumpn 2,%L453
%L454:
	seto 1,
	jrst %L450
%L453:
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
	jrst %L450
	camle 4,0777776(017)
	jrst %L456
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
%L456:
	move 4,015
	add 4,(013)
	addi 4,1
	movem 4,(013)
	movei 1,0
%L450:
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
	jumpn 1,%L461
	movei 012,0
	caml 012,016
	jrst %L492
	move 010,0777766(017)
%L472:
	move 1,011
	move 2,013
	movei 3,(017)
	move 4,(010)
	addi 010,1
	pushj 17,dsh_append_record
	seto 3,
	jumpn 1,%L461
	addi 012,1
	camge 012,016
	jrst %L472
%L492:
	setzb 014,012
	move 010,015
%L484:
	move 4,(010)
	and 4,[0200000000000]
	jumpe 4,%L475
	move 1,011
	move 2,013
	movei 3,(017)
	move 4,010
	pushj 17,dsh_append_env_record
	seto 3,
	jumpn 1,%L461
	addi 014,1
%L475:
	addi 010,1
	addi 012,1
	caig 012,077
	jrst %L484
	movei 2,(017)
	move 4,(017)
	addi 4,3
	seto 3,
	caile 4,0300
	jrst %L461
	move 3,4
	camle 4,013
	jrst %L461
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
%L461:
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
	jumpl 1,%L497
	cail 1,0
	cail 1,061
	trna
	jrst %L502
	pushj 17,dsh_heap_alloc
	move 011,1
	movei 4,2
	jumpe 1,%L497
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
	jrst %L502
	move 1,011
	pushj 17,dsh_heap_free
	movei 4,2
	jrst %L497
%L502:
	move 1,011
	pushj 17,dsys_run
	move 010,1
	camn 011,[dsh_transient_v43]
	jrst %L506
	move 1,011
	pushj 17,dsh_heap_free
%L506:
	jumpge 010,%L510
	move 1,012
	movei 2,dsh_transient_v43
	movei 3,022
	pushj 17,dsh_s6_pack
	jumpn 1,%L511
	movei 1,dsh_transient_v43
	movei 2,0777764(017)
	pushj 17,dsys_stat
	movei 4,0176
	jumpe 1,%L497
%L511:
	movei 4,0177
	jrst %L497
%L510:
	skipn 0777747(017)
	jrst %L519
	move 6,0777747(017)
	movem 010,(6)
%L519:
	movei 4,0
%L497:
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
	jumpn 1,%L520
	skipn (010)
	jrst %L522
	move 2,(010)
	subi 2,1
	move 1,010
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L522
	move 1,010
	movei 2,057
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L520
%L522:
	move 1,010
	move 2,0777776(017)
	pushj 17,dsh_s6_append_s6
	move 4,1
%L520:
	move 1,4
	pop 017,010
	popj 17,

name%1:
	.long	4
	.long	52107051008
	.space	40
dsh_path_value:
	movei 2,name%1
	jrst dsh_var_get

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
	jrst %L540
%L538:
	camn 010,(011)
	jrst %L532
	move 1,011
	move 2,010
	pushj 17,dsh_s6_get
	caie 1,072
	jrst %L530
%L532:
	movei 013,0777760(017)
	move 6,0777747(017)
	movem 6,(017)
	move 1,013
	move 2,011
	move 3,012
	move 4,010
	pushj 17,dsh_make_path
	movei 4,2
	jumpn 1,%L527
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
	jrst %L527
	move 012,010
	addi 012,1
%L530:
	addi 010,1
	camg 010,(011)
	jrst %L538
%L540:
	movei 4,0177
%L527:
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
	jrst %L551
%L547:
	move 1,011
	move 2,010
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L552
	addi 010,1
	camge 010,(011)
	jrst %L547
%L551:
	move 1,012
	pushj 17,dsh_path_value
	move 2,1
	movei 1,0177
	jumpe 2,%L541
	jrst %L549
%L552:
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
	jrst %L541
%L549:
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
%L541:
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
	jrst %L553
	movei 1,014
	move 2,011
	pop 017,011
	pop 017,010
	jrst dsys_procctl
%L553:
	pop 017,011
	pop 017,010
	popj 17,

dsh_tty_take:
	push 017,010
	move 010,1
	skipn 0136(1)
	jrst %L556
	movei 1,014
	move 2,0135(010)
	pushj 17,dsys_procctl
%L556:
	skipn 0137(010)
	jrst %L555
	movei 1,027
	movei 2,0
	pop 017,010
	jrst dsys_procctl
%L555:
	pop 017,010
	popj 17,

dsh_tty_mode:
	movei 1,026
	movei 2,0
	pushj 17,dsys_procctl
	move 4,1
	andi 4,7
	jumpge 1,%L560
	movei 4,017
%L560:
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
	jumpn 1,%L561
	skipn 0137(012)
	jrst %L564
	move 1,012
	move 2,(011)
	movei 3,7
	pushj 17,dsh_tty_give
%L564:
	move 1,(011)
	movei 2,0777773(017)
	movei 3,0
	pushj 17,dsys_wait
	move 010,1
	movei 013,017
	came 1,(011)
	jrst %L566
	skipn 0136(012)
	jrst %L566
	pushj 17,dsh_tty_mode
	move 013,1
%L566:
	skipn 0137(012)
	jrst %L567
	move 1,012
	pushj 17,dsh_tty_take
%L567:
	movei 1,2
	came 010,(011)
	jrst %L561
	movei 1,0777773(017)
	ldb 011,[POINT 2,(1),17]
	caie 011,1
	jrst %L569
	hrrz 1,(1)
	jrst %L561
%L569:
	caie 011,2
	jrst %L570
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
	jrst %L561
%L570:
	movei 1,2
%L561:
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
	jrst %L583
%L582:
	caml 010,0777767(017)
	jrst %L576
	move 1,(017)
	move 2,010
	pushj 17,dsh_s6_get
	move 011,1
	caie 1,052
	jrst %L577
	move 1,014
	move 2,010
	pushj 17,dsh_mask_test
	jumpn 1,%L577
	move 016,010
	addi 010,1
	move 015,012
	jrst %L573
%L577:
	caie 011,077
	jrst %L580
	move 1,014
	move 2,010
	pushj 17,dsh_mask_test
	jumpe 1,%L579
%L580:
	move 1,013
	move 2,012
	pushj 17,dsh_s6_get
	came 011,1
	jrst %L576
%L579:
	addi 010,1
	aoja 012,%L573
%L576:
	movei 1,0
	jumpl 016,%L572
	move 010,016
	addi 010,1
	aos 012,015
%L573:
	camge 012,(013)
	jrst %L582
	jrst %L583
%L587:
	addi 010,1
%L583:
	caml 010,0777767(017)
	jrst %L584
	move 1,(017)
	move 2,010
	pushj 17,dsh_s6_get
	caie 1,052
	jrst %L584
	move 1,014
	move 2,010
	pushj 17,dsh_mask_test
	jumpe 1,%L587
%L584:
	came 010,0777767(017)
	tdza 1,1
	movei 1,1
%L572:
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

%LLC0:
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
	jrst %L593
	movei 010,0777765(017)
	move 1,010
	move 2,4(2)
	pushj 17,dsh_s6_from_counted
	move 1,010
	move 2,[POINT 9,%LLC0,8]
	pushj 17,dsh_s6_eq_text
	movei 4,0
	jumpn 1,%L593
	move 1,011
	move 2,010
	pushj 17,dsh_alias_find
	move 010,1
	movei 4,0
	cain 1,010
	jrst %L593
	add 011,1
	move 011,0100(011)
	addi 011,014
	move 1,012
	movei 2,0
	pushj 17,dsh_argv_erase
	skipg 3(012)
	jrst %L657
	move 3,013
	move 010,3(012)
%L625:
	move 4,3(3)
	move 6,2(3)
	movem 6,(3)
	movem 4,1(3)
	addi 3,2
	sojn 010,%L625	; decrement_and_branch_until_zero
%L657:
	setzb 015,010
	caml 010,(011)
	jrst %L659
	move 014,013
%L653:
	movei 016,0777765(017)
	move 1,016
	pushj 17,dsh_s6_clear
	caml 015,(011)
	jrst %L632
%L638:
	move 2,015
	addi 015,1
	move 1,011
	pushj 17,dsh_s6_get
	move 2,1
	cain 1,040
	jrst %L632
	move 1,016
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L593
	camge 015,(011)
	jrst %L638
%L632:
	skipn 0777765(017)
	jrst %L626
	move 1,012
	move 2,010
	movei 3,0777765(017)
	pushj 17,dsh_argv_insert
	seto 4,
	jumpn 1,%L593
	move 2,3(012)
	subi 2,1
	camg 2,010
	jrst %L662
	move 1,2
	lsh 1,1
	add 1,013
%L650:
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
	jrst %L650
%L662:
	move 1,014
	addi 014,2
	addi 010,1
	pushj 17,dsh_mask_clear
%L626:
	camge 015,(011)
	jrst %L653
%L659:
	skipe 4,010
	movei 4,1
	subi 4,1
%L593:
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
	jrst %L674
%L672:
	move 1,010
	move 2,011
	pushj 17,dsh_record_get
	cain 1,052
	jrst %L671
	caie 1,077
	jrst %L668
%L671:
	move 1,012
	move 2,011
	pushj 17,dsh_mask_test
	movei 4,1
	jumpe 1,%L665
%L668:
	addi 011,1
	hrrz 4,(010)
	move 3,011
	tlc 3,0400000
	tlc 4,0400000
	camge 3,4
	jrst %L672
%L674:
	movei 4,0
%L665:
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
	jrst %L676
	movei 4,(010)
	hrl 4,2
	blt 4,013(010)
%L676:
	skipn 4,(1)
	jrst %L678
	caie 4,1
	jrst %L679
	movei 2,0
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L678
%L679:
	move 1,010
	movei 2,057
	pushj 17,dsh_s6_append
	jumpn 1,%L680
%L678:
	move 1,010
	move 2,011
	pop 017,011
	pop 017,010
	jrst dsh_s6_append_s6
%L680:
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
%L684:
	jrst %L685
%L689:
	addi 011,1
%L685:
	caml 011,(012)
	jrst %L752
	move 1,012
	move 2,011
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L689
	camge 011,(012)
	jrst %L690
%L752:
	skipn 0777660(017)
	jrst %L691
	movei 010,0777752(017)
	move 1,014
	move 2,010
	movei 3,022
	pushj 17,dsh_s6_pack
	jumpn 1,%L758
	move 1,010
	movei 2,0777743(017)
	pushj 17,dsys_stat
	jumpn 1,%L758
%L691:
	move 1,0777657(017)
	move 6,0777656(017)
	move 2,(6)
	move 3,014
	pushj 17,dsh_argv_insert
	seto 4,
	jumpn 1,%L681
	move 6,0777656(017)
	aos (6)
	jrst %L758
%L690:
	move 016,011
	movei 010,0
	caml 011,(012)
	jrst %L699
%L704:
	move 1,012
	move 2,011
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L699
	cain 1,052
	jrst %L703
	caie 1,077
	jrst %L702
%L703:
	move 1,0777774(017)
	move 2,011
	pushj 17,dsh_mask_test
	jumpn 1,%L702
	movei 010,1
%L702:
	addi 011,1
	camge 011,(012)
	jrst %L704
%L699:
	jumpn 010,%L705
	skipn 4,0777721(017)
	jrst %L706
	caie 4,1
	jrst %L707
	movei 1,0777721(017)
	movei 2,0
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L706
%L707:
	movei 1,0777721(017)
	movei 2,057
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L681
%L706:
	move 010,016
	caml 016,011
	jrst %L685
%L717:
	move 1,012
	move 2,010
	pushj 17,dsh_s6_get
	move 2,1
	movei 1,0777721(017)
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L681
	addi 010,1
	camge 010,011
	jrst %L717
	jrst %L685
%L705:
	skipe (014)
	jrst %L718
	movei 6,1
	movem 6,0777752(017)
	movsi 6,0160000
	movem 6,0777753(017)
	jrst %L719
%L718:
	move 1,014
	movei 2,0777752(017)
	movei 3,022
	pushj 17,dsh_s6_pack
	movei 4,0
	jumpn 1,%L681
%L719:
	movei 6,0777752(017)
	movem 6,0777775(017)
	move 1,6
	movei 2,0
	pushj 17,dsys_open
	move 013,1
	movei 4,0
	jumpl 1,%L681
%L724:
	move 1,013
	movei 2,0777735(017)
	pushj 17,dsys_dirread
	jumple 1,%L725
	move 4,0777735(017)
	cail 4,0
	cail 4,031
	jrst %L724
	movem 4,0777752(017)
	movei 010,0
%L734:
	movei 3,0777671(017)
	add 3,010
	move 4,045(3)
	movem 4,062(3)
	addi 010,1
	caig 010,3
	jrst %L734
	movei 010,0777705(017)
	move 1,010
	move 2,0777775(017)
	pushj 17,dsh_s6_from_counted
	jumpn 1,%L724
	movem 011,(017)
	move 1,010
	move 2,012
	move 3,0777774(017)
	move 4,016
	pushj 17,dsh_wild_match
	jumpe 1,%L724
	movei 015,0777671(017)
	move 1,015
	move 2,014
	move 3,010
	pushj 17,dsh_path_join
	jumpn 1,%L743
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
	jumpe 1,%L724
%L743:
	move 1,013
	pushj 17,dsys_close
	seto 4,
	jrst %L681
%L725:
	move 1,013
	pushj 17,dsys_close
%L758:
	movei 4,0
%L681:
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
	jrst %L798
	move 012,2
	move 015,2
%L796:
	move 4,011
	add 4,0777772(017)
	move 1,4(4)
	move 2,012
	pushj 17,dsh_has_wild
	jumpn 1,%L764
	aos 0777772(017)
	jrst %L762
%L764:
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
	jrst %L775
	move 1,016
	movei 2,0
	pushj 17,dsh_s6_get
	caie 1,057
	jrst %L775
	move 1,013
	movei 2,057
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L759
	movei 6,1
	movem 6,0777775(017)
%L775:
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
	jumpn 1,%L759
	move 2,(010)
	came 2,014
	jrst %L762
	move 1,011
	move 3,016
	pushj 17,dsh_argv_insert
	seto 4,
	jumpn 1,%L759
	aos (010)
%L762:
	addi 015,2
	addi 012,2
	aos 6,0777773(017)
	camge 6,0777774(017)
	jrst %L796
%L798:
	movei 4,0
%L759:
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
	jumpl 1,%L800
	movei 2,0
	pushj 17,dsys_dup2
	move 1,011
	pushj 17,dsys_close
%L800:
	jumpl 010,%L799
	move 1,010
	movei 2,1
	pushj 17,dsys_dup2
	move 1,010
	pop 017,011
	pop 017,010
	jrst dsys_close
%L799:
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
	jumpe 1,%L803
	movei 1,0
	pushj 17,dsys_dup
	movem 1,(011)
	jumpl 1,%L806
	move 1,012
	movei 2,0
	pushj 17,dsys_dup2
	jumpl 1,%L806
%L803:
	cain 013,1
	jrst %L807
	movei 1,1
	pushj 17,dsys_dup
	movem 1,(010)
	jumpl 1,%L806
	move 1,013
	movei 2,1
	pushj 17,dsys_dup2
	jumpl 1,%L806
%L807:
	movei 1,0
	jrst %L802
%L806:
	move 1,(011)
	move 2,(010)
	pushj 17,dsh_builtin_fds_restore
	setom (010)
	setom (011)
	seto 1,
%L802:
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
	jrst %L818
	addi 1,1
%L816:
	move 7,(1)
	movem 7,dsh_transient_v43(6)
	addi 1,1
	aos 4,6
	tlc 4,0400000
	camg 4,2
	jrst %L816
%L818:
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
	jrst %L820
	move 1,2
	pushj 17,dsh_record_path
	movei 1,dsh_transient_v43
	movei 2,0
	pushj 17,dsys_open
	move 011,1
	seto 1,
	jumpl 011,%L819
	move 1,010
	pushj 17,dsh_record_words
	add 010,1
%L820:
	trnn 013,2
	jrst %L826
	move 1,010
	pushj 17,dsh_record_path
	movei 2,015
	trnn 013,4
	movei 2,031
	movei 1,dsh_transient_v43
	pushj 17,dsys_open
	move 012,1
	jumpge 1,%L826
	camn 011,014
	jrst %L833
	move 1,011
	pushj 17,dsys_close
%L833:
	seto 1,
	jrst %L819
%L826:
	movem 011,@0777772(017)
	movem 012,@0777771(017)
	movei 1,0
%L819:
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
	jrst %L835
	came 4,2
	pushj 17,dsys_close
%L835:
	trnn 010,2
	jrst %L834
	camn 012,011
	jrst %L834
	move 1,012
	pushj 17,dsys_close
%L834:
	pop 017,012
	pop 017,011
	pop 017,010
	popj 17,

path%2:
	.long	16
	.long	16976919845
	.long	48579971427
	.long	16723640320
	.space	32
	.data
	.align	2
identity%3:
	.long	3
	.long	39520829440
	.align	2
capture%4:
	.long	2
	.long	14814281728
	.align	2
wire%5:
	.long	7
	.long	14659673494
	.long	19327352832
	.text
dsh_launch_worker:
	add 017,[010,,010]
	movei 6,identity%3
	movem 6,0777771(017)
	movei 7,wire%5
	movem 7,0777772(017)
	jumpe 2,%L843
	movei 6,capture%4
	movem 6,0777772(017)
	movem 2,0777773(017)
	movei 6,3
	jrst %L844
%L843:
	movei 6,2
%L844:
	movem 3,(017)
	movem 4,0777777(017)
	movei 7,1
	movem 7,0777776(017)
	setzm 0777775(017)
	move 7,0777767(017)
	movem 7,0777774(017)
	movei 2,path%2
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
	jrst %L883
	move 4,(2)
	lsh 4,-027
	jumpn 4,%L883
	movei 011,0777762(017)
	move 1,2
	move 2,011
	pushj 17,dsh_record_copy
	move 010,(010)
	hrrzm 010,0777762(017)
	pushj 17,dsys_pipe
	movei 3,2
	camn 1,[-1]
	jrst %L846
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
	jumpe 011,%L854
	move 1,012
	pushj 17,dsys_close
	move 3,011
	jrst %L846
%L854:
	move 1,013
	pushj 17,dsh_s6_clear
	setzb 010,011
	movei 014,0777737(017)
	move 1,014
	move 2,012
	pushj 17,u_text_open_fd
	jrst %L857
%L876:
	jumpn 010,%L857
	jumpe 011,%L866
%L870:
	move 1,013
	movei 2,040
	pushj 17,dsh_s6_append
	jumpe 1,%L869
	movei 010,1
%L869:
	soje 011,%L866	; decrement_and_branch_until_zero
	jumpe 010,%L870
	jrst %L871
%L866:
	jumpn 010,%L871
	move 1,013
	move 2,012
	pushj 17,dsh_s6_append_record
	jumpe 1,%L871
	movei 010,1
%L871:
	addi 011,1
%L857:
	movei 012,0777762(017)
	move 1,014
	move 2,012
	movei 3,014
	pushj 17,u_text_gets6
	jumpge 1,%L876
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
	jrst %L883
	jumpn 010,%L883
	movei 3,0777777(017)
	ldb 4,[POINT 2,(3),17]
	caie 4,1
	jrst %L883
	hrrz 4,(3)
	movei 3,0
	jumpe 4,%L846
%L883:
	movei 3,2
%L846:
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
	jrst %L885
	movei 011,0
	caml 011,013
	jrst %L925
%L916:
	trnn 012,010
	jrst %L892
	move 4,012
	lsh 4,-010
	andi 4,037
	came 011,4
	jrst %L892
	move 1,015
	move 2,010
	movei 3,0777765(017)
	pushj 17,dsh_capture_subst
	jumpn 1,%L927
	movei 1,0777705(017)
	move 4,011
	lsh 4,1
	add 1,4
	pushj 17,dsh_mask_clear
	jrst %L900
%L892:
	movei 4,0777705(017)
	move 3,011
	lsh 3,1
	add 4,3
	move 1,015
	move 2,010
	movei 3,0777765(017)
	pushj 17,dsh_expand_record
	jumpn 1,%L927
%L900:
	move 1,010
	pushj 17,dsh_record_words
	add 010,1
	move 1,014
	move 2,3(014)
	movei 3,0777765(017)
	pushj 17,dsh_argv_insert
	seto 4,
	jumpn 1,%L885
	addi 011,1
	camge 011,013
	jrst %L916
%L925:
	movem 010,(016)
	movei 010,0777705(017)
	move 1,015
	move 2,014
	move 3,010
	pushj 17,dsh_alias_expand
	seto 4,
	jumpn 1,%L885
	jrst %L917
%L927:
	seto 4,
	jrst %L885
%L917:
	move 1,014
	move 2,010
	pushj 17,dsh_glob_argv
	move 4,1
%L885:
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
	jumpn 4,%L929
	movei 010,0777751(017)
	movei 011,0777765(017)
	move 3,010
	move 4,011
	pushj 17,dsh_split_assignment
	movei 6,2
	jumpn 1,%L929
	move 1,012
	move 2,010
	move 3,011
	movei 4,0
	pushj 17,dsh_var_set
	skipe 6,1
	movei 6,1
%L929:
	move 1,6
	move 010,0777746(017)
	move 011,0777747(017)
	move 012,0777750(017)
	sub 017,[033,,033]
	popj 17,

%LLC1:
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
	jumpn 4,%L945
	movei 1,0176
	jumpn 011,%L992
	movei 1,0
	jrst %L992
%L945:
	movei 013,0777753(017)
	move 1,013
	move 6,0777742(017)
	move 2,(6)
	pushj 17,dsh_s6_from_counted
	movei 4,2
	jumpn 1,%L944
	move 1,013
	pushj 17,dsh_find_function
	move 2,1
	jumpe 1,%L953
	movei 4,0176
	jumpn 011,%L944
	movem 013,(017)
	move 1,014
	move 3,012
	move 4,0777742(017)
	pushj 17,dsh_exec_function
	jrst %L992
%L953:
	caie 012,1
	jrst %L957
	move 1,013
	pushj 17,dsh_find_equal
	move 3,1
	jumple 1,%L957
	move 1,014
	move 2,013
	move 4,011
	pushj 17,dsh_exec_assignment
%L992:
	move 4,1
	jrst %L944
%L957:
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
	jumpn 1,%L944
	move 1,013
	pushj 17,dsh_builtin_id
	move 010,1
	jumpe 011,%L967
	movei 011,0176
	came 1,[-1]
	jrst %L972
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
	jrst %L991
%L967:
	move 1,(015)
	move 2,(016)
	movei 3,0777771(017)
	movei 4,0777772(017)
	pushj 17,dsh_builtin_fds
	movei 011,2
	jumpn 1,%L976
	seto 011,
	camn 010,[-1]
	jrst %L978
	cail 010,010
	cail 010,012
	jrst %L979
	move 1,014
	move 2,012
	move 3,0777742(017)
	pushj 17,dsh_builtin_source
	jrst %L990
%L979:
	move 1,014
	move 2,012
	move 3,0777742(017)
	move 4,010
	pushj 17,dsh_builtin_counted
%L990:
	move 011,1
%L978:
	movei 4,0777771(017)
	move 1,(4)
	movei 4,0777772(017)
	move 2,(4)
	pushj 17,dsh_builtin_fds_restore
%L976:
	jumpge 011,%L972
	move 015,(015)
	movem 015,(017)
	move 016,(016)
	movem 016,0777777(017)
	move 1,014
	move 2,012
	move 3,0777742(017)
	move 4,013
	pushj 17,dsh_run_external
%L991:
	move 011,1
%L972:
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
	jrst %L984
	movei 1,2
	move 2,[POINT 9,%LLC1,8]
	pushj 17,u_puts
	movei 1,2
	movei 2,0777753(017)
	pushj 17,dsh_s6_put
	movei 1,2
	pushj 17,u_crlf
%L984:
	move 4,011
%L944:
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
	jumpn 1,%L998
	move 4,011
	addi 4,034
	move 1,0777705(017)
	camn 1,4
	jrst %L999
	move 2,0777706(017)
	pushj 17,dsh_heap_trim
%L999:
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
%L998:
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
%L1027:
	move 3,(4)
	addi 4,1
	jumpe 3,%L1024
	move 3,(3)
	camn 3,014
	jrst %L1023
%L1024:
	addi 012,1
	cail 012,0
	cail 012,4
	trna
	jrst %L1027
%L1023:
	caie 012,4
	jrst %L1035
	movei 012,0
	move 3,010
	addi 3,0110
%L1034:
	move 4,(3)
	addi 3,1
	jumpe 4,%L1028
	addi 012,1
	cail 012,0
	cail 012,4
	trna
	jrst %L1034
%L1028:
	seto 4,
	cain 012,4
	jrst %L1021
%L1035:
	move 011,010
	add 011,012
	move 1,0110(011)
	skipe 013,1
	movei 013,1
	jumpn 013,%L1048
	movei 1,020
	pushj 17,dsh_heap_alloc
	movem 1,0110(011)
	seto 4,
	jumpe 1,%L1021
	jrst %L1039
%L1048:
	pushj 17,dsh_job_serial
	jrst %L1040
%L1039:
	aos 0145(010)
	hrrz 1,0145(010)
%L1040:
	jumpn 1,%L1042
	aos 0145(010)
	hrrz 1,0145(010)
%L1042:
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
	jrst %L1043
	move 1,0110(011)
	addi 1,4
	move 2,0777764(017)
	pushj 17,dsh_s6_copy
	jrst %L1045
%L1043:
	jumpn 013,%L1045
	move 1,0110(011)
	addi 1,4
	pushj 17,dsh_s6_clear
%L1045:
	move 4,012
%L1021:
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
	jumpe 4,%L1063
%L1061:
	move 1,012
	iori 1,0400
	movei 2,0777774(017)
	movei 3,0
	pushj 17,dsys_wait
	movei 4,2
	jumpl 1,%L1051
	movei 3,0777774(017)
	ldb 4,[POINT 2,(3),17]
	caie 4,1
	jrst %L1057
	subi 010,1
	came 1,013
	jrst %L1052
	hrrz 011,(3)
	jrst %L1052
%L1057:
	caie 4,2
	jrst %L1052
	skipn 0777764(017)
	jrst %L1060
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
	jumpl 1,%L1051
%L1060:
	movei 4,1
	jrst %L1051
%L1052:
	jumpn 010,%L1061
%L1063:
	move 4,011
%L1051:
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
	jrst %L1064
	seto 015,
	setzm (017)
	setzm 0777776(017)
	caie 2,2
	jrst %L1066
	move 1,3
	movei 2,0
	pushj 17,dsh_record_get
	caie 1,045
	jrst %L1067
	move 1,010
	movei 2,1
	movei 3,0777776(017)
	pushj 17,dsh_parse_uint
	jumpn 1,%L1069
	movei 3,0777776(017)
	skipn 4,(3)
	jrst %L1069
	cail 4,0
	cail 4,5
	trna
	jrst %L1068
%L1069:
	hrroi 4,0777776
	jrst %L1064
%L1068:
	move 015,(3)
	soja 015,%L1066
%L1067:
	move 1,010
	movei 2,0
	movei 3,0777776(017)
	pushj 17,dsh_parse_uint
	hrroi 4,0777776
	jumpn 1,%L1064
	jrst %L1072
%L1092:
	move 4,012
	jrst %L1064
%L1072:
	movei 6,1
	movem 6,(017)
%L1066:
	seto 013,
	setzb 016,012
	addi 011,0110
%L1089:
	move 010,(011)
	addi 011,1
	jumpe 010,%L1076
	jumpl 015,%L1080
	came 012,015
	jrst %L1076
%L1080:
	skipn (017)
	jrst %L1078
	movei 4,0777776(017)
	move 6,(010)
	came 6,(4)
	jrst %L1076
%L1078:
	move 1,010
	pushj 17,dsh_job_state
	skipe 0777765(017)
	jrst %L1084
	cain 1,2
	jrst %L1076
%L1084:
	skipn 0777777(017)
	jrst %L1082
	caie 1,1
	jrst %L1076
%L1082:
	cain 014,2
	jrst %L1092
	move 1,010
	pushj 17,dsh_job_serial
	jumpl 013,%L1088
	move 3,1
	tlc 3,0400000
	move 4,016
	tlc 4,0400000
	camg 3,4
	jrst %L1076
%L1088:
	move 013,012
	move 016,1
%L1076:
	addi 012,1
	caig 012,3
	jrst %L1089
	move 4,013
%L1064:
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
	jrst %L1093
%L1095:
	move 1,(010)
	iori 1,0400
	movei 2,(017)
	movei 3,1
	pushj 17,dsys_wait
	jumple 1,%L1093
	movei 3,(017)
	ldb 4,[POINT 2,(3),17]
	caie 4,1
	jrst %L1101
	skipe 2(010)
	sos 2(010)
	came 1,1(010)
	jrst %L1103
	hrrz 2,(3)
	move 1,010
	pushj 17,dsh_job_set_status
%L1103:
	skipe 2(010)
	jrst %L1095
	move 1,010
	movei 2,2
	pushj 17,dsh_job_set_state
	jrst %L1093
%L1101:
	caie 4,2
	jrst %L1106
	move 1,010
	movei 2,1
	jrst %L1109
%L1106:
	caie 4,3
	jrst %L1095
	move 1,010
	movei 2,0
%L1109:
	pushj 17,dsh_job_set_state
	jrst %L1095
%L1093:
	move 010,0777777(017)
	sub 017,[2,,2]
	popj 17,

%LLC4:
	.word	0123124117120
	.word	0120105104000
%LLC2:
	.word	0104117116105
	.word	0
%LLC3:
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
	jrst %L1110
	movei 011,0
%L1116:
	move 1,013
	move 2,011
	pushj 17,dsh_job_poll_one
	addi 011,1
	cail 011,0
	cail 011,4
	trna
	jrst %L1116
	movei 011,0
	move 010,013
%L1161:
	skipn 1,0110(010)
	jrst %L1119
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
	move 2,[POINT 9,%LLC4,8]
	cain 012,1
	jrst %L1140
	move 2,[POINT 9,%LLC2,8]
	caie 012,2
	move 2,[POINT 9,%LLC3,8]
%L1140:
	movei 1,1
	pushj 17,u_puts
	caie 012,2
	jrst %L1152
	movei 1,1
	movei 2,040
	pushj 17,u_putc
	move 1,0110(010)
	pushj 17,dsh_job_status
	move 2,1
	movei 1,1
	pushj 17,u_put_uint
%L1152:
	move 4,0110(010)
	skipn 4(4)
	jrst %L1155
	movei 1,1
	movei 2,040
	pushj 17,u_putc
	move 2,0110(010)
	addi 2,4
	movei 1,1
	pushj 17,dsh_s6_put
%L1155:
	movei 1,1
	pushj 17,u_crlf
	caie 012,2
	jrst %L1119
	move 1,013
	move 2,011
	pushj 17,dsh_job_release
%L1119:
	addi 010,1
	addi 011,1
	cail 011,0
	cail 011,4
	trna
	jrst %L1161
	movei 1,0
%L1110:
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
	jrst %L1166
	pushj 17,dsh_job_poll_one
	move 1,010
	pushj 17,dsh_job_state
	caie 1,2
	jrst %L1168
	move 1,010
	pushj 17,dsh_job_status
	move 013,1
	jrst %L1191
%L1168:
	jumpe 012,%L1173
	skipn 0136(011)
	jrst %L1173
	move 1,010
	pushj 17,dsh_job_tty_mode
	move 3,1
	cain 1,017
	movei 3,7
	move 1,011
	move 2,(010)
	pushj 17,dsh_tty_give
%L1173:
	move 1,010
	pushj 17,dsh_job_state
	caie 1,1
	jrst %L1177
	movei 3,1
	jumpe 012,%L1166
%L1177:
	move 1,010
	pushj 17,dsh_job_state
	caie 1,1
	jrst %L1180
	move 2,(010)
	andi 2,0377
	iori 2,02000
	movei 1,7
	pushj 17,dsys_procctl
	jumpge 1,%L1183
	jumpe 012,%L1184
	skipn 0136(011)
	jrst %L1184
	move 1,011
	pushj 17,dsh_tty_take
%L1184:
	movei 3,1
	jrst %L1166
%L1183:
	move 1,010
	movei 2,0
	pushj 17,dsh_job_set_state
%L1180:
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
	jumpe 012,%L1186
	skipn 0136(011)
	jrst %L1186
	pushj 17,dsh_tty_mode
	move 012,1
	cain 1,017
	jrst %L1187
	move 1,010
	pushj 17,dsh_job_state
	caie 1,1
	jrst %L1187
	move 1,010
	move 2,012
	pushj 17,dsh_job_set_tty
%L1187:
	move 1,011
	pushj 17,dsh_tty_take
%L1186:
	caie 013,1
	jrst %L1191
	move 1,010
	pushj 17,dsh_job_state
	cain 1,1
	jrst %L1190
%L1191:
	move 1,011
	move 2,014
	pushj 17,dsh_job_release
%L1190:
	move 3,013
%L1166:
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
	jrst %L1194
	caie 010,014
	jrst %L1196
	caie 2,1
	jrst %L1196
	setzb 1,012
	move 010,011
	addi 010,0110
%L1202:
	move 4,(010)
	addi 010,1
	jumpe 4,%L1199
	move 1,011
	move 2,012
	movei 3,0
	pushj 17,dsh_wait_job_slot
%L1199:
	addi 012,1
	move 4,1
	cail 012,0
	cail 012,4
	jrst %L1194
	jrst %L1202
%L1196:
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
	jrst %L1194
	movei 4,1
	jumpl 1,%L1194
	cain 010,016
	jrst %L1205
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
%L1205:
	add 011,1
	move 010,0110(011)
	move 2,(010)
	andi 2,0377
	iori 2,02000
	movei 1,7
	pushj 17,dsys_procctl
	movei 4,1
	jumpl 1,%L1194
	move 1,010
	movei 2,0
	pushj 17,dsh_job_set_state
	movei 4,0
%L1194:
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
	jrst %L1210
	movei 2,0
	pushj 17,pf62_child
	move 2,011
	move 3,010
	pushj 17,dsh_pipeline_collect
	jumpn 1,%L1215
	move 1,012
	movei 2,1
	pushj 17,pf62_child
	move 2,011
	move 3,010
	pushj 17,dsh_pipeline_collect
	movei 4,0
	jumpe 1,%L1209
	jrst %L1215
%L1210:
	caie 4,1
	jrst %L1215
	move 4,(3)
	cail 4,0
	cail 4,010
	trna
	jrst %L1214
%L1215:
	seto 4,
	jrst %L1209
%L1214:
	add 011,4
	movem 1,(011)
	aos (3)
	movei 4,0
%L1209:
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
	jrst %L1217
	skipl 6,(010)
	cail 6,0100
	jrst %L1217
%L1233:
	jumpe 013,%L1223
	move 1,010
	movei 2,040
	pushj 17,dsh_s6_append
	jumpn 1,%L1217
	move 1,010
	movei 2,041
	pushj 17,dsh_s6_append
	jumpn 1,%L1217
	move 1,010
	movei 2,040
	pushj 17,dsh_s6_append
	jumpn 1,%L1217
%L1223:
	move 2,(011)
	addi 011,1
	ldb 4,[POINT 10,(2),30]
	addi 2,1
	sub 2,4
	move 1,010
	pushj 17,dsh_s6_append_record
	jumpn 1,%L1217
	aos 4,013
	tlc 4,0400000
	caml 4,012
	jrst %L1217
	skipl 6,(010)
	cail 6,0100
	trna
	jrst %L1233
%L1217:
	movei 0,010
	hrli 0,0777775(017)
	blt 0,013
	sub 017,[4,,4]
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

%LLC5:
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
	jumpge 1,%L1237
	movei 1,2
	move 2,[POINT 9,%LLC5,8]
	pushj 17,u_puts
	movei 1,2
	pushj 17,u_crlf
	move 1,011
	move 2,012
	move 3,013
	move 4,014
	pushj 17,dsh_cancel_group
	movei 1,2
	jrst %L1236
%L1237:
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
%L1236:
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
	jrst %L1243
	caie 3,017
	jrst %L1242
%L1243:
	lsh 4,-031
	trnn 4,1
	subi 1,1
%L1242:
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
	jrst %L1244
	subi 011,1
	sos 4,1
	tlc 4,0400000
	camg 4,010
	jrst %L1252
%L1250:
	ldb 4,[POINT 10,(011),30]
	sub 011,4
	sos 4,1
	tlc 4,0400000
	camle 4,010
	jrst %L1250
%L1252:
	move 3,011
%L1244:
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
	jumpe 2,%L1297
	skipn (4)
	jrst %L1297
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
	jrst %L1297
	skipn 1,shape(015)
	jrst %L1297
	move 4,014
	lsh 4,-042
	jumpn 4,%L1297
	move 4,014
	lsh 4,-5
	andi 4,01777
	came 4,2
	jrst %L1297
	caile 012,030
	jrst %L1297
	movei 7,017
	came 015,7
	tdza 3,3
	movei 3,1
	skipe 4,6
	movei 4,1
	came 3,4
	jrst %L1297
	trnn 1,4
	jrst %L1259
	jumpn 012,%L1260
	jrst %L1297
%L1259:
	jumpn 012,%L1297
%L1260:
	trnn 1,010
	jrst %L1257
	caie 012,1
	jrst %L1297
%L1257:
	caie 015,1
	jrst %L1261
	move 4,013
	andi 4,6
	cain 4,4
	jrst %L1297
	trnn 013,010
	jrst %L1264
	move 4,013
	ash 4,-4
	caml 4,012
	jrst %L1297
	jrst %L1262
%L1264:
	move 4,013
	ash 4,-4
	jumpn 4,%L1297
%L1262:
	move 4,013
	andi 4,1
	add 012,4
	move 4,013
	lsh 4,-1
	andi 4,1
	add 012,4
	jrst %L1266
%L1261:
	cain 015,7
	jrst %L1270
	caie 015,017
	jrst %L1268
%L1270:
	cail 013,0
	cail 013,2
	jrst %L1297
	jrst %L1266
%L1268:
	jumpn 013,%L1297
%L1266:
	move 010,2
	subi 010,1
	move 1,014
	pushj 17,children
	move 011,1
	jumpe 1,%L1304
%L1286:
	subi 011,1
	jumpe 010,%L1297
	move 4,0777777(017)
	add 4,010
	ldb 2,[POINT 10,(4),30]
	jumpe 2,%L1297
	camle 2,010
	jrst %L1297
	sub 010,2
	move 1,0777775(017)
	add 1,010
	movei 3,0
	cain 015,016
	jrst %L1285
	caie 015,017
	jrst %L1284
	cain 011,1
%L1285:
	movei 3,1
%L1284:
	move 6,0777764(017)
	movem 6,(017)
	move 4,016
	pushj 17,check
	seto 2,
	jumpn 1,%L1253
	jumpn 011,%L1286
%L1304:
	move 3,014
	lsh 3,-017
	andi 3,037
	move 4,0777776(017)
	sub 4,(016)
	addi 4,1
	seto 2,
	came 3,4
	jrst %L1253
	move 011,0777775(017)
	movei 014,0
	caml 014,012
	jrst %L1306
%L1300:
	jumpe 010,%L1297
	move 7,0777764(017)
	skipn (7)
	jrst %L1297
	move 6,0777764(017)
	sos (6)
	hrrz 4,(011)
	cail 4,0
	cail 4,0101
	jrst %L1297
	move 3,(011)
	ldb 4,[POINT 4,3,17]
	caie 4,1
	jrst %L1297
	lsh 3,-027
	cail 3,0
	cail 3,020
	jrst %L1297
	caie 015,1
	jrst %L1296
	trnn 013,010
	jrst %L1296
	move 4,013
	ash 4,-4
	came 014,4
	jrst %L1296
	move 4,(011)
	and 4,[020000000]
	jumpn 4,%L1297
	jumpe 3,%L1296
%L1297:
	seto 2,
	jrst %L1253
%L1296:
	move 1,011
	pushj 17,dsh_record_words
	camle 1,010
	jrst %L1297
	sub 010,1
	add 011,1
	addi 014,1
	camge 014,012
	jrst %L1300
%L1306:
	skipe 010
	tdza 4,4
	movei 4,1
	move 2,4
	subi 2,1
%L1253:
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
	jumpe 1,%L1312
	jumpe 2,%L1312
	cail 2,0
	cail 2,01021
	trna
	jrst %L1311
%L1312:
	seto 1,
	jrst %L1310
%L1311:
	movei 4,0777776(017)
	movem 4,(017)
	movei 3,0
	movei 4,0777777(017)
	pushj 17,check
%L1310:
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
	jrst %L1323
%L1321:
	move 1,010
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,011
	pushj 17,ir60_run_records
	skipe 0140(011)
	jrst %L1315
	move 1,010
	movei 2,1
	pushj 17,pf62_child
	move 010,1
	move 4,(1)
	andi 4,037
	cain 4,2
	jrst %L1321
%L1323:
	ldb 4,[POINT 5,(010),20]
	movem 4,dsh_nodes_active
	move 1,011
	move 2,010
	pushj 17,dsh_exec_node
	setzm dsh_nodes_active
%L1315:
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
	jumpe 3,%L1335
%L1333:
	jumpe 013,%L1328
	move 1,012
	move 2,011
	move 3,010
	pushj 17,dsys_write_words
	jrst %L1329
%L1328:
	move 1,012
	move 2,011
	move 3,010
	pushj 17,dsys_read_words
%L1329:
	jumple 1,%L1331
	move 3,1
	tlc 3,0400000
	move 4,010
	tlc 4,0400000
	camg 3,4
	jrst %L1330
%L1331:
	seto 1,
	jrst %L1324
%L1330:
	add 011,1
	sub 010,1
	jumpn 010,%L1333
%L1335:
	movei 1,0
%L1324:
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
	jumpn 1,%L1338
	movei 4,0777777(017)
	skipn 010,(4)
	jrst %L1338
	cail 010,0
	cail 010,01021
	trna
	jrst %L1337
%L1338:
	movei 1,2
	jrst %L1336
%L1337:
	move 1,010
	pushj 17,dsh_heap_alloc
	move 011,1
	movei 1,2
	jumpe 011,%L1336
	movei 1,0
	move 2,011
	move 3,010
	movei 4,0
	pushj 17,ir59_transfer
	jumpn 1,%L1342
	movei 2,(017)
	movei 3,1
	pushj 17,dsys_read_words
	jumpn 1,%L1342
	move 1,011
	move 2,010
	pushj 17,pf62_validate
	jumpn 1,%L1342
	add 010,011
	subi 010,1
	move 1,012
	move 2,010
	pushj 17,ir60_run_records
	move 013,1
%L1342:
	move 1,011
	pushj 17,dsh_heap_free
	move 1,013
%L1336:
	movei 0,010
	hrli 0,0777773(017)
	blt 0,013
	sub 017,[6,,6]
	popj 17,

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
	pushj 17,dsh_s6_clear
	movei 6,5
	movem 6,0777762(017)
	move 6,[-0353230262200]
	movem 6,0777763(017)
	move 1,010
	movei 2,0
	pushj 17,pf62_child
	move 012,1
	ldb 4,[POINT 10,(1),30]
	movem 4,0777777(017)
	pushj 17,dsys_pipe
	movei 4,2
	camn 1,[-1]
	jrst %L1351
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
	jumpe 011,%L1356
	move 1,013
	pushj 17,dsys_close
	move 4,011
	jrst %L1351
%L1356:
	move 1,013
	movei 2,0777777(017)
	movei 3,1
	movei 4,1
	pushj 17,ir59_transfer
	move 011,1
	jumpn 1,%L1359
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
%L1359:
	move 1,013
	pushj 17,dsys_close
	jumpe 011,%L1364
	move 1,014
	move 2,(015)
	move 3,2
	movei 4,1
	pushj 17,dsh_cancel_group
	movei 4,2
	jrst %L1351
%L1364:
	movem 016,(017)
	move 1,014
	move 2,(015)
	move 3,2
	movei 4,1
	pushj 17,dsh_publish_background
	move 4,1
%L1351:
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
	jumpn 1,%L1369
	movei 6,0777765(017)
	movem 6,0777774(017)
	skipe 2,(6)
	jrst %L1368
%L1369:
	movei 1,0176
	jrst %L1367
%L1368:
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
	jrst %L1423
%L1397:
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
	jrst %L1386
	pushj 17,dsys_pipe
	camn 1,[-1]
	jrst %L1425
	hlrz 016,1
	hrrz 013,1
%L1386:
	move 3,0777770(017)
	caige 3,0
	movei 3,0
	move 6,013
	jumpge 013,%L1389
	movei 6,1
%L1389:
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
	jumpn 1,%L1388
	skipge (010)
	jrst %L1425
	skipge 0777770(017)
	jrst %L1393
	move 1,0777770(017)
	pushj 17,dsys_close
%L1393:
	jumpl 013,%L1394
	move 1,013
	pushj 17,dsys_close
%L1394:
	movem 016,0777770(017)
	jumpn 014,%L1395
	move 015,(010)
	skipe 0777767(017)
	jrst %L1395
	skipn 0137(011)
	jrst %L1395
	skipn 0136(011)
	jrst %L1395
	move 1,011
	move 2,015
	movei 3,7
	pushj 17,dsh_tty_give
%L1395:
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
	jrst %L1397
%L1423:
	skipn 0777767(017)
	jrst %L1398
	move 7,0777772(017)
	movem 7,(017)
	move 1,011
	move 2,015
	move 3,0777771(017)
	movei 4,0777765(017)
	move 4,(4)
	pushj 17,dsh_publish_background
	jrst %L1367
%L1398:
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
	jrst %L1401
	movei 014,0
	move 010,011
%L1415:
	skipn 1,0110(010)
	jrst %L1404
	move 7,(1)
	came 7,015
	jrst %L1404
	addi 1,4
	move 2,0777772(017)
	pushj 17,dsh_s6_copy
	skipn 0137(011)
	jrst %L1401
	skipn 0136(011)
	jrst %L1401
	pushj 17,dsh_tty_mode
	move 2,1
	cain 1,017
	jrst %L1401
	move 1,0110(010)
	pushj 17,dsh_job_set_tty
	jrst %L1401
%L1404:
	addi 010,1
	addi 014,1
	cail 014,0
	cail 014,4
	trna
	jrst %L1415
%L1401:
	skipn 0137(011)
	jrst %L1421
	jrst %L1427
%L1425:
	movei 012,2
%L1388:
	skipge 0777770(017)
	jrst %L1417
	move 1,0777770(017)
	pushj 17,dsys_close
%L1417:
	jumpl 016,%L1418
	move 1,016
	pushj 17,dsys_close
%L1418:
	jumpl 013,%L1419
	move 1,013
	pushj 17,dsys_close
%L1419:
	jumpe 015,%L1420
	move 1,011
	move 2,015
	move 3,0777771(017)
	move 4,014
	pushj 17,dsh_cancel_group
%L1420:
	skipe 0777767(017)
	jrst %L1421
	skipn 0137(011)
	jrst %L1421
	skipn 0136(011)
	jrst %L1421
%L1427:
	move 1,011
	pushj 17,dsh_tty_take
%L1421:
	move 1,012
%L1367:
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
%L1429:
	move 1,011
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,010
	pushj 17,dsh_exec_node
	jumpn 013,%L1437
	jumpn 1,%L1428
	jrst %L1432
%L1437:
	jumpe 1,%L1428
%L1432:
	move 1,011
	movei 2,1
	pushj 17,pf62_child
	move 2,1
	move 1,010
	pushj 17,dsh_exec_node
	move 012,1
	skipe 0140(010)
	jrst %L1428
	skipn 0142(010)
	jrst %L1429
%L1428:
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
	jrst %L1438
%L1462:
	movei 013,0777751(017)
	move 1,012
	move 2,010
	move 3,013
	movei 4,0
	pushj 17,dsh_expand_record
	jumpn 1,%L1446
	move 1,012
	move 2,015
	move 3,013
	movei 4,0
	pushj 17,dsh_var_set
	jumpe 1,%L1445
%L1446:
	movei 1,2
	jrst %L1438
%L1445:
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
	jrst %L1438
	skipe 0142(012)
	jrst %L1438
	addi 014,1
	ldb 4,[POINT 5,(011),15]
	move 3,014
	tlc 3,0400000
	tlc 4,0400000
	camge 3,4
	jrst %L1462
%L1438:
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
	jrst %L1503
	move 1,2
	movei 2,0
	pushj 17,ir58_arg
	move 2,1
	movei 016,0777746(017)
	move 1,014
	move 3,016
	movei 4,0
	pushj 17,dsh_expand_record
	jumpe 1,%L1466
%L1503:
	seto 1,
	jrst %L1465
%L1504:
	move 1,010
	movei 2,0
	pushj 17,pf62_child
	movem 1,(015)
	jrst %L1505
%L1466:
	move 1,010
	movei 2,0
	pushj 17,pf62_child
	move 010,1
	jumpe 1,%L1499
%L1497:
	move 4,(010)
	andi 4,037
	caie 4,017
	jrst %L1503
	ldb 4,[POINT 10,(010),30]
	aos 011,010
	sub 011,4
	subi 010,1
	movei 012,0
	ldb 4,[POINT 5,(010),15]
	cail 4,0
	cail 4,1
	trna
	jrst %L1501
%L1496:
	movei 013,0777762(017)
	move 1,014
	move 2,011
	move 3,013
	movei 4,0777776(017)
	pushj 17,dsh_expand_record
	jumpn 1,%L1503
	move 6,0777762(017)
	movem 6,(017)
	move 1,016
	move 2,013
	movei 3,0777776(017)
	movei 4,0
	pushj 17,dsh_wild_match
	jumpn 1,%L1504
	move 1,011
	pushj 17,dsh_record_words
	add 011,1
	addi 012,1
	ldb 4,[POINT 5,(010),15]
	move 3,012
	tlc 3,0400000
	tlc 4,0400000
	camge 3,4
	jrst %L1496
%L1501:
	move 1,010
	movei 2,1
	pushj 17,pf62_child
	move 010,1
	jumpn 1,%L1497
%L1499:
	setzm (015)
%L1505:
	movei 1,0
%L1465:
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
%L1507:
	movei 3,2
	skipn 2,0777774(017)
	jrst %L1506
	move 4,(2)
	andi 4,037
	jumpl 4,%L1542
	caile 4,020
	jrst %L1542
	jrst @%L1543(4)
%L1543:
	.word	.1512
	.word	.1513
	.word	.1517
	.word	.1517
	.word	.1517
	.word	.1535
	.word	.1525
	.word	.1517
	.word	.1526
	.word	.1528
	.word	.1528
	.word	.1536
	.word	.1541
	.word	.1540
	.word	.1529
	.word	.1542
	.word	.1534
%L1512:
	movei 3,0
	jrst %L1506
%L1513:
	setzm (017)
	setzm 0777777(017)
	setzm 0777776(017)
	setzm 0777775(017)
	move 1,011
	movei 3,0
	movei 4,1
	pushj 17,dsh_exec_simple_node
	jrst %L1544
%L1517:
	move 1,0777774(017)
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,011
	pushj 17,dsh_exec_node
	move 2,1
	skipe 0140(011)
	jrst %L1519
	skipn 0142(011)
	jrst %L1518
%L1519:
	move 3,2
	jrst %L1506
%L1518:
	move 1,0777774(017)
	move 4,(1)
	andi 4,037
	caie 4,3
	jrst %L1520
	move 3,2
	jumpn 2,%L1506
%L1520:
	move 4,(1)
	andi 4,037
	caie 4,4
	jrst %L1521
	movei 3,0
	jumpe 2,%L1506
%L1521:
	move 4,(1)
	andi 4,037
	caie 4,7
	jrst %L1522
	jumpe 2,%L1522
	movei 2,2
	pushj 17,pf62_child
	movem 1,0777774(017)
	movei 3,0
	jumpe 1,%L1506
	jrst %L1507
%L1522:
	move 1,0777774(017)
	movei 2,1
	pushj 17,pf62_child
	movem 1,0777774(017)
	jrst %L1507
%L1525:
	move 1,0777774(017)
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,011
	pushj 17,dsh_exec_node
	skipe 1
	tdza 3,3
	movei 3,1
	jrst %L1506
%L1526:
	move 1,011
	move 2,0777774(017)
	pushj 17,dsh_exec_for
	jrst %L1544
%L1528:
	move 3,(2)
	andi 3,037
	movei 6,012
	came 3,6
	tdza 3,3
	movei 3,1
	move 1,011
	pushj 17,dsh_exec_loop
	jrst %L1544
%L1529:
	move 1,011
	move 2,0777774(017)
	movei 3,0777774(017)
	pushj 17,dsh_case_select
	movei 3,2
	jumpn 1,%L1506
	movei 3,0
	movei 4,0777774(017)
	skipn (4)
	jrst %L1506
	jrst %L1507
%L1534:
	movei 010,0777774(017)
	move 1,(010)
	movei 2,0
	pushj 17,pf62_child
	movem 1,(010)
	jrst %L1507
%L1535:
	move 1,011
	movei 4,0777774(017)
	move 2,(4)
	movei 3,0
	jrst %L1545
%L1536:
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
	jrst %L1538
	caie 4,1
	jrst %L1537
%L1538:
	move 1,011
	move 2,3
	movei 3,1
%L1545:
	pushj 17,dsh_exec_pipeline
	jrst %L1544
%L1537:
	caie 4,020
	jrst %L1541
	move 1,011
	pushj 17,dsh_exec_background_group
	jrst %L1544
%L1540:
	move 1,011
	movei 4,0777774(017)
	move 2,(4)
	pushj 17,dsh_define_function
%L1544:
	move 3,1
	jrst %L1506
%L1541:
	movei 3,0176
	jrst %L1506
%L1542:
	movei 3,2
%L1506:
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
	jrst %L1559
%L1557:
	move 1,011
	pushj 17,dsh_record_kw
	move 012,1
	move 1,011
	pushj 17,dsh_record_words
	add 011,1
	cail 012,1
	cail 012,010
	jrst %L1553
	aoja 010,%L1550
%L1553:
	cail 012,010
	cail 012,014
	jrst %L1550
	hrroi 1,0777772
	sojl 010,%L1547	; decrement_and_branch_until_zero
%L1550:
	addi 013,1
	camge 013,014
	jrst %L1557
%L1559:
	movem 010,3(015)
	movei 1,0
%L1547:
	movei 0,010
	hrli 0,0777773(017)
	blt 0,015
	sub 017,[6,,6]
	popj 17,

	.globl	dsh_script_init
dsh_script_init:
	push 017,010
	move 010,1
	jumpe 1,%L1560
	move 1,(1)
	pushj 17,dsh_heap_free
	setzm (010)
	setzm 1(010)
	setzm 2(010)
	setzm 3(010)
%L1560:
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
	jrst %L1565
	hrroi 1,0777773
	cail 013,0
	cail 013,040
	jrst %L1564
	addi 013,1
%L1565:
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
	jumpn 1,%L1570
	movei 6,0777771(017)
	movem 6,0777776(017)
	skipe (6)
	jrst %L1569
%L1570:
	move 1,012
	jrst %L1564
%L1569:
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
	jumpn 1,%L1572
	move 1,015
	pushj 17,dsh_heap_alloc
	move 010,1
	hrroi 1,0777773
	jumpe 010,%L1564
	caml 012,011
	jrst %L1572
	move 2,010
	move 3,016
	move 4,011
%L1580:
	move 6,(3)
	movem 6,(2)
	addi 3,1
	addi 2,1
	sojn 4,%L1580	; decrement_and_branch_until_zero
%L1572:
	jumpe 013,%L1581
	move 4,010
	add 4,011
	movsi 6,2
	movem 6,(4)
	addi 011,1
%L1581:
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
	jumpn 1,%L1587
	movei 4,0777773(017)
	move 4,(4)
	move 6,0777776(017)
	came 4,(6)
	jrst %L1587
	move 011,(011)
	move 6,0777775(017)
	camn 011,(6)
	jrst %L1586
%L1587:
	camn 010,016
	jrst %L1588
	move 1,010
	pushj 17,dsh_heap_free
	jrst %L1589
%L1588:
	move 1,010
	move 2,1(014)
	pushj 17,dsh_heap_trim
%L1589:
	skipe 1,012
	jrst %L1564
	seto 1,
	jrst %L1564
%L1586:
	camn 010,016
	jrst %L1591
	move 1,016
	pushj 17,dsh_heap_free
%L1591:
	movem 010,(014)
	move 6,0777776(017)
	add 013,(6)
	movem 013,2(014)
	movem 015,1(014)
	movei 1,0
%L1564:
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
	jrst %L1595
	move 1,012
	pushj 17,dsh_script_init
	setzb 1,(016)
	jrst %L1594
%L1595:
	move 014,dsh_nodes_active
	hrroi 1,0777773
	cail 014,0
	cail 014,020
	jrst %L1594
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
	jumpe 1,%L1599
	skipn 4,1(012)
	jrst %L1622
	move 3,010
	add 3,011
	add 3,4
	add 4,011
	move 2,011
%L1605:
	subi 3,1
	subi 4,1
	move 6,(4)
	movem 6,(3)
	came 4,2
	jrst %L1605
%L1622:
	move 015,011
	add 015,010
	setzm (012)
	jrst %L1607
%L1599:
	move 1,013
	pushj 17,dsh_heap_alloc
	move 011,1
	hrroi 1,0777773
	jumpe 011,%L1594
%L1607:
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
	jumpn 013,%L1616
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
%L1616:
	move 1,011
	pushj 17,dsh_heap_free
	move 1,013
%L1594:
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
	jumpe 1,%L1625
	jumpe 010,%L1625
	jumpe 3,%L1625
	jumpe 4,%L1625
	jumpn 015,%L1624
%L1625:
	seto 4,
	jrst %L1623
%L1624:
	setzm (015)
	move 6,0134(1)
	movem 6,(4)
	move 011,2(010)
	move 014,1(010)
	move 1,010
	pushj 17,dsh_script_append
	move 4,1
	jumpn 1,%L1623
	came 011,2(010)
	jrst %L1627
	skipe 4,3(010)
	movei 4,1
	movem 4,(015)
	jrst %L1633
%L1627:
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
	jumpn 1,%L1623
	skipn 3(010)
	jrst %L1632
	movei 6,1
	movem 6,(015)
%L1633:
	movei 4,0
	jrst %L1623
%L1632:
	move 1,013
	move 2,010
	move 3,012
	pushj 17,dsh_script_execute
	move 4,1
%L1623:
	move 1,4
	movei 0,010
	hrli 0,0777773(017)
	blt 0,015
	sub 017,[6,,6]
	popj 17,

	.globl	dsh_script_finish
dsh_script_finish:
	jumpe 1,%L1636
	jumpe 2,%L1636
	jumpn 3,%L1635
%L1636:
	seto 4,
	jrst %L1634
%L1635:
	hrroi 4,0777772
	skipn 3(2)
	jrst dsh_script_execute
%L1634:
	move 1,4
	popj 17,

%LLC6:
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
	jumpn 1,%L1639
	move 1,012
	move 2,011
	movei 3,(017)
	pushj 17,dsh_script_execute
	move 010,1
%L1639:
	move 1,011
	pushj 17,dsh_script_init
	jumpn 010,%L1642
	movei 4,(017)
	move 1,(4)
	jrst %L1638
%L1642:
	movei 1,2
	move 2,[POINT 9,%LLC6,8]
	pushj 17,u_puts
	movei 1,2
	pushj 17,u_crlf
	movei 1,2
%L1638:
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
	.space	16
dsh_function_nodes_used:
	.space	4

; Private DSH argument arena, word offsets: data=0, used=1,
; capacity=2, argc=3, 24 index pointers at 4, local at 034.
; All lengths and indices are bounded by the C executor contract.
; Copy packed words only downwards (overlap safe) or to a new arena.
        .text
        .globl dsh_argv_store
        .globl dsh_argv_insert
        .globl dsh_argv_erase

; AC1 arena, AC2 slot, AC3 fixed SIXBIT object. Retain the C pack
; validation and the allocation/grow/failure behavior of V86.
dsh_argv_store:
        push    17,10
        push    17,11
        push    17,12
        push    17,13
        push    17,14
        push    17,15
        move    10,1
        move    11,2
        move    12,3
        move    3,(12)
        addi    3,5
        idivi   3,6
        movei   13,1(3)
        move    14,1(10)
        add     14,13
        camg    14,2(10)
         jrst   av_pack_v87
        addi    14,017
        andi    14,0777760
        move    1,(10)
        movei   2,034(10)
        camn    1,2
         jrst   av_alloc_v87
        move    2,14
        pushj   17,dsh_heap_grow
        jumpn   1,av_capacity_v87
av_alloc_v87:
        move    1,14
        pushj   17,dsh_heap_alloc
        jumpe   1,av_fail_v87
        move    15,1
        skipn   6,1(10)
         jrst   av_rebase_v87
        move    5,(10)
        hrl     5,5
        hrr     5,15
        add     6,15
        blt     5,-1(6)
av_rebase_v87:
        move    6,15
        sub     6,(10)
        move    7,3(10)
        jumpe   7,av_free_v87
        movei   5,4(10)
av_rebase_loop_v87:
        skipn   (5)
         jrst   av_rebase_next_v87
        addm    6,(5)
av_rebase_next_v87:
        addi    5,1
        sojg    7,av_rebase_loop_v87
av_free_v87:
        move    1,(10)
        movei   2,034(10)
        came    1,2
         pushj  17,dsh_heap_free
        movem   15,(10)
av_capacity_v87:
        movem   14,2(10)
av_pack_v87:
        move    15,(10)
        add     15,1(10)
        move    1,12
        move    2,15
        move    3,13
        pushj   17,dsh_s6_pack
        jumpn   1,av_fail_v87
        add     11,10
        movem   15,4(11)
        addm    13,1(10)
        setz    1,
        jrst    av_return_v87
av_fail_v87:
        seto    1,
av_return_v87:
        pop     17,15
        pop     17,14
        pop     17,13
        pop     17,12
        pop     17,11
        pop     17,10
        popj    17,

; Shift pointers backwards, not BLT: destination is above source.
dsh_argv_insert:
        move    4,3(1)
        caile   4,027
         jrst   av_insert_full_v87
        move    5,4
        sub     5,2
        add     4,1
        addi    4,4
        jumpe   5,av_insert_slot_v87
av_insert_loop_v87:
        move    6,-1(4)
        movem   6,(4)
        subi    4,1
        sojg    5,av_insert_loop_v87
av_insert_slot_v87:
        setzm   (4)
        aos     3(1)
        jrst    dsh_argv_store
av_insert_full_v87:
        seto    1,
        popj    17,

; Erase a live slot; physical records may be in any order. Compact
; payload and index independently, adjusting pointers above the hole.
dsh_argv_erase:
        move    3,1
        add     3,2
        move    3,4(3)
        move    4,(3)
        addi    4,5
        idivi   4,6
        addi    4,1
        movn    6,4
        addm    6,1(1)
        move    6,(1)
        add     6,1(1)
        camg    6,3
         jrst   av_erase_index_v87
        move    5,3
        add     5,4
        hrl     5,5
        hrr     5,3
        blt     5,-1(6)
av_erase_index_v87:
        sos     6,3(1)
        camg    6,2
         jrst   av_erase_rebase_v87
        move    5,1
        add     5,2
        addi    5,4
        movei   7,1(5)
        hrl     5,7
        move    7,1
        add     7,6
        blt     5,3(7)
av_erase_rebase_v87:
        jumpe   6,av_erase_done_v87
        movei   5,4(1)
av_erase_loop_v87:
        move    7,(5)
        camle   7,3
         sub    7,4
        movem   7,(5)
        addi    5,1
        sojg    6,av_erase_loop_v87
av_erase_done_v87:
        popj    17,
