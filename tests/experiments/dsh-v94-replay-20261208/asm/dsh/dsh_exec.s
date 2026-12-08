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
	add 017,[4,,4]
	movei 0,0777775(017)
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
	move 013,0133(1)
	move 011,0131(1)
	move 012,0132(1)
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
	movem 012,0132(010)
	movem 013,0133(010)
%L74:
	movei 0,010
	hrli 0,0777775(017)
	blt 0,013
	sub 017,[4,,4]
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
	jumpl 012,%L386
	caile 012,020
	jrst %L386
	jrst @%L387(012)
%L387:
	.word	.141
	.word	.148
	.word	.151
	.word	.195
	.word	.204
	.word	.253
	.word	.262
	.word	.273
	.word	.386
	.word	.386
	.word	.141
	.word	.307
	.word	.310
	.word	.310
	.word	.310
	.word	.311
	.word	.372
%L141:
	camle 4,[-0377777777776]
	jrst %L374
	caie 012,012
	jrst %L142
	skipn 0144(013)
	jrst %L374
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
	jrst %L395
%L147:
	movei 6,1
	movem 6,0140(013)
	movem 1,0141(013)
	jrst %L383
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
	jumpn 1,%L374
	movei 010,0777746(017)
	move 1,010
	move 2,2(014)
	pushj 17,dsh_s6_from_counted
	jumpn 1,%L374
	move 1,013
	move 2,011
	move 3,010
	jrst %L398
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
	jrst %L374
	movei 010,0777732(017)
	move 1,010
	move 2,3
	pushj 17,dsh_s6_from_counted
	jumpn 1,%L374
	move 1,013
	move 2,010
	pushj 17,dsh_var_unset
	jrst %L397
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
	jumpe 1,%L374
	movei 010,0777732(017)
	movei 011,0777746(017)
	move 1,014
	move 3,010
	move 4,011
	pushj 17,dsh_split_assignment
	jumpn 1,%L374
	movei 6,4
	came 012,6
	tdza 4,4
	movei 4,1
	move 1,013
	move 2,010
	move 3,011
	jrst %L396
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
	jrst %L396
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
	jrst %L374
	move 1,3
	movei 2,0777777(017)
	pushj 17,dsh_parse_octal
	jumpn 1,%L374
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
	jumpe 2,%L383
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
	jrst %L383
%L273:
	caie 2,2
	jrst %L374
	movei 011,0777732(017)
	move 1,011
	move 2,3
	pushj 17,dsh_s6_from_counted
	jumpn 1,%L374
	movei 1,030
	movei 2,0
	pushj 17,dsys_procctl
	jumpge 1,%L278
	movei 2,0777746(017)
	addi 2,1
	movei 1,0
	movei 3,013
	pushj 17,u_text_getpacked_fd
	movei 6,1
	cail 1,0
	cail 1,0101
	jrst %L135
	movem 1,0777746(017)
	jrst %L286
%L278:
	movei 010,0777746(017)
	move 1,010
	pushj 17,dsh_s6_clear
%L289:
	movei 1,0
	pushj 17,dsys_readchar
	move 2,1
	movei 6,1
	jumpl 1,%L135
	cain 1,015
	jrst %L286
	cain 1,012
	jrst %L286
	cail 1,0141
	cail 1,0173
	jrst %L295
	subi 2,040
%L295:
	cail 2,040
	cail 2,0140
	jrst %L289
	move 1,010
	pushj 17,dsh_s6_append
	movei 6,1
	jumpn 1,%L135
	jrst %L289
%L286:
	move 1,013
	move 2,011
	movei 3,0777746(017)
%L398:
	movei 4,0
%L396:
	pushj 17,dsh_var_set
%L397:
	skipe 6,1
	movei 6,1
	jrst %L135
%L307:
	move 1,013
	pushj 17,dsh_builtin_jobs
	jrst %L395
%L310:
	move 1,013
	move 4,012
	pushj 17,dsh_builtin_job_control
%L395:
	move 6,1
	jrst %L135
%L311:
	caie 2,1
	jrst %L312
	movei 011,0
	move 010,013
%L326:
	skipn 2,0100(010)
	jrst %L315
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
%L315:
	addi 010,1
	addi 011,1
	movei 6,0
	cail 011,0
	cail 011,010
	jrst %L135
	jrst %L326
%L312:
	caie 2,2
	jrst %L374
	movei 010,0777762(017)
	move 1,010
	move 2,3
	pushj 17,dsh_s6_from_counted
	jumpn 1,%L374
	move 1,010
	pushj 17,dsh_find_equal
	move 2,1
	jumple 1,%L374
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
	jrst %L350
	movei 011,0
	move 3,013
	addi 3,0100
%L356:
	move 4,(3)
	addi 3,1
	jumpe 4,%L352
	addi 011,1
	cail 011,0
	cail 011,010
	trna
	jrst %L356
%L352:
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
%L350:
	move 010,013
	add 010,011
	move 1,0100(010)
	move 2,012
	pushj 17,dsh_s6_copy
	move 1,0100(010)
	addi 1,014
	move 2,014
	pushj 17,dsh_s6_copy
	jrst %L383
%L372:
	caie 2,2
	jrst %L374
	movei 010,0777732(017)
	move 1,010
	move 2,3
	pushj 17,dsh_s6_from_counted
	jumpe 1,%L373
%L374:
	movei 6,2
	jrst %L135
%L373:
	move 1,013
	move 2,010
	pushj 17,dsh_alias_find
	move 011,1
	cain 1,010
	jrst %L383
	move 010,013
	add 010,1
	move 1,0100(010)
	pushj 17,dsh_heap_free
	setzm 0100(010)
%L383:
	movei 6,0
	jrst %L135
%L386:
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
	move 2,1
	movei 1,1
	jumpl 2,%L399
	jrst %L400
%L424:
	movei 010,1
	jrst %L404
%L425:
	movei 010,2
	jrst %L404
%L400:
	movei 013,0777753(017)
	move 1,013
	pushj 17,u_text_open_fd
	move 1,012
	pushj 17,dsh_script_init
	setzb 010,0777777(017)
%L403:
	move 1,013
	pushj 17,dsh_read_line
	camn 1,[-1]
	jrst %L404
	jumpl 1,%L424
	setzm 0777776(017)
	movei 4,0777776(017)
	movem 4,(017)
	move 1,011
	move 2,012
	movei 3,dsh_transient_v43
	movei 4,0777777(017)
	pushj 17,dsh_script_feed
	move 010,1
	jumpn 1,%L425
	movei 4,0777777(017)
	move 4,(4)
	movem 4,0134(011)
	skipn 0140(011)
	jrst %L403
%L404:
	jumpn 010,%L417
	skipe 0140(011)
	jrst %L417
	move 1,011
	move 2,012
	movei 3,0777777(017)
	pushj 17,dsh_script_finish
	jumpn 1,%L420
	movei 4,0777777(017)
	move 010,(4)
	jrst %L417
%L420:
	movei 010,2
%L417:
	move 1,012
	pushj 17,dsh_script_init
	move 1,013
	pushj 17,u_text_close
	move 1,010
%L399:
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
	jumpn 1,%L445
	move 1,010
	movei 2,dsh_transient_v43
	pop 017,010
	jrst dsh_execute_counted_file
%L445:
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
	jrst %L447
	camle 010,014
	jrst %L449
	add 012,(011)
	move 1,013
	move 2,012
	pushj 17,dsh_record_copy
%L449:
	movem 010,(011)
	movei 1,0
%L447:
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
	jrst %L452
	camle 010,2
	jrst %L454
	add 5,(011)
	move 2,5
	pushj 17,dsh_s6_pack
	seto 4,
	jumpn 1,%L452
%L454:
	movem 010,(011)
	movei 4,0
%L452:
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
	jrst %L461
	caile 3,0100
	jrst %L461
	caig 5,0146
	jumpn 4,%L460
%L461:
	seto 1,
	jrst %L457
%L460:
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
	jrst %L457
	camle 013,016
	jrst %L463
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
%L463:
	movem 013,(015)
	movei 1,0
%L457:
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
	jumpn 1,%L467
	movei 012,0
	caml 012,016
	jrst %L498
	move 010,0777766(017)
%L478:
	move 1,011
	move 2,013
	movei 3,(017)
	move 4,(010)
	addi 010,1
	pushj 17,dsh_append_record
	seto 4,
	jumpn 1,%L467
	addi 012,1
	camge 012,016
	jrst %L478
%L498:
	setzb 014,012
	move 010,015
%L490:
	move 4,(010)
	and 4,[0200000000000]
	jumpe 4,%L481
	move 1,011
	move 2,013
	movei 3,(017)
	move 4,010
	pushj 17,dsh_append_env_record
	seto 4,
	jumpn 1,%L467
	addi 014,1
%L481:
	addi 010,1
	addi 012,1
	caig 012,077
	jrst %L490
	movei 1,(017)
	move 2,(017)
	addi 2,3
	seto 4,
	caile 2,0300
	jrst %L467
	move 4,2
	camle 2,013
	jrst %L467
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
%L467:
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
	jumpl 1,%L503
	cail 1,0
	cail 1,061
	trna
	jrst %L508
	pushj 17,dsh_heap_alloc
	move 011,1
	movei 4,2
	jumpe 1,%L503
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
	jrst %L508
	move 1,011
	pushj 17,dsh_heap_free
	movei 4,2
	jrst %L503
%L508:
	move 1,011
	pushj 17,dsys_run
	move 010,1
	camn 011,[dsh_transient_v43]
	jrst %L512
	move 1,011
	pushj 17,dsh_heap_free
%L512:
	jumpge 010,%L516
	move 1,012
	movei 2,dsh_transient_v43
	movei 3,022
	pushj 17,dsh_s6_pack
	jumpn 1,%L517
	movei 1,dsh_transient_v43
	movei 2,0777764(017)
	pushj 17,dsys_stat
	movei 4,0176
	jumpe 1,%L503
%L517:
	movei 4,0177
	jrst %L503
%L516:
	skipn 0777747(017)
	jrst %L525
	move 6,0777747(017)
	movem 010,(6)
%L525:
	movei 4,0
%L503:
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
	jumpn 1,%L526
	skipn (010)
	jrst %L528
	move 2,(010)
	subi 2,1
	move 1,010
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L528
	move 1,010
	movei 2,057
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L526
%L528:
	move 1,010
	move 2,0777776(017)
	pushj 17,dsh_s6_append_s6
	move 4,1
%L526:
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
	jrst %L546
%L544:
	camn 010,(011)
	jrst %L538
	move 1,011
	move 2,010
	pushj 17,dsh_s6_get
	caie 1,072
	jrst %L536
%L538:
	movei 013,0777760(017)
	move 6,0777747(017)
	movem 6,(017)
	move 1,013
	move 2,011
	move 3,012
	move 4,010
	pushj 17,dsh_make_path
	movei 4,2
	jumpn 1,%L533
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
	jrst %L533
	move 012,010
	addi 012,1
%L536:
	addi 010,1
	camg 010,(011)
	jrst %L544
%L546:
	movei 4,0177
%L533:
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
	jrst %L557
%L553:
	move 1,011
	move 2,010
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L558
	addi 010,1
	camge 010,(011)
	jrst %L553
%L557:
	move 1,012
	pushj 17,dsh_path_value
	move 2,1
	movei 1,0177
	jumpe 2,%L547
	jrst %L555
%L558:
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
	jrst %L547
%L555:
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
%L547:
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
	jrst %L559
	movei 1,014
	move 2,011
	pop 017,011
	pop 017,010
	jrst dsys_procctl
%L559:
	pop 017,011
	pop 017,010
	popj 17,

dsh_tty_take:
	push 017,010
	move 010,1
	skipn 0136(1)
	jrst %L562
	movei 1,014
	move 2,0135(010)
	pushj 17,dsys_procctl
%L562:
	skipn 0137(010)
	jrst %L561
	movei 1,027
	movei 2,0
	pop 017,010
	jrst dsys_procctl
%L561:
	pop 017,010
	popj 17,

dsh_tty_mode:
	movei 1,026
	movei 2,0
	pushj 17,dsys_procctl
	move 4,1
	andi 4,7
	jumpge 1,%L566
	movei 4,017
%L566:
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
	jumpn 1,%L567
	skipn 0137(012)
	jrst %L570
	move 1,012
	move 2,(011)
	movei 3,7
	pushj 17,dsh_tty_give
%L570:
	move 1,(011)
	movei 2,0777773(017)
	movei 3,0
	pushj 17,dsys_wait
	move 010,1
	movei 013,017
	came 1,(011)
	jrst %L572
	skipn 0136(012)
	jrst %L572
	pushj 17,dsh_tty_mode
	move 013,1
%L572:
	skipn 0137(012)
	jrst %L573
	move 1,012
	pushj 17,dsh_tty_take
%L573:
	movei 1,2
	came 010,(011)
	jrst %L567
	movei 1,0777773(017)
	ldb 011,[POINT 2,(1),17]
	caie 011,1
	jrst %L575
	hrrz 1,(1)
	jrst %L567
%L575:
	caie 011,2
	jrst %L576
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
	jrst %L567
%L576:
	movei 1,2
%L567:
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
	jrst %L589
%L588:
	caml 010,0777767(017)
	jrst %L582
	move 1,(017)
	move 2,010
	pushj 17,dsh_s6_get
	move 011,1
	caie 1,052
	jrst %L583
	move 1,014
	move 2,010
	pushj 17,dsh_mask_test
	jumpn 1,%L583
	move 016,010
	addi 010,1
	move 015,012
	jrst %L579
%L583:
	caie 011,077
	jrst %L586
	move 1,014
	move 2,010
	pushj 17,dsh_mask_test
	jumpe 1,%L585
%L586:
	move 1,013
	move 2,012
	pushj 17,dsh_s6_get
	came 011,1
	jrst %L582
%L585:
	addi 010,1
	aoja 012,%L579
%L582:
	movei 1,0
	jumpl 016,%L578
	move 010,016
	addi 010,1
	aos 012,015
%L579:
	camge 012,(013)
	jrst %L588
	jrst %L589
%L593:
	addi 010,1
%L589:
	caml 010,0777767(017)
	jrst %L590
	move 1,(017)
	move 2,010
	pushj 17,dsh_s6_get
	caie 1,052
	jrst %L590
	move 1,014
	move 2,010
	pushj 17,dsh_mask_test
	jumpe 1,%L593
%L590:
	came 010,0777767(017)
	tdza 1,1
	movei 1,1
%L578:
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
	jrst %L599
	movei 010,0777765(017)
	move 1,010
	move 2,4(2)
	pushj 17,dsh_s6_from_counted
	move 1,010
	move 2,[POINT 9,%LLC0,8]
	pushj 17,dsh_s6_eq_text
	movei 4,0
	jumpn 1,%L599
	move 1,011
	move 2,010
	pushj 17,dsh_alias_find
	move 010,1
	movei 4,0
	cain 1,010
	jrst %L599
	add 011,1
	move 011,0100(011)
	addi 011,014
	move 1,012
	movei 2,0
	pushj 17,dsh_argv_erase
	skipg 3(012)
	jrst %L663
	move 3,013
	move 010,3(012)
%L631:
	move 4,3(3)
	move 6,2(3)
	movem 6,(3)
	movem 4,1(3)
	addi 3,2
	sojn 010,%L631	; decrement_and_branch_until_zero
%L663:
	setzb 015,010
	caml 010,(011)
	jrst %L665
	move 014,013
%L659:
	movei 016,0777765(017)
	move 1,016
	pushj 17,dsh_s6_clear
	caml 015,(011)
	jrst %L638
%L644:
	move 2,015
	addi 015,1
	move 1,011
	pushj 17,dsh_s6_get
	move 2,1
	cain 1,040
	jrst %L638
	move 1,016
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L599
	camge 015,(011)
	jrst %L644
%L638:
	skipn 0777765(017)
	jrst %L632
	move 1,012
	move 2,010
	movei 3,0777765(017)
	pushj 17,dsh_argv_insert
	seto 4,
	jumpn 1,%L599
	move 2,3(012)
	subi 2,1
	camg 2,010
	jrst %L668
	move 1,2
	lsh 1,1
	add 1,013
%L656:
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
	jrst %L656
%L668:
	move 1,014
	addi 014,2
	addi 010,1
	pushj 17,dsh_mask_clear
%L632:
	camge 015,(011)
	jrst %L659
%L665:
	skipe 4,010
	movei 4,1
	subi 4,1
%L599:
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
	jrst %L680
%L678:
	move 1,010
	move 2,011
	pushj 17,dsh_record_get
	cain 1,052
	jrst %L677
	caie 1,077
	jrst %L674
%L677:
	move 1,012
	move 2,011
	pushj 17,dsh_mask_test
	movei 4,1
	jumpe 1,%L671
%L674:
	addi 011,1
	hrrz 4,(010)
	move 3,011
	tlc 3,0400000
	tlc 4,0400000
	camge 3,4
	jrst %L678
%L680:
	movei 4,0
%L671:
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
	jrst %L682
	movei 4,(010)
	hrl 4,2
	blt 4,013(010)
%L682:
	skipn 4,(1)
	jrst %L684
	caie 4,1
	jrst %L685
	movei 2,0
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L684
%L685:
	move 1,010
	movei 2,057
	pushj 17,dsh_s6_append
	jumpn 1,%L686
%L684:
	move 1,010
	move 2,011
	pop 017,011
	pop 017,010
	jrst dsh_s6_append_s6
%L686:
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
%L690:
	jrst %L691
%L695:
	addi 011,1
%L691:
	caml 011,(012)
	jrst %L758
	move 1,012
	move 2,011
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L695
	camge 011,(012)
	jrst %L696
%L758:
	skipn 0777660(017)
	jrst %L697
	movei 010,0777752(017)
	move 1,014
	move 2,010
	movei 3,022
	pushj 17,dsh_s6_pack
	jumpn 1,%L764
	move 1,010
	movei 2,0777743(017)
	pushj 17,dsys_stat
	jumpn 1,%L764
%L697:
	move 1,0777657(017)
	move 6,0777656(017)
	move 2,(6)
	move 3,014
	pushj 17,dsh_argv_insert
	seto 4,
	jumpn 1,%L687
	move 6,0777656(017)
	aos (6)
	jrst %L764
%L696:
	move 016,011
	movei 010,0
	caml 011,(012)
	jrst %L705
%L710:
	move 1,012
	move 2,011
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L705
	cain 1,052
	jrst %L709
	caie 1,077
	jrst %L708
%L709:
	move 1,0777774(017)
	move 2,011
	pushj 17,dsh_mask_test
	jumpn 1,%L708
	movei 010,1
%L708:
	addi 011,1
	camge 011,(012)
	jrst %L710
%L705:
	jumpn 010,%L711
	skipn 4,0777721(017)
	jrst %L712
	caie 4,1
	jrst %L713
	movei 1,0777721(017)
	movei 2,0
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L712
%L713:
	movei 1,0777721(017)
	movei 2,057
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L687
%L712:
	move 010,016
	caml 016,011
	jrst %L691
%L723:
	move 1,012
	move 2,010
	pushj 17,dsh_s6_get
	move 2,1
	movei 1,0777721(017)
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L687
	addi 010,1
	camge 010,011
	jrst %L723
	jrst %L691
%L711:
	skipe (014)
	jrst %L724
	movei 6,1
	movem 6,0777752(017)
	movsi 6,0160000
	movem 6,0777753(017)
	jrst %L725
%L724:
	move 1,014
	movei 2,0777752(017)
	movei 3,022
	pushj 17,dsh_s6_pack
	movei 4,0
	jumpn 1,%L687
%L725:
	movei 6,0777752(017)
	movem 6,0777775(017)
	move 1,6
	movei 2,0
	pushj 17,dsys_open
	move 013,1
	movei 4,0
	jumpl 1,%L687
%L730:
	move 1,013
	movei 2,0777735(017)
	pushj 17,dsys_dirread
	jumple 1,%L731
	move 4,0777735(017)
	cail 4,0
	cail 4,031
	jrst %L730
	movem 4,0777752(017)
	movei 010,0
%L740:
	movei 3,0777671(017)
	add 3,010
	move 4,045(3)
	movem 4,062(3)
	addi 010,1
	caig 010,3
	jrst %L740
	movei 010,0777705(017)
	move 1,010
	move 2,0777775(017)
	pushj 17,dsh_s6_from_counted
	jumpn 1,%L730
	movem 011,(017)
	move 1,010
	move 2,012
	move 3,0777774(017)
	move 4,016
	pushj 17,dsh_wild_match
	jumpe 1,%L730
	movei 015,0777671(017)
	move 1,015
	move 2,014
	move 3,010
	pushj 17,dsh_path_join
	jumpn 1,%L749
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
	jumpe 1,%L730
%L749:
	move 1,013
	pushj 17,dsys_close
	seto 4,
	jrst %L687
%L731:
	move 1,013
	pushj 17,dsys_close
%L764:
	movei 4,0
%L687:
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
	jrst %L804
	move 012,2
	move 015,2
%L802:
	move 4,011
	add 4,0777772(017)
	move 1,4(4)
	move 2,012
	pushj 17,dsh_has_wild
	jumpn 1,%L770
	aos 0777772(017)
	jrst %L768
%L770:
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
	jrst %L781
	move 1,016
	movei 2,0
	pushj 17,dsh_s6_get
	caie 1,057
	jrst %L781
	move 1,013
	movei 2,057
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L765
	movei 6,1
	movem 6,0777775(017)
%L781:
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
	jumpn 1,%L765
	move 2,(010)
	came 2,014
	jrst %L768
	move 1,011
	move 3,016
	pushj 17,dsh_argv_insert
	seto 4,
	jumpn 1,%L765
	aos (010)
%L768:
	addi 015,2
	addi 012,2
	aos 6,0777773(017)
	camge 6,0777774(017)
	jrst %L802
%L804:
	movei 4,0
%L765:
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
	jumpl 1,%L806
	movei 2,0
	pushj 17,dsys_dup2
	move 1,011
	pushj 17,dsys_close
%L806:
	jumpl 010,%L805
	move 1,010
	movei 2,1
	pushj 17,dsys_dup2
	move 1,010
	pop 017,011
	pop 017,010
	jrst dsys_close
%L805:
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
	jumpe 1,%L809
	movei 1,0
	pushj 17,dsys_dup
	movem 1,(011)
	jumpl 1,%L812
	move 1,012
	movei 2,0
	pushj 17,dsys_dup2
	jumpl 1,%L812
%L809:
	cain 013,1
	jrst %L813
	movei 1,1
	pushj 17,dsys_dup
	movem 1,(010)
	jumpl 1,%L812
	move 1,013
	movei 2,1
	pushj 17,dsys_dup2
	jumpl 1,%L812
%L813:
	movei 1,0
	jrst %L808
%L812:
	move 1,(011)
	move 2,(010)
	pushj 17,dsh_builtin_fds_restore
	setom (010)
	setom (011)
	seto 1,
%L808:
	movei 0,010
	hrli 0,0777775(017)
	blt 0,013
	sub 017,[4,,4]
	popj 17,

dsh_plain_record:
	push 017,010
	push 017,011
	move 011,1
	move 010,2
	pushj 17,dsh_record_copy
	move 011,(011)
	hrrzm 011,(010)
	pop 017,011
	pop 017,010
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
	jrst %L818
	move 1,2
	movei 2,dsh_transient_v43
	pushj 17,dsh_plain_record
	movei 1,dsh_transient_v43
	movei 2,0
	pushj 17,dsys_open
	move 011,1
	seto 1,
	jumpl 011,%L817
	move 1,010
	pushj 17,dsh_record_words
	add 010,1
%L818:
	trnn 013,2
	jrst %L827
	move 1,010
	movei 2,dsh_transient_v43
	pushj 17,dsh_plain_record
	movei 2,015
	trnn 013,4
	movei 2,031
	movei 1,dsh_transient_v43
	pushj 17,dsys_open
	move 012,1
	jumpge 1,%L827
	camn 011,014
	jrst %L837
	move 1,011
	pushj 17,dsys_close
%L837:
	seto 1,
	jrst %L817
%L827:
	movem 011,@0777772(017)
	movem 012,@0777771(017)
	movei 1,0
%L817:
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
	jrst %L839
	came 4,2
	pushj 17,dsys_close
%L839:
	trnn 010,2
	jrst %L838
	camn 012,011
	jrst %L838
	move 1,012
	pushj 17,dsys_close
%L838:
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
	jumpe 2,%L847
	movei 6,capture%4
	movem 6,0777772(017)
	movem 2,0777773(017)
	movei 6,3
	jrst %L848
%L847:
	movei 6,2
%L848:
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
	move 1,2
	move 013,3
	hrrz 4,(2)
	cail 4,0
	cail 4,0101
	jrst %L887
	move 4,(2)
	lsh 4,-027
	jumpn 4,%L887
	movei 011,0777762(017)
	move 2,011
	pushj 17,dsh_plain_record
	pushj 17,dsys_pipe
	movei 3,2
	camn 1,[-1]
	jrst %L850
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
	jumpe 011,%L858
	move 1,012
	pushj 17,dsys_close
	move 3,011
	jrst %L850
%L858:
	move 1,013
	pushj 17,dsh_s6_clear
	setzb 010,011
	movei 014,0777737(017)
	move 1,014
	move 2,012
	pushj 17,u_text_open_fd
	jrst %L861
%L880:
	jumpn 010,%L861
	jumpe 011,%L870
%L874:
	move 1,013
	movei 2,040
	pushj 17,dsh_s6_append
	jumpe 1,%L873
	movei 010,1
%L873:
	soje 011,%L870	; decrement_and_branch_until_zero
	jumpe 010,%L874
	jrst %L875
%L870:
	jumpn 010,%L875
	move 1,013
	move 2,012
	pushj 17,dsh_s6_append_record
	jumpe 1,%L875
	movei 010,1
%L875:
	addi 011,1
%L861:
	movei 012,0777762(017)
	move 1,014
	move 2,012
	movei 3,014
	pushj 17,u_text_gets6
	jumpge 1,%L880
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
	jrst %L887
	jumpn 010,%L887
	movei 3,0777777(017)
	ldb 4,[POINT 2,(3),17]
	caie 4,1
	jrst %L887
	hrrz 4,(3)
	movei 3,0
	jumpe 4,%L850
%L887:
	movei 3,2
%L850:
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
	jrst %L889
	movei 011,0
	caml 011,013
	jrst %L929
%L920:
	trnn 012,010
	jrst %L896
	move 4,012
	lsh 4,-010
	andi 4,037
	came 011,4
	jrst %L896
	move 1,015
	move 2,010
	movei 3,0777765(017)
	pushj 17,dsh_capture_subst
	jumpn 1,%L931
	movei 1,0777705(017)
	move 4,011
	lsh 4,1
	add 1,4
	pushj 17,dsh_mask_clear
	jrst %L904
%L896:
	movei 4,0777705(017)
	move 3,011
	lsh 3,1
	add 4,3
	move 1,015
	move 2,010
	movei 3,0777765(017)
	pushj 17,dsh_expand_record
	jumpn 1,%L931
%L904:
	move 1,010
	pushj 17,dsh_record_words
	add 010,1
	move 1,014
	move 2,3(014)
	movei 3,0777765(017)
	pushj 17,dsh_argv_insert
	seto 4,
	jumpn 1,%L889
	addi 011,1
	camge 011,013
	jrst %L920
%L929:
	movem 010,(016)
	movei 010,0777705(017)
	move 1,015
	move 2,014
	move 3,010
	pushj 17,dsh_alias_expand
	seto 4,
	jumpn 1,%L889
	jrst %L921
%L931:
	seto 4,
	jrst %L889
%L921:
	move 1,014
	move 2,010
	pushj 17,dsh_glob_argv
	move 4,1
%L889:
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
	jumpn 4,%L933
	movei 010,0777751(017)
	movei 011,0777765(017)
	move 3,010
	move 4,011
	pushj 17,dsh_split_assignment
	movei 6,2
	jumpn 1,%L933
	move 1,012
	move 2,010
	move 3,011
	movei 4,0
	pushj 17,dsh_var_set
	skipe 6,1
	movei 6,1
%L933:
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
	add 017,[036,,036]
	movem 016,0777743(017)
	movei 0,0777744(017)
	hrli 0,010
	blt 0,0777751(017)
	move 013,1
	movem 2,0777772(017)
	movem 3,0777773(017)
	move 012,4
	move 010,0777736(017)
	jumpn 4,%L949
	movei 1,0176
	jumpn 010,%L995
	movei 1,0
	jrst %L995
%L949:
	movei 014,0777752(017)
	move 1,014
	move 6,0777741(017)
	move 2,(6)
	pushj 17,dsh_s6_from_counted
	movei 4,2
	jumpn 1,%L948
	move 1,014
	pushj 17,dsh_builtin_id
	move 011,1
	came 1,[-1]
	jrst %L957
	move 1,014
	pushj 17,dsh_find_function
	move 2,1
	jumpe 1,%L960
	movei 4,0176
	jumpn 010,%L948
	move 1,013
	move 3,012
	move 4,0777741(017)
	pushj 17,dsh_exec_function
	jrst %L995
%L960:
	caie 012,1
	jrst %L957
	move 1,014
	pushj 17,dsh_find_equal
	move 3,1
	jumple 1,%L957
	move 1,013
	move 2,014
	move 4,010
	pushj 17,dsh_exec_assignment
%L995:
	move 4,1
	jrst %L948
%L957:
	movei 015,0777766(017)
	movem 015,(017)
	movei 016,0777767(017)
	movem 016,0777777(017)
	move 1,0777772(017)
	move 2,0777773(017)
	move 3,0777740(017)
	move 4,0777737(017)
	pushj 17,dsh_open_node_fds
	movei 4,1
	jumpn 1,%L948
	jumpe 010,%L970
	movei 010,0176
	came 011,[-1]
	jrst %L975
	move 015,(015)
	movem 015,(017)
	move 016,(016)
	movem 016,0777777(017)
	move 6,0777735(017)
	movem 6,0777776(017)
	move 6,0777734(017)
	movem 6,0777775(017)
	move 6,0777733(017)
	movem 6,0777774(017)
	move 1,013
	move 2,012
	move 3,0777741(017)
	move 4,014
	pushj 17,dsh_launch_external
	jrst %L994
%L970:
	move 1,(015)
	move 2,(016)
	movei 3,0777770(017)
	movei 4,0777771(017)
	pushj 17,dsh_builtin_fds
	movei 010,2
	jumpn 1,%L979
	seto 010,
	camn 011,[-1]
	jrst %L981
	cail 011,010
	cail 011,012
	jrst %L982
	move 1,013
	move 2,012
	move 3,0777741(017)
	pushj 17,dsh_builtin_source
	jrst %L993
%L982:
	move 1,013
	move 2,012
	move 3,0777741(017)
	move 4,011
	pushj 17,dsh_builtin_counted
%L993:
	move 010,1
%L981:
	movei 4,0777770(017)
	move 1,(4)
	movei 4,0777771(017)
	move 2,(4)
	pushj 17,dsh_builtin_fds_restore
%L979:
	jumpge 010,%L975
	move 015,(015)
	movem 015,(017)
	move 016,(016)
	movem 016,0777777(017)
	move 1,013
	move 2,012
	move 3,0777741(017)
	move 4,014
	pushj 17,dsh_run_external
%L994:
	move 010,1
%L975:
	movei 4,0777767(017)
	move 4,(4)
	movem 4,(017)
	move 1,0777772(017)
	move 2,0777740(017)
	move 3,0777737(017)
	movei 4,0777766(017)
	move 4,(4)
	pushj 17,dsh_close_node_fds
	caie 010,0177
	jrst %L987
	movei 1,2
	move 2,[POINT 9,%LLC1,8]
	pushj 17,u_puts
	movei 1,2
	movei 2,0777752(017)
	pushj 17,dsh_s6_put
	movei 1,2
	pushj 17,u_crlf
%L987:
	move 4,010
%L948:
	move 1,4
	move 016,0777743(017)
	movei 0,010
	hrli 0,0777744(017)
	blt 0,015
	sub 017,[036,,036]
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
	jumpn 1,%L1001
	move 4,011
	addi 4,034
	move 1,0777705(017)
	camn 1,4
	jrst %L1002
	move 2,0777706(017)
	pushj 17,dsh_heap_trim
%L1002:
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
%L1001:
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
%L1033:
	move 010,(4)
	addi 4,1
	jumpe 010,%L1029
	move 6,(010)
	came 6,015
	jrst %L1027
	jrst %L1026
%L1029:
	jumpge 3,%L1027
	move 3,013
%L1027:
	addi 013,1
	caig 013,3
	jrst %L1033
%L1026:
	caie 013,4
	jrst %L1034
	seto 1,
	jumpl 3,%L1024
	move 013,3
	movei 1,020
	pushj 17,dsh_heap_alloc
	move 010,1
	seto 1,
	jumpe 010,%L1024
	move 4,012
	add 4,013
	movem 010,0110(4)
	aos 0145(012)
	hrrz 011,0145(012)
	jumpn 014,%L1040
	move 1,010
	addi 1,4
	pushj 17,dsh_s6_clear
	jrst %L1040
%L1034:
	move 1,010
	pushj 17,dsh_job_serial
	move 011,1
%L1040:
	jumpn 011,%L1042
	aos 0145(012)
	hrrz 011,0145(012)
%L1042:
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
	jumpe 014,%L1043
	move 1,010
	addi 1,4
	move 2,014
	pushj 17,dsh_s6_copy
%L1043:
	move 1,013
%L1024:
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
	jumpe 4,%L1058
%L1056:
	move 1,012
	iori 1,0400
	movei 2,0777774(017)
	movei 3,0
	pushj 17,dsys_wait
	movei 4,2
	jumpl 1,%L1046
	movei 3,0777774(017)
	ldb 4,[POINT 2,(3),17]
	caie 4,1
	jrst %L1052
	subi 010,1
	came 1,013
	jrst %L1047
	hrrz 011,(3)
	jrst %L1047
%L1052:
	caie 4,2
	jrst %L1047
	skipn 0777764(017)
	jrst %L1055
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
	jumpl 1,%L1046
%L1055:
	movei 4,1
	jrst %L1046
%L1047:
	jumpn 010,%L1056
%L1058:
	move 4,011
%L1046:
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
	jrst %L1059
	setzm 0777776(017)
	caie 2,2
	jrst %L1061
	move 1,3
	movei 2,0
	pushj 17,dsh_record_get
	caie 1,045
	jrst %L1062
	move 1,010
	movei 2,1
	movei 3,0777776(017)
	pushj 17,dsh_parse_uint
	jumpn 1,%L1064
	movei 3,0777776(017)
	skipn 4,(3)
	jrst %L1064
	cail 4,0
	cail 4,5
	trna
	jrst %L1063
%L1064:
	hrroi 4,0777776
	jrst %L1059
%L1063:
	move 011,(3)
	subi 011,1
	move 015,4
	jrst %L1061
%L1062:
	move 1,010
	movei 2,0
	movei 3,0777776(017)
	pushj 17,dsh_parse_uint
	hrroi 4,0777776
	jumpn 1,%L1059
	jrst %L1067
%L1086:
	move 4,010
	jrst %L1059
%L1067:
	movei 6,1
	movem 6,(017)
%L1061:
	seto 013,
	movei 016,0
	move 010,011
	caml 011,015
	jrst %L1085
	add 012,011
	addi 012,0110
%L1083:
	move 011,(012)
	addi 012,1
	jumpe 011,%L1071
	skipn (017)
	jrst %L1073
	movei 4,0777776(017)
	move 6,(011)
	came 6,(4)
	jrst %L1071
%L1073:
	move 1,011
	pushj 17,dsh_job_state
	skipe 0777765(017)
	jrst %L1078
	cain 1,2
	jrst %L1071
%L1078:
	skipn 0777777(017)
	jrst %L1076
	caie 1,1
	jrst %L1071
%L1076:
	cain 014,2
	jrst %L1086
	move 1,011
	pushj 17,dsh_job_serial
	jumpl 013,%L1082
	camg 1,016
	jrst %L1071
%L1082:
	move 013,010
	move 016,1
%L1071:
	addi 010,1
	camge 010,015
	jrst %L1083
%L1085:
	move 4,013
%L1059:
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
	jrst %L1087
%L1089:
	move 1,(010)
	iori 1,0400
	movei 2,(017)
	movei 3,1
	pushj 17,dsys_wait
	jumple 1,%L1087
	movei 3,(017)
	ldb 4,[POINT 2,(3),17]
	caie 4,1
	jrst %L1095
	skipe 2(010)
	sos 2(010)
	came 1,1(010)
	jrst %L1097
	hrrz 2,(3)
	move 1,010
	pushj 17,dsh_job_set_status
%L1097:
	skipe 2(010)
	jrst %L1089
	move 1,010
	movei 2,2
	pushj 17,dsh_job_set_state
	jrst %L1087
%L1095:
	caie 4,2
	jrst %L1100
	move 1,010
	movei 2,1
	jrst %L1103
%L1100:
	caie 4,3
	jrst %L1089
	move 1,010
	movei 2,0
%L1103:
	pushj 17,dsh_job_set_state
	jrst %L1089
%L1087:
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
	jrst %L1104
	movei 011,0
%L1110:
	move 1,014
	move 2,011
	pushj 17,dsh_job_poll_one
	addi 011,1
	caig 011,3
	jrst %L1110
	movei 011,0
	move 013,014
	addi 013,0110
%L1155:
	move 010,(013)
	addi 013,1
	jumpe 010,%L1113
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
	jrst %L1134
	move 2,[POINT 9,%LLC2,8]
	caie 012,2
	move 2,[POINT 9,%LLC3,8]
%L1134:
	movei 1,1
	pushj 17,u_puts
	caie 012,2
	jrst %L1146
	movei 1,1
	movei 2,040
	pushj 17,u_putc
	move 1,010
	pushj 17,dsh_job_status
	move 2,1
	movei 1,1
	pushj 17,u_put_uint
%L1146:
	skipn 4(010)
	jrst %L1149
	movei 1,1
	movei 2,040
	pushj 17,u_putc
	addi 010,4
	movei 1,1
	move 2,010
	pushj 17,dsh_s6_put
%L1149:
	movei 1,1
	pushj 17,u_crlf
	caie 012,2
	jrst %L1113
	move 1,014
	move 2,011
	pushj 17,dsh_job_release
%L1113:
	addi 011,1
	caig 011,3
	jrst %L1155
	movei 1,0
%L1104:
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
	jrst %L1160
	pushj 17,dsh_job_poll_one
	move 1,010
	pushj 17,dsh_job_state
	caie 1,2
	jrst %L1162
	move 1,010
	pushj 17,dsh_job_status
	move 013,1
	jrst %L1185
%L1162:
	jumpe 012,%L1167
	skipn 0136(011)
	jrst %L1167
	move 1,010
	pushj 17,dsh_job_tty_mode
	move 3,1
	cain 1,017
	movei 3,7
	move 1,011
	move 2,(010)
	pushj 17,dsh_tty_give
%L1167:
	move 1,010
	pushj 17,dsh_job_state
	caie 1,1
	jrst %L1171
	movei 3,1
	jumpe 012,%L1160
%L1171:
	move 1,010
	pushj 17,dsh_job_state
	caie 1,1
	jrst %L1174
	move 2,(010)
	andi 2,0377
	iori 2,02000
	movei 1,7
	pushj 17,dsys_procctl
	jumpge 1,%L1177
	jumpe 012,%L1178
	skipn 0136(011)
	jrst %L1178
	move 1,011
	pushj 17,dsh_tty_take
%L1178:
	movei 3,1
	jrst %L1160
%L1177:
	move 1,010
	movei 2,0
	pushj 17,dsh_job_set_state
%L1174:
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
	jumpe 012,%L1180
	skipn 0136(011)
	jrst %L1180
	pushj 17,dsh_tty_mode
	move 012,1
	cain 1,017
	jrst %L1181
	move 1,010
	pushj 17,dsh_job_state
	caie 1,1
	jrst %L1181
	move 1,010
	move 2,012
	pushj 17,dsh_job_set_tty
%L1181:
	move 1,011
	pushj 17,dsh_tty_take
%L1180:
	caie 013,1
	jrst %L1185
	move 1,010
	pushj 17,dsh_job_state
	cain 1,1
	jrst %L1184
%L1185:
	move 1,011
	move 2,014
	pushj 17,dsh_job_release
%L1184:
	move 3,013
%L1160:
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
	jrst %L1188
	caie 010,014
	jrst %L1190
	caie 2,1
	jrst %L1190
	setzb 1,012
	move 010,011
	addi 010,0110
%L1196:
	move 4,(010)
	addi 010,1
	jumpe 4,%L1193
	move 1,011
	move 2,012
	movei 3,0
	pushj 17,dsh_wait_job_slot
%L1193:
	addi 012,1
	move 4,1
	cail 012,0
	cail 012,4
	jrst %L1188
	jrst %L1196
%L1190:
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
	jrst %L1188
	movei 4,1
	jumpl 1,%L1188
	cain 010,016
	jrst %L1199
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
%L1199:
	add 011,1
	move 010,0110(011)
	move 2,(010)
	andi 2,0377
	iori 2,02000
	movei 1,7
	pushj 17,dsys_procctl
	movei 4,1
	jumpl 1,%L1188
	move 1,010
	movei 2,0
	pushj 17,dsh_job_set_state
	movei 4,0
%L1188:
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
	jrst %L1204
	movei 2,0
	pushj 17,pf62_child
	move 2,011
	move 3,010
	pushj 17,dsh_pipeline_collect
	jumpn 1,%L1209
	move 1,012
	movei 2,1
	pushj 17,pf62_child
	move 2,011
	move 3,010
	pushj 17,dsh_pipeline_collect
	movei 4,0
	jumpe 1,%L1203
	jrst %L1209
%L1204:
	caie 4,1
	jrst %L1209
	move 4,(3)
	cail 4,0
	cail 4,010
	trna
	jrst %L1208
%L1209:
	seto 4,
	jrst %L1203
%L1208:
	add 011,4
	movem 1,(011)
	aos (3)
	movei 4,0
%L1203:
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
	move 013,2
	move 010,3
	move 1,3
	pushj 17,dsh_s6_clear
	movei 012,0
	caml 012,013
	jrst %L1211
	move 6,(010)
	caile 6,077
	jrst %L1211
%L1227:
	jumpe 012,%L1217
	move 1,010
	movei 2,040
	pushj 17,dsh_s6_append
	jumpn 1,%L1211
	move 1,010
	movei 2,041
	pushj 17,dsh_s6_append
	jumpn 1,%L1211
	move 1,010
	movei 2,040
	pushj 17,dsh_s6_append
	jumpn 1,%L1211
%L1217:
	move 2,(011)
	addi 011,1
	ldb 4,[POINT 10,(2),30]
	addi 2,1
	sub 2,4
	move 1,010
	pushj 17,dsh_s6_append_record
	jumpn 1,%L1211
	addi 012,1
	caml 012,013
	jrst %L1211
	move 6,(010)
	caig 6,077
	jrst %L1227
%L1211:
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
	jumpge 1,%L1231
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
	jrst %L1230
%L1231:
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
%L1230:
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
	jrst %L1237
	caie 3,017
	jrst %L1236
%L1237:
	lsh 4,-031
	trnn 4,1
	subi 1,1
%L1236:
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
	jrst %L1238
	subi 011,1
	sos 4,1
	tlc 4,0400000
	camg 4,010
	jrst %L1246
%L1244:
	ldb 4,[POINT 10,(011),30]
	sub 011,4
	sos 4,1
	tlc 4,0400000
	camle 4,010
	jrst %L1244
%L1246:
	move 3,011
%L1238:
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
	jumpe 2,%L1291
	skipn (4)
	jrst %L1291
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
	jrst %L1291
	skipn 1,shape(015)
	jrst %L1291
	move 4,014
	lsh 4,-042
	jumpn 4,%L1291
	move 4,014
	lsh 4,-5
	andi 4,01777
	came 4,2
	jrst %L1291
	caile 012,030
	jrst %L1291
	movei 7,017
	came 015,7
	tdza 3,3
	movei 3,1
	skipe 4,6
	movei 4,1
	came 3,4
	jrst %L1291
	trnn 1,4
	jrst %L1253
	jumpn 012,%L1254
	jrst %L1291
%L1253:
	jumpn 012,%L1291
%L1254:
	trnn 1,010
	jrst %L1251
	caie 012,1
	jrst %L1291
%L1251:
	caie 015,1
	jrst %L1255
	move 4,013
	andi 4,6
	cain 4,4
	jrst %L1291
	trnn 013,010
	jrst %L1258
	move 4,013
	ash 4,-4
	caml 4,012
	jrst %L1291
	jrst %L1256
%L1258:
	move 4,013
	ash 4,-4
	jumpn 4,%L1291
%L1256:
	move 4,013
	andi 4,1
	add 012,4
	move 4,013
	lsh 4,-1
	andi 4,1
	add 012,4
	jrst %L1260
%L1255:
	cain 015,7
	jrst %L1264
	caie 015,017
	jrst %L1262
%L1264:
	cail 013,0
	cail 013,2
	jrst %L1291
	jrst %L1260
%L1262:
	jumpn 013,%L1291
%L1260:
	move 010,2
	subi 010,1
	move 1,014
	pushj 17,children
	move 011,1
	jumpe 1,%L1298
%L1280:
	subi 011,1
	jumpe 010,%L1291
	move 4,0777777(017)
	add 4,010
	ldb 2,[POINT 10,(4),30]
	jumpe 2,%L1291
	camle 2,010
	jrst %L1291
	sub 010,2
	move 1,0777775(017)
	add 1,010
	movei 3,0
	cain 015,016
	jrst %L1279
	caie 015,017
	jrst %L1278
	cain 011,1
%L1279:
	movei 3,1
%L1278:
	move 6,0777764(017)
	movem 6,(017)
	move 4,016
	pushj 17,check
	seto 2,
	jumpn 1,%L1247
	jumpn 011,%L1280
%L1298:
	move 3,014
	lsh 3,-017
	andi 3,037
	move 4,0777776(017)
	sub 4,(016)
	addi 4,1
	seto 2,
	came 3,4
	jrst %L1247
	move 011,0777775(017)
	movei 014,0
	caml 014,012
	jrst %L1300
%L1294:
	jumpe 010,%L1291
	move 7,0777764(017)
	skipn (7)
	jrst %L1291
	move 6,0777764(017)
	sos (6)
	hrrz 4,(011)
	cail 4,0
	cail 4,0101
	jrst %L1291
	move 3,(011)
	ldb 4,[POINT 4,3,17]
	caie 4,1
	jrst %L1291
	lsh 3,-027
	cail 3,0
	cail 3,020
	jrst %L1291
	caie 015,1
	jrst %L1290
	trnn 013,010
	jrst %L1290
	move 4,013
	ash 4,-4
	came 014,4
	jrst %L1290
	move 4,(011)
	and 4,[020000000]
	jumpn 4,%L1291
	jumpe 3,%L1290
%L1291:
	seto 2,
	jrst %L1247
%L1290:
	move 1,011
	pushj 17,dsh_record_words
	camle 1,010
	jrst %L1291
	sub 010,1
	add 011,1
	addi 014,1
	camge 014,012
	jrst %L1294
%L1300:
	skipe 010
	tdza 4,4
	movei 4,1
	move 2,4
	subi 2,1
%L1247:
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
	jumpe 1,%L1306
	jumpe 2,%L1306
	cail 2,0
	cail 2,01021
	trna
	jrst %L1305
%L1306:
	seto 1,
	jrst %L1304
%L1305:
	movei 4,0777776(017)
	movem 4,(017)
	movei 3,0
	movei 4,0777777(017)
	pushj 17,check
%L1304:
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
	jrst %L1317
%L1315:
	move 1,010
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,011
	pushj 17,ir60_run_records
	skipe 0140(011)
	jrst %L1309
	move 1,010
	movei 2,1
	pushj 17,pf62_child
	move 010,1
	move 4,(1)
	andi 4,037
	cain 4,2
	jrst %L1315
%L1317:
	ldb 4,[POINT 5,(010),20]
	movem 4,dsh_nodes_active
	move 1,011
	move 2,010
	pushj 17,dsh_exec_node
	setzm dsh_nodes_active
%L1309:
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
	jumpe 3,%L1329
%L1327:
	jumpe 013,%L1322
	move 1,012
	move 2,011
	move 3,010
	pushj 17,dsys_write_words
	jrst %L1323
%L1322:
	move 1,012
	move 2,011
	move 3,010
	pushj 17,dsys_read_words
%L1323:
	jumple 1,%L1325
	move 3,1
	tlc 3,0400000
	move 4,010
	tlc 4,0400000
	camg 3,4
	jrst %L1324
%L1325:
	seto 1,
	jrst %L1318
%L1324:
	add 011,1
	sub 010,1
	jumpn 010,%L1327
%L1329:
	movei 1,0
%L1318:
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
	jumpn 1,%L1332
	movei 4,0777777(017)
	skipn 010,(4)
	jrst %L1332
	cail 010,0
	cail 010,01021
	trna
	jrst %L1331
%L1332:
	movei 1,2
	jrst %L1330
%L1331:
	move 1,010
	pushj 17,dsh_heap_alloc
	move 011,1
	movei 1,2
	jumpe 011,%L1330
	movei 1,0
	move 2,011
	move 3,010
	movei 4,0
	pushj 17,ir59_transfer
	jumpn 1,%L1336
	movei 2,(017)
	movei 3,1
	pushj 17,dsys_read_words
	jumpn 1,%L1336
	move 1,011
	move 2,010
	pushj 17,pf62_validate
	jumpn 1,%L1336
	add 010,011
	subi 010,1
	move 1,012
	move 2,010
	pushj 17,ir60_run_records
	move 013,1
%L1336:
	move 1,011
	pushj 17,dsh_heap_free
	move 1,013
%L1330:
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
	jrst %L1345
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
	jumpe 011,%L1350
	move 1,013
	pushj 17,dsys_close
	move 4,011
	jrst %L1345
%L1350:
	move 1,013
	movei 2,0777777(017)
	movei 3,1
	movei 4,1
	pushj 17,ir59_transfer
	move 011,1
	jumpn 1,%L1353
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
%L1353:
	move 1,013
	pushj 17,dsys_close
	jumpe 011,%L1358
	move 1,014
	move 2,(015)
	move 3,2
	movei 4,1
	pushj 17,dsh_cancel_group
	movei 4,2
	jrst %L1345
%L1358:
	movem 016,(017)
	move 1,014
	move 2,(015)
	move 3,2
	movei 4,1
	pushj 17,dsh_publish_background
	move 4,1
%L1345:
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
	movei 012,0777755(017)
	move 1,2
	move 2,012
	movei 3,0777765(017)
	pushj 17,dsh_pipeline_collect
	jumpn 1,%L1363
	movei 010,0777765(017)
	skipe 2,(010)
	jrst %L1362
%L1363:
	movei 1,0176
	jrst %L1361
%L1362:
	movei 6,0777741(017)
	movem 6,0777772(017)
	move 1,012
	move 3,6
	pushj 17,dsh_pipeline_label
	movei 015,0
	setom 0777771(017)
	setom 0777770(017)
	movei 013,0
	caml 013,(010)
	jrst %L1417
%L1391:
	skipe 010,013
	movei 010,1
	addi 010,1
	seto 016,
	seto 014,
	move 7,013
	addi 7,1
	movem 7,0777773(017)
	movei 6,0777765(017)
	movem 6,0777774(017)
	caml 7,(6)
	jrst %L1380
	pushj 17,dsys_pipe
	camn 1,[-1]
	jrst %L1419
	hlrz 016,1
	hrrz 014,1
%L1380:
	move 3,0777770(017)
	caige 3,0
	movei 3,0
	move 6,014
	jumpge 014,%L1383
	movei 6,1
%L1383:
	setom 0777766(017)
	movei 4,0777741(017)
	add 4,013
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
	jumpn 1,%L1382
	skipge (010)
	jrst %L1419
	skipge 0777770(017)
	jrst %L1387
	move 1,0777770(017)
	pushj 17,dsys_close
%L1387:
	jumpl 014,%L1388
	move 1,014
	pushj 17,dsys_close
%L1388:
	movem 016,0777770(017)
	jumpn 013,%L1389
	move 015,(010)
	skipe 0777767(017)
	jrst %L1389
	skipn 0137(011)
	jrst %L1389
	skipn 0136(011)
	jrst %L1389
	move 1,011
	move 2,015
	movei 3,7
	pushj 17,dsh_tty_give
%L1389:
	movei 4,0777766(017)
	move 4,(4)
	movem 4,0777771(017)
	move 013,0777773(017)
	move 6,0777774(017)
	camge 013,(6)
	jrst %L1391
%L1417:
	skipn 0777767(017)
	jrst %L1392
	move 7,0777772(017)
	movem 7,(017)
	move 1,011
	move 2,015
	move 3,0777771(017)
	movei 4,0777765(017)
	move 4,(4)
	pushj 17,dsh_publish_background
	jrst %L1361
%L1392:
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
	jrst %L1395
	movei 013,0
	move 4,011
	addi 4,0110
%L1409:
	move 010,(4)
	addi 4,1
	jumpe 010,%L1398
	move 7,(010)
	came 7,015
	jrst %L1398
	move 1,010
	addi 1,4
	move 2,0777772(017)
	pushj 17,dsh_s6_copy
	skipn 0137(011)
	jrst %L1395
	skipn 0136(011)
	jrst %L1395
	pushj 17,dsh_tty_mode
	move 2,1
	cain 1,017
	jrst %L1395
	move 1,010
	pushj 17,dsh_job_set_tty
	jrst %L1395
%L1398:
	addi 013,1
	caig 013,3
	jrst %L1409
%L1395:
	skipn 0137(011)
	jrst %L1415
	jrst %L1421
%L1419:
	movei 012,2
%L1382:
	skipge 0777770(017)
	jrst %L1411
	move 1,0777770(017)
	pushj 17,dsys_close
%L1411:
	jumpl 016,%L1412
	move 1,016
	pushj 17,dsys_close
%L1412:
	jumpl 014,%L1413
	move 1,014
	pushj 17,dsys_close
%L1413:
	jumpe 015,%L1414
	move 1,011
	move 2,015
	move 3,0777771(017)
	move 4,013
	pushj 17,dsh_cancel_group
%L1414:
	skipe 0777767(017)
	jrst %L1415
	skipn 0137(011)
	jrst %L1415
	skipn 0136(011)
	jrst %L1415
%L1421:
	move 1,011
	pushj 17,dsh_tty_take
%L1415:
	move 1,012
%L1361:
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
%L1423:
	move 1,011
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,010
	pushj 17,dsh_exec_node
	jumpn 013,%L1431
	jumpn 1,%L1422
	jrst %L1426
%L1431:
	jumpe 1,%L1422
%L1426:
	move 1,011
	movei 2,1
	pushj 17,pf62_child
	move 2,1
	move 1,010
	pushj 17,dsh_exec_node
	move 012,1
	skipe 0140(010)
	jrst %L1422
	skipn 0142(010)
	jrst %L1423
%L1422:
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
	jrst %L1432
%L1456:
	movei 013,0777751(017)
	move 1,012
	move 2,010
	move 3,013
	movei 4,0
	pushj 17,dsh_expand_record
	jumpn 1,%L1440
	move 1,012
	move 2,015
	move 3,013
	movei 4,0
	pushj 17,dsh_var_set
	jumpe 1,%L1439
%L1440:
	movei 1,2
	jrst %L1432
%L1439:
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
	jrst %L1432
	skipe 0142(012)
	jrst %L1432
	addi 014,1
	ldb 4,[POINT 5,(011),15]
	move 3,014
	tlc 3,0400000
	tlc 4,0400000
	camge 3,4
	jrst %L1456
%L1432:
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
	jrst %L1497
	move 1,2
	movei 2,0
	pushj 17,ir58_arg
	move 2,1
	movei 016,0777746(017)
	move 1,014
	move 3,016
	movei 4,0
	pushj 17,dsh_expand_record
	jumpe 1,%L1460
%L1497:
	seto 1,
	jrst %L1459
%L1498:
	move 1,010
	movei 2,0
	pushj 17,pf62_child
	movem 1,(015)
	jrst %L1499
%L1460:
	move 1,010
	movei 2,0
	pushj 17,pf62_child
	move 010,1
	jumpe 1,%L1493
%L1491:
	move 4,(010)
	andi 4,037
	caie 4,017
	jrst %L1497
	ldb 4,[POINT 10,(010),30]
	aos 011,010
	sub 011,4
	subi 010,1
	movei 012,0
	ldb 4,[POINT 5,(010),15]
	caml 012,4
	jrst %L1495
%L1490:
	movei 013,0777762(017)
	move 1,014
	move 2,011
	move 3,013
	movei 4,0777776(017)
	pushj 17,dsh_expand_record
	jumpn 1,%L1497
	move 6,0777762(017)
	movem 6,(017)
	move 1,016
	move 2,013
	movei 3,0777776(017)
	movei 4,0
	pushj 17,dsh_wild_match
	jumpn 1,%L1498
	move 1,011
	pushj 17,dsh_record_words
	add 011,1
	addi 012,1
	ldb 4,[POINT 5,(010),15]
	camge 012,4
	jrst %L1490
%L1495:
	move 1,010
	movei 2,1
	pushj 17,pf62_child
	move 010,1
	jumpn 1,%L1491
%L1493:
	setzm (015)
%L1499:
	movei 1,0
%L1459:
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
%L1501:
	movei 2,2
	skipn 3,0777774(017)
	jrst %L1500
	move 010,(3)
	andi 010,037
	jumpl 010,%L1536
	caile 010,020
	jrst %L1536
	jrst @%L1537(010)
%L1537:
	.word	.1506
	.word	.1507
	.word	.1511
	.word	.1511
	.word	.1511
	.word	.1529
	.word	.1519
	.word	.1511
	.word	.1520
	.word	.1522
	.word	.1522
	.word	.1530
	.word	.1535
	.word	.1534
	.word	.1523
	.word	.1536
	.word	.1528
%L1506:
	movei 2,0
	jrst %L1500
%L1507:
	setzm (017)
	setzm 0777777(017)
	setzm 0777776(017)
	setzm 0777775(017)
	move 1,011
	move 2,0777774(017)
	movei 3,0
	movei 4,1
	pushj 17,dsh_exec_simple_node
	jrst %L1538
%L1511:
	move 1,0777774(017)
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,011
	pushj 17,dsh_exec_node
	skipe 0140(011)
	jrst %L1538
	skipe 0142(011)
	jrst %L1538
	caie 010,3
	jrst %L1514
	move 2,1
	jumpn 1,%L1500
%L1514:
	caie 010,4
	jrst %L1515
	movei 2,0
	jumpe 1,%L1500
%L1515:
	caie 010,7
	jrst %L1516
	jumpe 1,%L1516
	move 1,0777774(017)
	movei 2,2
	pushj 17,pf62_child
	movem 1,0777774(017)
	movei 2,0
	jumpe 1,%L1500
	jrst %L1501
%L1516:
	move 1,0777774(017)
	movei 2,1
	pushj 17,pf62_child
	movem 1,0777774(017)
	jrst %L1501
%L1519:
	move 1,0777774(017)
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,011
	pushj 17,dsh_exec_node
	skipe 1
	tdza 2,2
	movei 2,1
	jrst %L1500
%L1520:
	move 1,011
	move 2,0777774(017)
	pushj 17,dsh_exec_for
	jrst %L1538
%L1522:
	movei 6,012
	came 010,6
	tdza 3,3
	movei 3,1
	move 1,011
	move 2,0777774(017)
	pushj 17,dsh_exec_loop
	jrst %L1538
%L1523:
	move 1,011
	move 2,0777774(017)
	movei 3,0777774(017)
	pushj 17,dsh_case_select
	movei 2,2
	jumpn 1,%L1500
	movei 2,0
	movei 4,0777774(017)
	skipn (4)
	jrst %L1500
	jrst %L1501
%L1528:
	movei 010,0777774(017)
	move 1,(010)
	movei 2,0
	pushj 17,pf62_child
	movem 1,(010)
	jrst %L1501
%L1529:
	move 1,011
	movei 4,0777774(017)
	move 2,(4)
	movei 3,0
	jrst %L1539
%L1530:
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
	jrst %L1532
	caie 4,1
	jrst %L1531
%L1532:
	move 1,011
	move 2,3
	movei 3,1
%L1539:
	pushj 17,dsh_exec_pipeline
	jrst %L1538
%L1531:
	caie 4,020
	jrst %L1535
	move 1,011
	pushj 17,dsh_exec_background_group
	jrst %L1538
%L1534:
	move 1,011
	movei 4,0777774(017)
	move 2,(4)
	pushj 17,dsh_define_function
%L1538:
	move 2,1
	jrst %L1500
%L1535:
	movei 2,0176
	jrst %L1500
%L1536:
	movei 2,2
%L1500:
	move 1,2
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
	jrst %L1553
%L1551:
	move 1,011
	pushj 17,dsh_record_kw
	move 012,1
	move 1,011
	pushj 17,dsh_record_words
	add 011,1
	cail 012,1
	cail 012,010
	jrst %L1547
	aoja 010,%L1544
%L1547:
	cail 012,010
	cail 012,014
	jrst %L1544
	hrroi 1,0777772
	sojl 010,%L1541	; decrement_and_branch_until_zero
%L1544:
	addi 013,1
	camge 013,014
	jrst %L1551
%L1553:
	movem 010,3(015)
	movei 1,0
%L1541:
	movei 0,010
	hrli 0,0777773(017)
	blt 0,015
	sub 017,[6,,6]
	popj 17,

	.globl	dsh_script_init
dsh_script_init:
	push 017,010
	move 010,1
	jumpe 1,%L1554
	move 1,(1)
	pushj 17,dsh_heap_free
	setzm (010)
	setzm 1(010)
	setzm 2(010)
	setzm 3(010)
%L1554:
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
	jrst %L1559
	hrroi 1,0777773
	caile 013,037
	jrst %L1558
	addi 013,1
%L1559:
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
	jumpn 1,%L1564
	movei 6,0777771(017)
	movem 6,0777776(017)
	skipe (6)
	jrst %L1563
%L1564:
	move 1,012
	jrst %L1558
%L1563:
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
	jumpn 1,%L1566
	move 1,015
	pushj 17,dsh_heap_alloc
	move 010,1
	hrroi 1,0777773
	jumpe 010,%L1558
	caml 012,011
	jrst %L1566
	move 2,010
	move 3,016
	move 4,011
%L1574:
	move 6,(3)
	movem 6,(2)
	addi 3,1
	addi 2,1
	sojn 4,%L1574	; decrement_and_branch_until_zero
%L1566:
	jumpe 013,%L1575
	move 4,010
	add 4,011
	movsi 6,2
	movem 6,(4)
	addi 011,1
%L1575:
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
	jumpn 1,%L1581
	movei 4,0777773(017)
	move 4,(4)
	move 6,0777776(017)
	came 4,(6)
	jrst %L1581
	move 011,(011)
	move 6,0777775(017)
	camn 011,(6)
	jrst %L1580
%L1581:
	camn 010,016
	jrst %L1582
	move 1,010
	pushj 17,dsh_heap_free
	jrst %L1583
%L1582:
	move 1,010
	move 2,1(014)
	pushj 17,dsh_heap_trim
%L1583:
	skipe 1,012
	jrst %L1558
	seto 1,
	jrst %L1558
%L1580:
	camn 010,016
	jrst %L1585
	move 1,016
	pushj 17,dsh_heap_free
%L1585:
	movem 010,(014)
	move 6,0777776(017)
	add 013,(6)
	movem 013,2(014)
	movem 015,1(014)
	movei 1,0
%L1558:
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
	skipe 4,2(2)
	jrst %L1589
	move 1,2
	pushj 17,dsh_script_init
	setzb 1,(016)
	jrst %L1588
%L1589:
	move 014,dsh_nodes_active
	hrroi 1,0777773
	caile 014,017
	jrst %L1588
	move 010,4
	lsh 010,1
	movei 4,020
	sub 4,014
	camle 010,4
	move 010,4
	move 013,010
	add 013,1(2)
	move 011,(2)
	move 015,011
	move 1,011
	move 2,013
	pushj 17,dsh_heap_grow
	jumpe 1,%L1593
	skipn 4,1(012)
	jrst %L1616
	move 3,010
	add 3,011
	add 3,4
	add 4,011
	move 2,011
%L1599:
	subi 3,1
	subi 4,1
	move 6,(4)
	movem 6,(3)
	came 4,2
	jrst %L1599
%L1616:
	move 015,011
	add 015,010
	setzm (012)
	jrst %L1601
%L1593:
	move 1,013
	pushj 17,dsh_heap_alloc
	move 011,1
	hrroi 1,0777773
	jumpe 011,%L1588
%L1601:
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
	jumpn 013,%L1610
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
%L1610:
	move 1,011
	pushj 17,dsh_heap_free
	move 1,013
%L1588:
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
	jumpe 1,%L1619
	jumpe 010,%L1619
	jumpe 3,%L1619
	jumpe 4,%L1619
	jumpn 015,%L1618
%L1619:
	seto 4,
	jrst %L1617
%L1618:
	setzm (015)
	move 6,0134(1)
	movem 6,(4)
	move 011,2(010)
	move 014,1(010)
	move 1,010
	pushj 17,dsh_script_append
	move 4,1
	jumpn 1,%L1617
	came 011,2(010)
	jrst %L1621
	skipe 4,3(010)
	movei 4,1
	movem 4,(015)
	jrst %L1627
%L1621:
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
	jumpn 1,%L1617
	skipn 3(010)
	jrst %L1626
	movei 6,1
	movem 6,(015)
%L1627:
	movei 4,0
	jrst %L1617
%L1626:
	move 1,013
	move 2,010
	move 3,012
	pushj 17,dsh_script_execute
	move 4,1
%L1617:
	move 1,4
	movei 0,010
	hrli 0,0777773(017)
	blt 0,015
	sub 017,[6,,6]
	popj 17,

	.globl	dsh_script_finish
dsh_script_finish:
	jumpe 1,%L1630
	jumpe 2,%L1630
	jumpn 3,%L1629
%L1630:
	seto 4,
	jrst %L1628
%L1629:
	hrroi 4,0777772
	skipn 3(2)
	jrst dsh_script_execute
%L1628:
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
	jumpn 1,%L1633
	move 1,012
	move 2,011
	movei 3,(017)
	pushj 17,dsh_script_execute
	move 010,1
%L1633:
	move 1,011
	pushj 17,dsh_script_init
	jumpn 010,%L1636
	movei 4,(017)
	move 1,(4)
	jrst %L1632
%L1636:
	movei 1,2
	move 2,[POINT 9,%LLC6,8]
	pushj 17,u_puts
	movei 1,2
	pushj 17,u_crlf
	movei 1,2
%L1632:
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
