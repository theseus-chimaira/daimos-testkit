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
	move 012,1
	move 014,2
	move 011,3
	move 013,4
	move 1,4
	pushj 17,dsh_record_words
	move 010,1
	add 010,(011)
	seto 1,
	caile 010,0300
	jrst %L440
	camle 010,014
	jrst %L442
	add 012,(011)
	move 1,013
	move 2,012
	pushj 17,dsh_record_copy
%L442:
	movem 010,(011)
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
	aos 010,3
	add 010,(011)
	seto 4,
	caile 010,0300
	jrst %L445
	camle 010,2
	jrst %L447
	add 5,(011)
	move 2,5
	pushj 17,dsh_s6_pack
	seto 4,
	jumpn 1,%L445
%L447:
	movem 010,(011)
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
	move 016,2
	move 015,3
	move 3,(4)
	ldb 012,[POINT 7,3,17]
	lsh 3,-031
	andi 3,0177
	move 5,012
	add 5,3
	addi 5,1
	hrrz 4,(4)
	movem 4,0777776(017)
	caile 012,0100
	jrst %L454
	caile 3,0100
	jrst %L454
	caig 5,0146
	jumpn 4,%L453
%L454:
	seto 1,
	jrst %L450
%L453:
	move 6,5
	addi 6,5
	move 1,6
	move 2,1
	ash 1,-43
	divi 1,6
	move 7,2
	move 013,(015)
	add 013,1
	addi 013,1
	seto 1,
	caile 013,0300
	jrst %L450
	camle 013,016
	jrst %L456
	move 4,014
	add 4,(015)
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
	move 7,0777776(017)
	add 7,010
	movem 7,(017)
	movem 3,0777777(017)
	move 1,014
	move 2,0777776(017)
	move 3,012
	movei 4,035
	pushj 17,u_s6_join
%L456:
	movem 013,(015)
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
	seto 4,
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
	seto 4,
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
	seto 4,
	jumpn 1,%L460
	addi 014,1
%L474:
	addi 010,1
	addi 012,1
	caig 012,077
	jrst %L483
	movei 1,(017)
	move 2,(017)
	addi 2,3
	seto 4,
	caile 2,0300
	jrst %L460
	move 4,2
	camle 2,013
	jrst %L460
	move 4,011
	add 4,(1)
	move 6,0777765(017)
	andi 6,017
	movem 6,(4)
	move 3,0777764(017)
	andi 3,017
	tlo 3,1
	movem 3,1(4)
	move 6,[02000002]
	movem 6,2(4)
	movem 2,(1)
	hrrz 4,2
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
	move 4,2
%L460:
	move 1,4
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
	jrst %L539
%L537:
	camn 010,(011)
	jrst %L531
	move 1,011
	move 2,010
	pushj 17,dsh_s6_get
	caie 1,072
	jrst %L529
%L531:
	movei 013,0777760(017)
	move 6,0777747(017)
	movem 6,(017)
	move 1,013
	move 2,011
	move 3,012
	move 4,010
	pushj 17,dsh_make_path
	movei 4,2
	jumpn 1,%L526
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
	jrst %L526
	move 012,010
	addi 012,1
%L529:
	addi 010,1
	camg 010,(011)
	jrst %L537
%L539:
	movei 4,0177
%L526:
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
	jrst %L550
%L546:
	move 1,011
	move 2,010
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L551
	addi 010,1
	camge 010,(011)
	jrst %L546
%L550:
	move 1,012
	pushj 17,dsh_path_value
	move 2,1
	movei 1,0177
	jumpe 2,%L540
	jrst %L548
%L551:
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
	jrst %L540
%L548:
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
%L540:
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
	jrst %L552
	movei 1,014
	move 2,011
	pop 017,011
	pop 017,010
	jrst dsys_procctl
%L552:
	pop 017,011
	pop 017,010
	popj 17,

dsh_tty_take:
	push 017,010
	move 010,1
	skipn 0136(1)
	jrst %L555
	movei 1,014
	move 2,0135(010)
	pushj 17,dsys_procctl
%L555:
	skipn 0137(010)
	jrst %L554
	movei 1,027
	movei 2,0
	pop 017,010
	jrst dsys_procctl
%L554:
	pop 017,010
	popj 17,

dsh_tty_mode:
	movei 1,026
	movei 2,0
	pushj 17,dsys_procctl
	move 4,1
	andi 4,7
	jumpge 1,%L559
	movei 4,017
%L559:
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
	jumpn 1,%L560
	skipn 0137(012)
	jrst %L563
	move 1,012
	move 2,(011)
	movei 3,7
	pushj 17,dsh_tty_give
%L563:
	move 1,(011)
	movei 2,0777773(017)
	movei 3,0
	pushj 17,dsys_wait
	move 010,1
	movei 013,017
	came 1,(011)
	jrst %L565
	skipn 0136(012)
	jrst %L565
	pushj 17,dsh_tty_mode
	move 013,1
%L565:
	skipn 0137(012)
	jrst %L566
	move 1,012
	pushj 17,dsh_tty_take
%L566:
	movei 1,2
	came 010,(011)
	jrst %L560
	movei 1,0777773(017)
	ldb 011,[POINT 2,(1),17]
	caie 011,1
	jrst %L568
	hrrz 1,(1)
	jrst %L560
%L568:
	caie 011,2
	jrst %L569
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
	jrst %L560
%L569:
	movei 1,2
%L560:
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
	jrst %L582
%L581:
	caml 010,0777767(017)
	jrst %L575
	move 1,(017)
	move 2,010
	pushj 17,dsh_s6_get
	move 011,1
	caie 1,052
	jrst %L576
	move 1,014
	move 2,010
	pushj 17,dsh_mask_test
	jumpn 1,%L576
	move 016,010
	addi 010,1
	move 015,012
	jrst %L572
%L576:
	caie 011,077
	jrst %L579
	move 1,014
	move 2,010
	pushj 17,dsh_mask_test
	jumpe 1,%L578
%L579:
	move 1,013
	move 2,012
	pushj 17,dsh_s6_get
	came 011,1
	jrst %L575
%L578:
	addi 010,1
	aoja 012,%L572
%L575:
	movei 1,0
	jumpl 016,%L571
	move 010,016
	addi 010,1
	aos 012,015
%L572:
	camge 012,(013)
	jrst %L581
	jrst %L582
%L586:
	addi 010,1
%L582:
	caml 010,0777767(017)
	jrst %L583
	move 1,(017)
	move 2,010
	pushj 17,dsh_s6_get
	caie 1,052
	jrst %L583
	move 1,014
	move 2,010
	pushj 17,dsh_mask_test
	jumpe 1,%L586
%L583:
	came 010,0777767(017)
	tdza 1,1
	movei 1,1
%L571:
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
	jrst %L592
	movei 010,0777765(017)
	move 1,010
	move 2,4(2)
	pushj 17,dsh_s6_from_counted
	move 1,010
	move 2,[POINT 9,%LLC0,8]
	pushj 17,dsh_s6_eq_text
	movei 4,0
	jumpn 1,%L592
	move 1,011
	move 2,010
	pushj 17,dsh_alias_find
	move 010,1
	movei 4,0
	cain 1,010
	jrst %L592
	add 011,1
	move 011,0100(011)
	addi 011,014
	move 1,012
	movei 2,0
	pushj 17,dsh_argv_erase
	skipg 3(012)
	jrst %L656
	move 3,013
	move 010,3(012)
%L624:
	move 4,3(3)
	move 6,2(3)
	movem 6,(3)
	movem 4,1(3)
	addi 3,2
	sojn 010,%L624	; decrement_and_branch_until_zero
%L656:
	setzb 015,010
	caml 010,(011)
	jrst %L658
	move 014,013
%L652:
	movei 016,0777765(017)
	move 1,016
	pushj 17,dsh_s6_clear
	caml 015,(011)
	jrst %L631
%L637:
	move 2,015
	addi 015,1
	move 1,011
	pushj 17,dsh_s6_get
	move 2,1
	cain 1,040
	jrst %L631
	move 1,016
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L592
	camge 015,(011)
	jrst %L637
%L631:
	skipn 0777765(017)
	jrst %L625
	move 1,012
	move 2,010
	movei 3,0777765(017)
	pushj 17,dsh_argv_insert
	seto 4,
	jumpn 1,%L592
	move 2,3(012)
	subi 2,1
	camg 2,010
	jrst %L661
	move 1,2
	lsh 1,1
	add 1,013
%L649:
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
	jrst %L649
%L661:
	move 1,014
	addi 014,2
	addi 010,1
	pushj 17,dsh_mask_clear
%L625:
	camge 015,(011)
	jrst %L652
%L658:
	skipe 4,010
	movei 4,1
	subi 4,1
%L592:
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
	jrst %L673
%L671:
	move 1,010
	move 2,011
	pushj 17,dsh_record_get
	cain 1,052
	jrst %L670
	caie 1,077
	jrst %L667
%L670:
	move 1,012
	move 2,011
	pushj 17,dsh_mask_test
	movei 4,1
	jumpe 1,%L664
%L667:
	addi 011,1
	hrrz 4,(010)
	move 3,011
	tlc 3,0400000
	tlc 4,0400000
	camge 3,4
	jrst %L671
%L673:
	movei 4,0
%L664:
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
	jrst %L675
	movei 4,(010)
	hrl 4,2
	blt 4,013(010)
%L675:
	skipn 4,(1)
	jrst %L677
	caie 4,1
	jrst %L678
	movei 2,0
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L677
%L678:
	move 1,010
	movei 2,057
	pushj 17,dsh_s6_append
	jumpn 1,%L679
%L677:
	move 1,010
	move 2,011
	pop 017,011
	pop 017,010
	jrst dsh_s6_append_s6
%L679:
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
%L683:
	jrst %L684
%L688:
	addi 011,1
%L684:
	caml 011,(012)
	jrst %L751
	move 1,012
	move 2,011
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L688
	camge 011,(012)
	jrst %L689
%L751:
	skipn 0777660(017)
	jrst %L690
	movei 010,0777752(017)
	move 1,014
	move 2,010
	movei 3,022
	pushj 17,dsh_s6_pack
	jumpn 1,%L757
	move 1,010
	movei 2,0777743(017)
	pushj 17,dsys_stat
	jumpn 1,%L757
%L690:
	move 1,0777657(017)
	move 6,0777656(017)
	move 2,(6)
	move 3,014
	pushj 17,dsh_argv_insert
	seto 4,
	jumpn 1,%L680
	move 6,0777656(017)
	aos (6)
	jrst %L757
%L689:
	move 016,011
	movei 010,0
	caml 011,(012)
	jrst %L698
%L703:
	move 1,012
	move 2,011
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L698
	cain 1,052
	jrst %L702
	caie 1,077
	jrst %L701
%L702:
	move 1,0777774(017)
	move 2,011
	pushj 17,dsh_mask_test
	jumpn 1,%L701
	movei 010,1
%L701:
	addi 011,1
	camge 011,(012)
	jrst %L703
%L698:
	jumpn 010,%L704
	skipn 4,0777721(017)
	jrst %L705
	caie 4,1
	jrst %L706
	movei 1,0777721(017)
	movei 2,0
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L705
%L706:
	movei 1,0777721(017)
	movei 2,057
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L680
%L705:
	move 010,016
	caml 016,011
	jrst %L684
%L716:
	move 1,012
	move 2,010
	pushj 17,dsh_s6_get
	move 2,1
	movei 1,0777721(017)
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L680
	addi 010,1
	camge 010,011
	jrst %L716
	jrst %L684
%L704:
	skipe (014)
	jrst %L717
	movei 6,1
	movem 6,0777752(017)
	movsi 6,0160000
	movem 6,0777753(017)
	jrst %L718
%L717:
	move 1,014
	movei 2,0777752(017)
	movei 3,022
	pushj 17,dsh_s6_pack
	movei 4,0
	jumpn 1,%L680
%L718:
	movei 6,0777752(017)
	movem 6,0777775(017)
	move 1,6
	movei 2,0
	pushj 17,dsys_open
	move 013,1
	movei 4,0
	jumpl 1,%L680
%L723:
	move 1,013
	movei 2,0777735(017)
	pushj 17,dsys_dirread
	jumple 1,%L724
	move 4,0777735(017)
	cail 4,0
	cail 4,031
	jrst %L723
	movem 4,0777752(017)
	movei 010,0
%L733:
	movei 3,0777671(017)
	add 3,010
	move 4,045(3)
	movem 4,062(3)
	addi 010,1
	caig 010,3
	jrst %L733
	movei 010,0777705(017)
	move 1,010
	move 2,0777775(017)
	pushj 17,dsh_s6_from_counted
	jumpn 1,%L723
	movem 011,(017)
	move 1,010
	move 2,012
	move 3,0777774(017)
	move 4,016
	pushj 17,dsh_wild_match
	jumpe 1,%L723
	movei 015,0777671(017)
	move 1,015
	move 2,014
	move 3,010
	pushj 17,dsh_path_join
	jumpn 1,%L742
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
	jumpe 1,%L723
%L742:
	move 1,013
	pushj 17,dsys_close
	seto 4,
	jrst %L680
%L724:
	move 1,013
	pushj 17,dsys_close
%L757:
	movei 4,0
%L680:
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
	jrst %L797
	move 012,2
	move 015,2
%L795:
	move 4,011
	add 4,0777772(017)
	move 1,4(4)
	move 2,012
	pushj 17,dsh_has_wild
	jumpn 1,%L763
	aos 0777772(017)
	jrst %L761
%L763:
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
	jrst %L774
	move 1,016
	movei 2,0
	pushj 17,dsh_s6_get
	caie 1,057
	jrst %L774
	move 1,013
	movei 2,057
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L758
	movei 6,1
	movem 6,0777775(017)
%L774:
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
	jumpn 1,%L758
	move 2,(010)
	came 2,014
	jrst %L761
	move 1,011
	move 3,016
	pushj 17,dsh_argv_insert
	seto 4,
	jumpn 1,%L758
	aos (010)
%L761:
	addi 015,2
	addi 012,2
	aos 6,0777773(017)
	camge 6,0777774(017)
	jrst %L795
%L797:
	movei 4,0
%L758:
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
	jumpl 1,%L799
	movei 2,0
	pushj 17,dsys_dup2
	move 1,011
	pushj 17,dsys_close
%L799:
	jumpl 010,%L798
	move 1,010
	movei 2,1
	pushj 17,dsys_dup2
	move 1,010
	pop 017,011
	pop 017,010
	jrst dsys_close
%L798:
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
	jumpe 1,%L802
	movei 1,0
	pushj 17,dsys_dup
	movem 1,(011)
	jumpl 1,%L805
	move 1,012
	movei 2,0
	pushj 17,dsys_dup2
	jumpl 1,%L805
%L802:
	cain 013,1
	jrst %L806
	movei 1,1
	pushj 17,dsys_dup
	movem 1,(010)
	jumpl 1,%L805
	move 1,013
	movei 2,1
	pushj 17,dsys_dup2
	jumpl 1,%L805
%L806:
	movei 1,0
	jrst %L801
%L805:
	move 1,(011)
	move 2,(010)
	pushj 17,dsh_builtin_fds_restore
	setom (010)
	setom (011)
	seto 1,
%L801:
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
	jrst %L817
	addi 1,1
%L815:
	move 7,(1)
	movem 7,dsh_transient_v43(6)
	addi 1,1
	aos 4,6
	tlc 4,0400000
	camg 4,2
	jrst %L815
%L817:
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
	jrst %L819
	move 1,2
	pushj 17,dsh_record_path
	movei 1,dsh_transient_v43
	movei 2,0
	pushj 17,dsys_open
	move 011,1
	seto 1,
	jumpl 011,%L818
	move 1,010
	pushj 17,dsh_record_words
	add 010,1
%L819:
	trnn 013,2
	jrst %L825
	move 1,010
	pushj 17,dsh_record_path
	movei 2,015
	trnn 013,4
	movei 2,031
	movei 1,dsh_transient_v43
	pushj 17,dsys_open
	move 012,1
	jumpge 1,%L825
	camn 011,014
	jrst %L832
	move 1,011
	pushj 17,dsys_close
%L832:
	seto 1,
	jrst %L818
%L825:
	movem 011,@0777772(017)
	movem 012,@0777771(017)
	movei 1,0
%L818:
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
	jrst %L834
	came 4,2
	pushj 17,dsys_close
%L834:
	trnn 010,2
	jrst %L833
	camn 012,011
	jrst %L833
	move 1,012
	pushj 17,dsys_close
%L833:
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
	jumpe 2,%L842
	movei 6,capture%4
	movem 6,0777772(017)
	movem 2,0777773(017)
	movei 6,3
	jrst %L843
%L842:
	movei 6,2
%L843:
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
	jrst %L882
	move 4,(2)
	lsh 4,-027
	jumpn 4,%L882
	movei 011,0777762(017)
	move 1,2
	move 2,011
	pushj 17,dsh_record_copy
	move 010,(010)
	hrrzm 010,0777762(017)
	pushj 17,dsys_pipe
	movei 3,2
	camn 1,[-1]
	jrst %L845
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
	jumpe 011,%L853
	move 1,012
	pushj 17,dsys_close
	move 3,011
	jrst %L845
%L853:
	move 1,013
	pushj 17,dsh_s6_clear
	setzb 010,011
	movei 014,0777737(017)
	move 1,014
	move 2,012
	pushj 17,u_text_open_fd
	jrst %L856
%L875:
	jumpn 010,%L856
	jumpe 011,%L865
%L869:
	move 1,013
	movei 2,040
	pushj 17,dsh_s6_append
	jumpe 1,%L868
	movei 010,1
%L868:
	soje 011,%L865	; decrement_and_branch_until_zero
	jumpe 010,%L869
	jrst %L870
%L865:
	jumpn 010,%L870
	move 1,013
	move 2,012
	pushj 17,dsh_s6_append_record
	jumpe 1,%L870
	movei 010,1
%L870:
	addi 011,1
%L856:
	movei 012,0777762(017)
	move 1,014
	move 2,012
	movei 3,014
	pushj 17,u_text_gets6
	jumpge 1,%L875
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
	jrst %L882
	jumpn 010,%L882
	movei 3,0777777(017)
	ldb 4,[POINT 2,(3),17]
	caie 4,1
	jrst %L882
	hrrz 4,(3)
	movei 3,0
	jumpe 4,%L845
%L882:
	movei 3,2
%L845:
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
	jrst %L884
	movei 011,0
	caml 011,013
	jrst %L924
%L915:
	trnn 012,010
	jrst %L891
	move 4,012
	lsh 4,-010
	andi 4,037
	came 011,4
	jrst %L891
	move 1,015
	move 2,010
	movei 3,0777765(017)
	pushj 17,dsh_capture_subst
	jumpn 1,%L926
	movei 1,0777705(017)
	move 4,011
	lsh 4,1
	add 1,4
	pushj 17,dsh_mask_clear
	jrst %L899
%L891:
	movei 4,0777705(017)
	move 3,011
	lsh 3,1
	add 4,3
	move 1,015
	move 2,010
	movei 3,0777765(017)
	pushj 17,dsh_expand_record
	jumpn 1,%L926
%L899:
	move 1,010
	pushj 17,dsh_record_words
	add 010,1
	move 1,014
	move 2,3(014)
	movei 3,0777765(017)
	pushj 17,dsh_argv_insert
	seto 4,
	jumpn 1,%L884
	addi 011,1
	camge 011,013
	jrst %L915
%L924:
	movem 010,(016)
	movei 010,0777705(017)
	move 1,015
	move 2,014
	move 3,010
	pushj 17,dsh_alias_expand
	seto 4,
	jumpn 1,%L884
	jrst %L916
%L926:
	seto 4,
	jrst %L884
%L916:
	move 1,014
	move 2,010
	pushj 17,dsh_glob_argv
	move 4,1
%L884:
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
	jumpn 4,%L928
	movei 010,0777751(017)
	movei 011,0777765(017)
	move 3,010
	move 4,011
	pushj 17,dsh_split_assignment
	movei 6,2
	jumpn 1,%L928
	move 1,012
	move 2,010
	move 3,011
	movei 4,0
	pushj 17,dsh_var_set
	skipe 6,1
	movei 6,1
%L928:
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
	jumpn 4,%L944
	movei 1,0176
	jumpn 011,%L991
	movei 1,0
	jrst %L991
%L944:
	movei 013,0777753(017)
	move 1,013
	move 6,0777742(017)
	move 2,(6)
	pushj 17,dsh_s6_from_counted
	movei 4,2
	jumpn 1,%L943
	move 1,013
	pushj 17,dsh_find_function
	move 2,1
	jumpe 1,%L952
	movei 4,0176
	jumpn 011,%L943
	movem 013,(017)
	move 1,014
	move 3,012
	move 4,0777742(017)
	pushj 17,dsh_exec_function
	jrst %L991
%L952:
	caie 012,1
	jrst %L956
	move 1,013
	pushj 17,dsh_find_equal
	move 3,1
	jumple 1,%L956
	move 1,014
	move 2,013
	move 4,011
	pushj 17,dsh_exec_assignment
%L991:
	move 4,1
	jrst %L943
%L956:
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
	jumpn 1,%L943
	move 1,013
	pushj 17,dsh_builtin_id
	move 010,1
	jumpe 011,%L966
	movei 011,0176
	came 1,[-1]
	jrst %L971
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
	jrst %L990
%L966:
	move 1,(015)
	move 2,(016)
	movei 3,0777771(017)
	movei 4,0777772(017)
	pushj 17,dsh_builtin_fds
	movei 011,2
	jumpn 1,%L975
	seto 011,
	camn 010,[-1]
	jrst %L977
	cail 010,010
	cail 010,012
	jrst %L978
	move 1,014
	move 2,012
	move 3,0777742(017)
	pushj 17,dsh_builtin_source
	jrst %L989
%L978:
	move 1,014
	move 2,012
	move 3,0777742(017)
	move 4,010
	pushj 17,dsh_builtin_counted
%L989:
	move 011,1
%L977:
	movei 4,0777771(017)
	move 1,(4)
	movei 4,0777772(017)
	move 2,(4)
	pushj 17,dsh_builtin_fds_restore
%L975:
	jumpge 011,%L971
	move 015,(015)
	movem 015,(017)
	move 016,(016)
	movem 016,0777777(017)
	move 1,014
	move 2,012
	move 3,0777742(017)
	move 4,013
	pushj 17,dsh_run_external
%L990:
	move 011,1
%L971:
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
	jrst %L983
	movei 1,2
	move 2,[POINT 9,%LLC1,8]
	pushj 17,u_puts
	movei 1,2
	movei 2,0777753(017)
	pushj 17,dsh_s6_put
	movei 1,2
	pushj 17,u_crlf
%L983:
	move 4,011
%L943:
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
	jumpn 1,%L997
	move 4,011
	addi 4,034
	move 1,0777705(017)
	camn 1,4
	jrst %L998
	move 2,0777706(017)
	pushj 17,dsh_heap_trim
%L998:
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
%L997:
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
	add 017,[011,,011]
	movem 016,0777770(017)
	movei 0,0777771(017)
	hrli 0,010
	blt 0,0777776(017)
	move 012,1
	move 015,2
	move 016,3
	movem 4,0777777(017)
	move 014,0777763(017)
	seto 3,
	movei 013,0
	move 4,1
	addi 4,0110
%L1029:
	move 010,(4)
	addi 4,1
	jumpe 010,%L1025
	move 6,(010)
	came 6,015
	jrst %L1023
	jrst %L1022
%L1025:
	jumpge 3,%L1023
	move 3,013
%L1023:
	addi 013,1
	caig 013,3
	jrst %L1029
%L1022:
	caie 013,4
	jrst %L1030
	seto 1,
	jumpl 3,%L1020
	move 013,3
	movei 1,020
	pushj 17,dsh_heap_alloc
	move 010,1
	seto 1,
	jumpe 010,%L1020
	move 4,012
	add 4,013
	movem 010,0110(4)
	aos 0145(012)
	hrrz 011,0145(012)
	jumpn 014,%L1036
	move 1,010
	addi 1,4
	pushj 17,dsh_s6_clear
	jrst %L1036
%L1030:
	move 1,010
	pushj 17,dsh_job_serial
	move 011,1
%L1036:
	jumpn 011,%L1038
	aos 0145(012)
	hrrz 011,0145(012)
%L1038:
	movem 015,(010)
	movem 016,1(010)
	move 6,0777777(017)
	movem 6,2(010)
	movem 011,(017)
	move 1,010
	move 2,0777766(017)
	move 3,0777765(017)
	move 4,0777764(017)
	pushj 17,dsh_job_meta_set
	jumpe 014,%L1039
	move 1,010
	addi 1,4
	move 2,014
	pushj 17,dsh_s6_copy
%L1039:
	move 1,013
%L1020:
	move 016,0777770(017)
	movei 0,010
	hrli 0,0777771(017)
	blt 0,015
	sub 017,[011,,011]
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
	jumpe 4,%L1054
%L1052:
	move 1,012
	iori 1,0400
	movei 2,0777774(017)
	movei 3,0
	pushj 17,dsys_wait
	movei 4,2
	jumpl 1,%L1042
	movei 3,0777774(017)
	ldb 4,[POINT 2,(3),17]
	caie 4,1
	jrst %L1048
	subi 010,1
	came 1,013
	jrst %L1043
	hrrz 011,(3)
	jrst %L1043
%L1048:
	caie 4,2
	jrst %L1043
	skipn 0777764(017)
	jrst %L1051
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
	jumpl 1,%L1042
%L1051:
	movei 4,1
	jrst %L1042
%L1043:
	jumpn 010,%L1052
%L1054:
	move 4,011
%L1042:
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
	move 012,1
	move 014,2
	move 010,3
	movem 4,0777777(017)
	movei 011,0
	movei 015,4
	setzm (017)
	hrroi 4,0777776
	cail 2,0
	cail 2,3
	jrst %L1055
	setzm 0777776(017)
	caie 2,2
	jrst %L1057
	move 1,3
	movei 2,0
	pushj 17,dsh_record_get
	caie 1,045
	jrst %L1058
	move 1,010
	movei 2,1
	movei 3,0777776(017)
	pushj 17,dsh_parse_uint
	jumpn 1,%L1060
	movei 3,0777776(017)
	skipn 4,(3)
	jrst %L1060
	cail 4,0
	cail 4,5
	trna
	jrst %L1059
%L1060:
	hrroi 4,0777776
	jrst %L1055
%L1059:
	move 011,(3)
	subi 011,1
	move 015,4
	jrst %L1057
%L1058:
	move 1,010
	movei 2,0
	movei 3,0777776(017)
	pushj 17,dsh_parse_uint
	hrroi 4,0777776
	jumpn 1,%L1055
	jrst %L1063
%L1082:
	move 4,010
	jrst %L1055
%L1063:
	movei 6,1
	movem 6,(017)
%L1057:
	seto 013,
	movei 016,0
	move 010,011
	caml 011,015
	jrst %L1081
	add 012,011
	addi 012,0110
%L1079:
	move 011,(012)
	addi 012,1
	jumpe 011,%L1067
	skipn (017)
	jrst %L1069
	movei 4,0777776(017)
	move 6,(011)
	came 6,(4)
	jrst %L1067
%L1069:
	move 1,011
	pushj 17,dsh_job_state
	skipe 0777765(017)
	jrst %L1074
	cain 1,2
	jrst %L1067
%L1074:
	skipn 0777777(017)
	jrst %L1072
	caie 1,1
	jrst %L1067
%L1072:
	cain 014,2
	jrst %L1082
	move 1,011
	pushj 17,dsh_job_serial
	jumpl 013,%L1078
	camg 1,016
	jrst %L1067
%L1078:
	move 013,010
	move 016,1
%L1067:
	addi 010,1
	camge 010,015
	jrst %L1079
%L1081:
	move 4,013
%L1055:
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
	jrst %L1083
%L1085:
	move 1,(010)
	iori 1,0400
	movei 2,(017)
	movei 3,1
	pushj 17,dsys_wait
	jumple 1,%L1083
	movei 3,(017)
	ldb 4,[POINT 2,(3),17]
	caie 4,1
	jrst %L1091
	skipe 2(010)
	sos 2(010)
	came 1,1(010)
	jrst %L1093
	hrrz 2,(3)
	move 1,010
	pushj 17,dsh_job_set_status
%L1093:
	skipe 2(010)
	jrst %L1085
	move 1,010
	movei 2,2
	pushj 17,dsh_job_set_state
	jrst %L1083
%L1091:
	caie 4,2
	jrst %L1096
	move 1,010
	movei 2,1
	jrst %L1099
%L1096:
	caie 4,3
	jrst %L1085
	move 1,010
	movei 2,0
%L1099:
	pushj 17,dsh_job_set_state
	jrst %L1085
%L1083:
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
	add 017,[5,,5]
	movei 0,0777774(017)
	hrli 0,010
	blt 0,(017)
	move 014,1
	movei 1,2
	caie 2,1
	jrst %L1100
	movei 011,0
%L1106:
	move 1,014
	move 2,011
	pushj 17,dsh_job_poll_one
	addi 011,1
	caig 011,3
	jrst %L1106
	movei 011,0
	move 013,014
	addi 013,0110
%L1151:
	move 010,(013)
	addi 013,1
	jumpe 010,%L1109
	move 1,010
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
	jrst %L1130
	move 2,[POINT 9,%LLC2,8]
	caie 012,2
	move 2,[POINT 9,%LLC3,8]
%L1130:
	movei 1,1
	pushj 17,u_puts
	caie 012,2
	jrst %L1142
	movei 1,1
	movei 2,040
	pushj 17,u_putc
	move 1,010
	pushj 17,dsh_job_status
	move 2,1
	movei 1,1
	pushj 17,u_put_uint
%L1142:
	skipn 4(010)
	jrst %L1145
	movei 1,1
	movei 2,040
	pushj 17,u_putc
	addi 010,4
	movei 1,1
	move 2,010
	pushj 17,dsh_s6_put
%L1145:
	movei 1,1
	pushj 17,u_crlf
	caie 012,2
	jrst %L1109
	move 1,014
	move 2,011
	pushj 17,dsh_job_release
%L1109:
	addi 011,1
	caig 011,3
	jrst %L1151
	movei 1,0
%L1100:
	movei 0,010
	hrli 0,0777774(017)
	blt 0,014
	sub 017,[5,,5]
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
	jrst %L1156
	pushj 17,dsh_job_poll_one
	move 1,010
	pushj 17,dsh_job_state
	caie 1,2
	jrst %L1158
	move 1,010
	pushj 17,dsh_job_status
	move 013,1
	jrst %L1181
%L1158:
	jumpe 012,%L1163
	skipn 0136(011)
	jrst %L1163
	move 1,010
	pushj 17,dsh_job_tty_mode
	move 3,1
	cain 1,017
	movei 3,7
	move 1,011
	move 2,(010)
	pushj 17,dsh_tty_give
%L1163:
	move 1,010
	pushj 17,dsh_job_state
	caie 1,1
	jrst %L1167
	movei 3,1
	jumpe 012,%L1156
%L1167:
	move 1,010
	pushj 17,dsh_job_state
	caie 1,1
	jrst %L1170
	move 2,(010)
	andi 2,0377
	iori 2,02000
	movei 1,7
	pushj 17,dsys_procctl
	jumpge 1,%L1173
	jumpe 012,%L1174
	skipn 0136(011)
	jrst %L1174
	move 1,011
	pushj 17,dsh_tty_take
%L1174:
	movei 3,1
	jrst %L1156
%L1173:
	move 1,010
	movei 2,0
	pushj 17,dsh_job_set_state
%L1170:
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
	jumpe 012,%L1176
	skipn 0136(011)
	jrst %L1176
	pushj 17,dsh_tty_mode
	move 012,1
	cain 1,017
	jrst %L1177
	move 1,010
	pushj 17,dsh_job_state
	caie 1,1
	jrst %L1177
	move 1,010
	move 2,012
	pushj 17,dsh_job_set_tty
%L1177:
	move 1,011
	pushj 17,dsh_tty_take
%L1176:
	caie 013,1
	jrst %L1181
	move 1,010
	pushj 17,dsh_job_state
	cain 1,1
	jrst %L1180
%L1181:
	move 1,011
	move 2,014
	pushj 17,dsh_job_release
%L1180:
	move 3,013
%L1156:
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
	jrst %L1184
	caie 010,014
	jrst %L1186
	caie 2,1
	jrst %L1186
	setzb 1,012
	move 010,011
	addi 010,0110
%L1192:
	move 4,(010)
	addi 010,1
	jumpe 4,%L1189
	move 1,011
	move 2,012
	movei 3,0
	pushj 17,dsh_wait_job_slot
%L1189:
	addi 012,1
	move 4,1
	cail 012,0
	cail 012,4
	jrst %L1184
	jrst %L1192
%L1186:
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
	jrst %L1184
	movei 4,1
	jumpl 1,%L1184
	cain 010,016
	jrst %L1195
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
%L1195:
	add 011,1
	move 010,0110(011)
	move 2,(010)
	andi 2,0377
	iori 2,02000
	movei 1,7
	pushj 17,dsys_procctl
	movei 4,1
	jumpl 1,%L1184
	move 1,010
	movei 2,0
	pushj 17,dsh_job_set_state
	movei 4,0
%L1184:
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
	jrst %L1200
	movei 2,0
	pushj 17,pf62_child
	move 2,011
	move 3,010
	pushj 17,dsh_pipeline_collect
	jumpn 1,%L1205
	move 1,012
	movei 2,1
	pushj 17,pf62_child
	move 2,011
	move 3,010
	pushj 17,dsh_pipeline_collect
	movei 4,0
	jumpe 1,%L1199
	jrst %L1205
%L1200:
	caie 4,1
	jrst %L1205
	move 4,(3)
	cail 4,0
	cail 4,010
	trna
	jrst %L1204
%L1205:
	seto 4,
	jrst %L1199
%L1204:
	add 011,4
	movem 1,(011)
	aos (3)
	movei 4,0
%L1199:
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
	jrst %L1207
	skipl 6,(010)
	cail 6,0100
	jrst %L1207
%L1223:
	jumpe 013,%L1213
	move 1,010
	movei 2,040
	pushj 17,dsh_s6_append
	jumpn 1,%L1207
	move 1,010
	movei 2,041
	pushj 17,dsh_s6_append
	jumpn 1,%L1207
	move 1,010
	movei 2,040
	pushj 17,dsh_s6_append
	jumpn 1,%L1207
%L1213:
	move 2,(011)
	addi 011,1
	ldb 4,[POINT 10,(2),30]
	addi 2,1
	sub 2,4
	move 1,010
	pushj 17,dsh_s6_append_record
	jumpn 1,%L1207
	aos 4,013
	tlc 4,0400000
	caml 4,012
	jrst %L1207
	skipl 6,(010)
	cail 6,0100
	trna
	jrst %L1223
%L1207:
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
	jumpge 1,%L1227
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
	jrst %L1226
%L1227:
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
%L1226:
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
	jrst %L1233
	caie 3,017
	jrst %L1232
%L1233:
	lsh 4,-031
	trnn 4,1
	subi 1,1
%L1232:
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
	jrst %L1234
	subi 011,1
	sos 4,1
	tlc 4,0400000
	camg 4,010
	jrst %L1242
%L1240:
	ldb 4,[POINT 10,(011),30]
	sub 011,4
	sos 4,1
	tlc 4,0400000
	camle 4,010
	jrst %L1240
%L1242:
	move 3,011
%L1234:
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
	jumpe 2,%L1287
	skipn (4)
	jrst %L1287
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
	jrst %L1287
	skipn 1,shape(015)
	jrst %L1287
	move 4,014
	lsh 4,-042
	jumpn 4,%L1287
	move 4,014
	lsh 4,-5
	andi 4,01777
	came 4,2
	jrst %L1287
	caile 012,030
	jrst %L1287
	movei 7,017
	came 015,7
	tdza 3,3
	movei 3,1
	skipe 4,6
	movei 4,1
	came 3,4
	jrst %L1287
	trnn 1,4
	jrst %L1249
	jumpn 012,%L1250
	jrst %L1287
%L1249:
	jumpn 012,%L1287
%L1250:
	trnn 1,010
	jrst %L1247
	caie 012,1
	jrst %L1287
%L1247:
	caie 015,1
	jrst %L1251
	move 4,013
	andi 4,6
	cain 4,4
	jrst %L1287
	trnn 013,010
	jrst %L1254
	move 4,013
	ash 4,-4
	caml 4,012
	jrst %L1287
	jrst %L1252
%L1254:
	move 4,013
	ash 4,-4
	jumpn 4,%L1287
%L1252:
	move 4,013
	andi 4,1
	add 012,4
	move 4,013
	lsh 4,-1
	andi 4,1
	add 012,4
	jrst %L1256
%L1251:
	cain 015,7
	jrst %L1260
	caie 015,017
	jrst %L1258
%L1260:
	cail 013,0
	cail 013,2
	jrst %L1287
	jrst %L1256
%L1258:
	jumpn 013,%L1287
%L1256:
	move 010,2
	subi 010,1
	move 1,014
	pushj 17,children
	move 011,1
	jumpe 1,%L1294
%L1276:
	subi 011,1
	jumpe 010,%L1287
	move 4,0777777(017)
	add 4,010
	ldb 2,[POINT 10,(4),30]
	jumpe 2,%L1287
	camle 2,010
	jrst %L1287
	sub 010,2
	move 1,0777775(017)
	add 1,010
	movei 3,0
	cain 015,016
	jrst %L1275
	caie 015,017
	jrst %L1274
	cain 011,1
%L1275:
	movei 3,1
%L1274:
	move 6,0777764(017)
	movem 6,(017)
	move 4,016
	pushj 17,check
	seto 2,
	jumpn 1,%L1243
	jumpn 011,%L1276
%L1294:
	move 3,014
	lsh 3,-017
	andi 3,037
	move 4,0777776(017)
	sub 4,(016)
	addi 4,1
	seto 2,
	came 3,4
	jrst %L1243
	move 011,0777775(017)
	movei 014,0
	caml 014,012
	jrst %L1296
%L1290:
	jumpe 010,%L1287
	move 7,0777764(017)
	skipn (7)
	jrst %L1287
	move 6,0777764(017)
	sos (6)
	hrrz 4,(011)
	cail 4,0
	cail 4,0101
	jrst %L1287
	move 3,(011)
	ldb 4,[POINT 4,3,17]
	caie 4,1
	jrst %L1287
	lsh 3,-027
	cail 3,0
	cail 3,020
	jrst %L1287
	caie 015,1
	jrst %L1286
	trnn 013,010
	jrst %L1286
	move 4,013
	ash 4,-4
	came 014,4
	jrst %L1286
	move 4,(011)
	and 4,[020000000]
	jumpn 4,%L1287
	jumpe 3,%L1286
%L1287:
	seto 2,
	jrst %L1243
%L1286:
	move 1,011
	pushj 17,dsh_record_words
	camle 1,010
	jrst %L1287
	sub 010,1
	add 011,1
	addi 014,1
	camge 014,012
	jrst %L1290
%L1296:
	skipe 010
	tdza 4,4
	movei 4,1
	move 2,4
	subi 2,1
%L1243:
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
	jumpe 1,%L1302
	jumpe 2,%L1302
	cail 2,0
	cail 2,01021
	trna
	jrst %L1301
%L1302:
	seto 1,
	jrst %L1300
%L1301:
	movei 4,0777776(017)
	movem 4,(017)
	movei 3,0
	movei 4,0777777(017)
	pushj 17,check
%L1300:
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
	jrst %L1313
%L1311:
	move 1,010
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,011
	pushj 17,ir60_run_records
	skipe 0140(011)
	jrst %L1305
	move 1,010
	movei 2,1
	pushj 17,pf62_child
	move 010,1
	move 4,(1)
	andi 4,037
	cain 4,2
	jrst %L1311
%L1313:
	ldb 4,[POINT 5,(010),20]
	movem 4,dsh_nodes_active
	move 1,011
	move 2,010
	pushj 17,dsh_exec_node
	setzm dsh_nodes_active
%L1305:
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
	jumpe 3,%L1325
%L1323:
	jumpe 013,%L1318
	move 1,012
	move 2,011
	move 3,010
	pushj 17,dsys_write_words
	jrst %L1319
%L1318:
	move 1,012
	move 2,011
	move 3,010
	pushj 17,dsys_read_words
%L1319:
	jumple 1,%L1321
	move 3,1
	tlc 3,0400000
	move 4,010
	tlc 4,0400000
	camg 3,4
	jrst %L1320
%L1321:
	seto 1,
	jrst %L1314
%L1320:
	add 011,1
	sub 010,1
	jumpn 010,%L1323
%L1325:
	movei 1,0
%L1314:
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
	jumpn 1,%L1328
	movei 4,0777777(017)
	skipn 010,(4)
	jrst %L1328
	cail 010,0
	cail 010,01021
	trna
	jrst %L1327
%L1328:
	movei 1,2
	jrst %L1326
%L1327:
	move 1,010
	pushj 17,dsh_heap_alloc
	move 011,1
	movei 1,2
	jumpe 011,%L1326
	movei 1,0
	move 2,011
	move 3,010
	movei 4,0
	pushj 17,ir59_transfer
	jumpn 1,%L1332
	movei 2,(017)
	movei 3,1
	pushj 17,dsys_read_words
	jumpn 1,%L1332
	move 1,011
	move 2,010
	pushj 17,pf62_validate
	jumpn 1,%L1332
	add 010,011
	subi 010,1
	move 1,012
	move 2,010
	pushj 17,ir60_run_records
	move 013,1
%L1332:
	move 1,011
	pushj 17,dsh_heap_free
	move 1,013
%L1326:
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
	jrst %L1341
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
	jumpe 011,%L1346
	move 1,013
	pushj 17,dsys_close
	move 4,011
	jrst %L1341
%L1346:
	move 1,013
	movei 2,0777777(017)
	movei 3,1
	movei 4,1
	pushj 17,ir59_transfer
	move 011,1
	jumpn 1,%L1349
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
%L1349:
	move 1,013
	pushj 17,dsys_close
	jumpe 011,%L1354
	move 1,014
	move 2,(015)
	move 3,2
	movei 4,1
	pushj 17,dsh_cancel_group
	movei 4,2
	jrst %L1341
%L1354:
	movem 016,(017)
	move 1,014
	move 2,(015)
	move 3,2
	movei 4,1
	pushj 17,dsh_publish_background
	move 4,1
%L1341:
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
	jumpn 1,%L1359
	movei 6,0777765(017)
	movem 6,0777774(017)
	skipe 2,(6)
	jrst %L1358
%L1359:
	movei 1,0176
	jrst %L1357
%L1358:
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
	jrst %L1413
%L1387:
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
	jrst %L1376
	pushj 17,dsys_pipe
	camn 1,[-1]
	jrst %L1415
	hlrz 016,1
	hrrz 013,1
%L1376:
	move 3,0777770(017)
	caige 3,0
	movei 3,0
	move 6,013
	jumpge 013,%L1379
	movei 6,1
%L1379:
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
	jumpn 1,%L1378
	skipge (010)
	jrst %L1415
	skipge 0777770(017)
	jrst %L1383
	move 1,0777770(017)
	pushj 17,dsys_close
%L1383:
	jumpl 013,%L1384
	move 1,013
	pushj 17,dsys_close
%L1384:
	movem 016,0777770(017)
	jumpn 014,%L1385
	move 015,(010)
	skipe 0777767(017)
	jrst %L1385
	skipn 0137(011)
	jrst %L1385
	skipn 0136(011)
	jrst %L1385
	move 1,011
	move 2,015
	movei 3,7
	pushj 17,dsh_tty_give
%L1385:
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
	jrst %L1387
%L1413:
	skipn 0777767(017)
	jrst %L1388
	move 7,0777772(017)
	movem 7,(017)
	move 1,011
	move 2,015
	move 3,0777771(017)
	movei 4,0777765(017)
	move 4,(4)
	pushj 17,dsh_publish_background
	jrst %L1357
%L1388:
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
	jrst %L1391
	movei 014,0
	move 010,011
%L1405:
	skipn 1,0110(010)
	jrst %L1394
	move 7,(1)
	came 7,015
	jrst %L1394
	addi 1,4
	move 2,0777772(017)
	pushj 17,dsh_s6_copy
	skipn 0137(011)
	jrst %L1391
	skipn 0136(011)
	jrst %L1391
	pushj 17,dsh_tty_mode
	move 2,1
	cain 1,017
	jrst %L1391
	move 1,0110(010)
	pushj 17,dsh_job_set_tty
	jrst %L1391
%L1394:
	addi 010,1
	addi 014,1
	cail 014,0
	cail 014,4
	trna
	jrst %L1405
%L1391:
	skipn 0137(011)
	jrst %L1411
	jrst %L1417
%L1415:
	movei 012,2
%L1378:
	skipge 0777770(017)
	jrst %L1407
	move 1,0777770(017)
	pushj 17,dsys_close
%L1407:
	jumpl 016,%L1408
	move 1,016
	pushj 17,dsys_close
%L1408:
	jumpl 013,%L1409
	move 1,013
	pushj 17,dsys_close
%L1409:
	jumpe 015,%L1410
	move 1,011
	move 2,015
	move 3,0777771(017)
	move 4,014
	pushj 17,dsh_cancel_group
%L1410:
	skipe 0777767(017)
	jrst %L1411
	skipn 0137(011)
	jrst %L1411
	skipn 0136(011)
	jrst %L1411
%L1417:
	move 1,011
	pushj 17,dsh_tty_take
%L1411:
	move 1,012
%L1357:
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
%L1419:
	move 1,011
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,010
	pushj 17,dsh_exec_node
	jumpn 013,%L1427
	jumpn 1,%L1418
	jrst %L1422
%L1427:
	jumpe 1,%L1418
%L1422:
	move 1,011
	movei 2,1
	pushj 17,pf62_child
	move 2,1
	move 1,010
	pushj 17,dsh_exec_node
	move 012,1
	skipe 0140(010)
	jrst %L1418
	skipn 0142(010)
	jrst %L1419
%L1418:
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
	jrst %L1428
%L1452:
	movei 013,0777751(017)
	move 1,012
	move 2,010
	move 3,013
	movei 4,0
	pushj 17,dsh_expand_record
	jumpn 1,%L1436
	move 1,012
	move 2,015
	move 3,013
	movei 4,0
	pushj 17,dsh_var_set
	jumpe 1,%L1435
%L1436:
	movei 1,2
	jrst %L1428
%L1435:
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
	jrst %L1428
	skipe 0142(012)
	jrst %L1428
	addi 014,1
	ldb 4,[POINT 5,(011),15]
	move 3,014
	tlc 3,0400000
	tlc 4,0400000
	camge 3,4
	jrst %L1452
%L1428:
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
	jrst %L1493
	move 1,2
	movei 2,0
	pushj 17,ir58_arg
	move 2,1
	movei 016,0777746(017)
	move 1,014
	move 3,016
	movei 4,0
	pushj 17,dsh_expand_record
	jumpe 1,%L1456
%L1493:
	seto 1,
	jrst %L1455
%L1494:
	move 1,010
	movei 2,0
	pushj 17,pf62_child
	movem 1,(015)
	jrst %L1495
%L1456:
	move 1,010
	movei 2,0
	pushj 17,pf62_child
	move 010,1
	jumpe 1,%L1489
%L1487:
	move 4,(010)
	andi 4,037
	caie 4,017
	jrst %L1493
	ldb 4,[POINT 10,(010),30]
	aos 011,010
	sub 011,4
	subi 010,1
	movei 012,0
	ldb 4,[POINT 5,(010),15]
	cail 4,0
	cail 4,1
	trna
	jrst %L1491
%L1486:
	movei 013,0777762(017)
	move 1,014
	move 2,011
	move 3,013
	movei 4,0777776(017)
	pushj 17,dsh_expand_record
	jumpn 1,%L1493
	move 6,0777762(017)
	movem 6,(017)
	move 1,016
	move 2,013
	movei 3,0777776(017)
	movei 4,0
	pushj 17,dsh_wild_match
	jumpn 1,%L1494
	move 1,011
	pushj 17,dsh_record_words
	add 011,1
	addi 012,1
	ldb 4,[POINT 5,(010),15]
	move 3,012
	tlc 3,0400000
	tlc 4,0400000
	camge 3,4
	jrst %L1486
%L1491:
	move 1,010
	movei 2,1
	pushj 17,pf62_child
	move 010,1
	jumpn 1,%L1487
%L1489:
	setzm (015)
%L1495:
	movei 1,0
%L1455:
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
%L1497:
	movei 3,2
	skipn 2,0777774(017)
	jrst %L1496
	move 4,(2)
	andi 4,037
	jumpl 4,%L1532
	caile 4,020
	jrst %L1532
	jrst @%L1533(4)
%L1533:
	.word	.1502
	.word	.1503
	.word	.1507
	.word	.1507
	.word	.1507
	.word	.1525
	.word	.1515
	.word	.1507
	.word	.1516
	.word	.1518
	.word	.1518
	.word	.1526
	.word	.1531
	.word	.1530
	.word	.1519
	.word	.1532
	.word	.1524
%L1502:
	movei 3,0
	jrst %L1496
%L1503:
	setzm (017)
	setzm 0777777(017)
	setzm 0777776(017)
	setzm 0777775(017)
	move 1,011
	movei 3,0
	movei 4,1
	pushj 17,dsh_exec_simple_node
	jrst %L1534
%L1507:
	move 1,0777774(017)
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,011
	pushj 17,dsh_exec_node
	move 2,1
	skipe 0140(011)
	jrst %L1509
	skipn 0142(011)
	jrst %L1508
%L1509:
	move 3,2
	jrst %L1496
%L1508:
	move 1,0777774(017)
	move 4,(1)
	andi 4,037
	caie 4,3
	jrst %L1510
	move 3,2
	jumpn 2,%L1496
%L1510:
	move 4,(1)
	andi 4,037
	caie 4,4
	jrst %L1511
	movei 3,0
	jumpe 2,%L1496
%L1511:
	move 4,(1)
	andi 4,037
	caie 4,7
	jrst %L1512
	jumpe 2,%L1512
	movei 2,2
	pushj 17,pf62_child
	movem 1,0777774(017)
	movei 3,0
	jumpe 1,%L1496
	jrst %L1497
%L1512:
	move 1,0777774(017)
	movei 2,1
	pushj 17,pf62_child
	movem 1,0777774(017)
	jrst %L1497
%L1515:
	move 1,0777774(017)
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,011
	pushj 17,dsh_exec_node
	skipe 1
	tdza 3,3
	movei 3,1
	jrst %L1496
%L1516:
	move 1,011
	move 2,0777774(017)
	pushj 17,dsh_exec_for
	jrst %L1534
%L1518:
	move 3,(2)
	andi 3,037
	movei 6,012
	came 3,6
	tdza 3,3
	movei 3,1
	move 1,011
	pushj 17,dsh_exec_loop
	jrst %L1534
%L1519:
	move 1,011
	move 2,0777774(017)
	movei 3,0777774(017)
	pushj 17,dsh_case_select
	movei 3,2
	jumpn 1,%L1496
	movei 3,0
	movei 4,0777774(017)
	skipn (4)
	jrst %L1496
	jrst %L1497
%L1524:
	movei 010,0777774(017)
	move 1,(010)
	movei 2,0
	pushj 17,pf62_child
	movem 1,(010)
	jrst %L1497
%L1525:
	move 1,011
	movei 4,0777774(017)
	move 2,(4)
	movei 3,0
	jrst %L1535
%L1526:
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
	jrst %L1528
	caie 4,1
	jrst %L1527
%L1528:
	move 1,011
	move 2,3
	movei 3,1
%L1535:
	pushj 17,dsh_exec_pipeline
	jrst %L1534
%L1527:
	caie 4,020
	jrst %L1531
	move 1,011
	pushj 17,dsh_exec_background_group
	jrst %L1534
%L1530:
	move 1,011
	movei 4,0777774(017)
	move 2,(4)
	pushj 17,dsh_define_function
%L1534:
	move 3,1
	jrst %L1496
%L1531:
	movei 3,0176
	jrst %L1496
%L1532:
	movei 3,2
%L1496:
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
	jrst %L1549
%L1547:
	move 1,011
	pushj 17,dsh_record_kw
	move 012,1
	move 1,011
	pushj 17,dsh_record_words
	add 011,1
	cail 012,1
	cail 012,010
	jrst %L1543
	aoja 010,%L1540
%L1543:
	cail 012,010
	cail 012,014
	jrst %L1540
	hrroi 1,0777772
	sojl 010,%L1537	; decrement_and_branch_until_zero
%L1540:
	addi 013,1
	camge 013,014
	jrst %L1547
%L1549:
	movem 010,3(015)
	movei 1,0
%L1537:
	movei 0,010
	hrli 0,0777773(017)
	blt 0,015
	sub 017,[6,,6]
	popj 17,

	.globl	dsh_script_init
dsh_script_init:
	push 017,010
	move 010,1
	jumpe 1,%L1550
	move 1,(1)
	pushj 17,dsh_heap_free
	setzm (010)
	setzm 1(010)
	setzm 2(010)
	setzm 3(010)
%L1550:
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
	jrst %L1555
	hrroi 1,0777773
	cail 013,0
	cail 013,040
	jrst %L1554
	addi 013,1
%L1555:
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
	jumpn 1,%L1560
	movei 6,0777771(017)
	movem 6,0777776(017)
	skipe (6)
	jrst %L1559
%L1560:
	move 1,012
	jrst %L1554
%L1559:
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
	jumpn 1,%L1562
	move 1,015
	pushj 17,dsh_heap_alloc
	move 010,1
	hrroi 1,0777773
	jumpe 010,%L1554
	caml 012,011
	jrst %L1562
	move 2,010
	move 3,016
	move 4,011
%L1570:
	move 6,(3)
	movem 6,(2)
	addi 3,1
	addi 2,1
	sojn 4,%L1570	; decrement_and_branch_until_zero
%L1562:
	jumpe 013,%L1571
	move 4,010
	add 4,011
	movsi 6,2
	movem 6,(4)
	addi 011,1
%L1571:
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
	jumpn 1,%L1577
	movei 4,0777773(017)
	move 4,(4)
	move 6,0777776(017)
	came 4,(6)
	jrst %L1577
	move 011,(011)
	move 6,0777775(017)
	camn 011,(6)
	jrst %L1576
%L1577:
	camn 010,016
	jrst %L1578
	move 1,010
	pushj 17,dsh_heap_free
	jrst %L1579
%L1578:
	move 1,010
	move 2,1(014)
	pushj 17,dsh_heap_trim
%L1579:
	skipe 1,012
	jrst %L1554
	seto 1,
	jrst %L1554
%L1576:
	camn 010,016
	jrst %L1581
	move 1,016
	pushj 17,dsh_heap_free
%L1581:
	movem 010,(014)
	move 6,0777776(017)
	add 013,(6)
	movem 013,2(014)
	movem 015,1(014)
	movei 1,0
%L1554:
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
	jrst %L1585
	move 1,012
	pushj 17,dsh_script_init
	setzb 1,(016)
	jrst %L1584
%L1585:
	move 014,dsh_nodes_active
	hrroi 1,0777773
	cail 014,0
	cail 014,020
	jrst %L1584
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
	jumpe 1,%L1589
	skipn 4,1(012)
	jrst %L1612
	move 3,010
	add 3,011
	add 3,4
	add 4,011
	move 2,011
%L1595:
	subi 3,1
	subi 4,1
	move 6,(4)
	movem 6,(3)
	came 4,2
	jrst %L1595
%L1612:
	move 015,011
	add 015,010
	setzm (012)
	jrst %L1597
%L1589:
	move 1,013
	pushj 17,dsh_heap_alloc
	move 011,1
	hrroi 1,0777773
	jumpe 011,%L1584
%L1597:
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
	jumpn 013,%L1606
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
%L1606:
	move 1,011
	pushj 17,dsh_heap_free
	move 1,013
%L1584:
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
	jumpe 1,%L1615
	jumpe 010,%L1615
	jumpe 3,%L1615
	jumpe 4,%L1615
	jumpn 015,%L1614
%L1615:
	seto 4,
	jrst %L1613
%L1614:
	setzm (015)
	move 6,0134(1)
	movem 6,(4)
	move 011,2(010)
	move 014,1(010)
	move 1,010
	pushj 17,dsh_script_append
	move 4,1
	jumpn 1,%L1613
	came 011,2(010)
	jrst %L1617
	skipe 4,3(010)
	movei 4,1
	movem 4,(015)
	jrst %L1623
%L1617:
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
	jumpn 1,%L1613
	skipn 3(010)
	jrst %L1622
	movei 6,1
	movem 6,(015)
%L1623:
	movei 4,0
	jrst %L1613
%L1622:
	move 1,013
	move 2,010
	move 3,012
	pushj 17,dsh_script_execute
	move 4,1
%L1613:
	move 1,4
	movei 0,010
	hrli 0,0777773(017)
	blt 0,015
	sub 017,[6,,6]
	popj 17,

	.globl	dsh_script_finish
dsh_script_finish:
	jumpe 1,%L1626
	jumpe 2,%L1626
	jumpn 3,%L1625
%L1626:
	seto 4,
	jrst %L1624
%L1625:
	hrroi 4,0777772
	skipn 3(2)
	jrst dsh_script_execute
%L1624:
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
	jumpn 1,%L1629
	move 1,012
	move 2,011
	movei 3,(017)
	pushj 17,dsh_script_execute
	move 010,1
%L1629:
	move 1,011
	pushj 17,dsh_script_init
	jumpn 010,%L1632
	movei 4,(017)
	move 1,(4)
	jrst %L1628
%L1632:
	movei 1,2
	move 2,[POINT 9,%LLC6,8]
	pushj 17,u_puts
	movei 1,2
	pushj 17,u_crlf
	movei 1,2
%L1628:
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
