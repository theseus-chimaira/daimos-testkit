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
	move 010,1
	movei 1,1
	jumpl 010,%L399
	movei 013,0777753(017)
	move 1,013
	move 2,010
	pushj 17,u_text_open_fd
	jumpe 1,%L401
	move 1,010
	pushj 17,dsys_close
	movei 1,1
	jrst %L399
%L425:
	movei 010,1
	jrst %L405
%L426:
	movei 010,2
	jrst %L405
%L401:
	move 1,012
	pushj 17,dsh_script_init
	setzb 010,0777777(017)
%L404:
	move 1,013
	pushj 17,dsh_read_line
	camn 1,[-1]
	jrst %L405
	jumpl 1,%L425
	setzm 0777776(017)
	movei 4,0777776(017)
	movem 4,(017)
	move 1,011
	move 2,012
	movei 3,dsh_transient_v43
	movei 4,0777777(017)
	pushj 17,dsh_script_feed
	move 010,1
	jumpn 1,%L426
	movei 4,0777777(017)
	move 4,(4)
	movem 4,0134(011)
	skipn 0140(011)
	jrst %L404
%L405:
	jumpn 010,%L418
	skipe 0140(011)
	jrst %L418
	move 1,011
	move 2,012
	movei 3,0777777(017)
	pushj 17,dsh_script_finish
	jumpn 1,%L421
	movei 4,0777777(017)
	move 010,(4)
	jrst %L418
%L421:
	movei 010,2
%L418:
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
	jumpn 1,%L446
	move 1,010
	movei 2,dsh_transient_v43
	pop 017,010
	jrst dsh_execute_counted_file
%L446:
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
	jrst %L448
	camle 010,014
	jrst %L450
	add 012,(011)
	move 1,013
	move 2,012
	pushj 17,dsh_record_copy
%L450:
	movem 010,(011)
	movei 1,0
%L448:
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
	jrst %L453
	camle 010,2
	jrst %L455
	add 5,(011)
	move 2,5
	pushj 17,dsh_s6_pack
	seto 4,
	jumpn 1,%L453
%L455:
	movem 010,(011)
	movei 4,0
%L453:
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
	jrst %L462
	caile 3,0100
	jrst %L462
	caig 5,0146
	jumpn 4,%L461
%L462:
	seto 1,
	jrst %L458
%L461:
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
	jrst %L458
	camle 013,016
	jrst %L464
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
%L464:
	movem 013,(015)
	movei 1,0
%L458:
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
	jumpn 1,%L468
	movei 012,0
	caml 012,016
	jrst %L499
	move 010,0777766(017)
%L479:
	move 1,011
	move 2,013
	movei 3,(017)
	move 4,(010)
	addi 010,1
	pushj 17,dsh_append_record
	seto 4,
	jumpn 1,%L468
	addi 012,1
	camge 012,016
	jrst %L479
%L499:
	setzb 014,012
	move 010,015
%L491:
	move 4,(010)
	and 4,[0200000000000]
	jumpe 4,%L482
	move 1,011
	move 2,013
	movei 3,(017)
	move 4,010
	pushj 17,dsh_append_env_record
	seto 4,
	jumpn 1,%L468
	addi 014,1
%L482:
	addi 010,1
	addi 012,1
	caig 012,077
	jrst %L491
	movei 1,(017)
	move 2,(017)
	addi 2,3
	seto 4,
	caile 2,0300
	jrst %L468
	move 4,2
	camle 2,013
	jrst %L468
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
%L468:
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
	jumpl 1,%L504
	cail 1,0
	cail 1,061
	trna
	jrst %L509
	pushj 17,dsh_heap_alloc
	move 011,1
	movei 4,2
	jumpe 1,%L504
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
	jrst %L509
	move 1,011
	pushj 17,dsh_heap_free
	movei 4,2
	jrst %L504
%L509:
	move 1,011
	pushj 17,dsys_run
	move 010,1
	camn 011,[dsh_transient_v43]
	jrst %L513
	move 1,011
	pushj 17,dsh_heap_free
%L513:
	jumpge 010,%L517
	move 1,012
	movei 2,dsh_transient_v43
	movei 3,022
	pushj 17,dsh_s6_pack
	jumpn 1,%L518
	movei 1,dsh_transient_v43
	movei 2,0777764(017)
	pushj 17,dsys_stat
	movei 4,0176
	jumpe 1,%L504
%L518:
	movei 4,0177
	jrst %L504
%L517:
	skipn 0777747(017)
	jrst %L526
	move 6,0777747(017)
	movem 010,(6)
%L526:
	movei 4,0
%L504:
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
	jumpn 1,%L527
	skipn (010)
	jrst %L529
	move 2,(010)
	subi 2,1
	move 1,010
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L529
	move 1,010
	movei 2,057
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L527
%L529:
	move 1,010
	move 2,0777776(017)
	pushj 17,dsh_s6_append_s6
	move 4,1
%L527:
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
	jrst %L547
%L545:
	camn 010,(011)
	jrst %L539
	move 1,011
	move 2,010
	pushj 17,dsh_s6_get
	caie 1,072
	jrst %L537
%L539:
	movei 013,0777760(017)
	move 6,0777747(017)
	movem 6,(017)
	move 1,013
	move 2,011
	move 3,012
	move 4,010
	pushj 17,dsh_make_path
	movei 4,2
	jumpn 1,%L534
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
	jrst %L534
	move 012,010
	addi 012,1
%L537:
	addi 010,1
	camg 010,(011)
	jrst %L545
%L547:
	movei 4,0177
%L534:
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
	jrst %L558
%L554:
	move 1,011
	move 2,010
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L559
	addi 010,1
	camge 010,(011)
	jrst %L554
%L558:
	move 1,012
	pushj 17,dsh_path_value
	move 2,1
	movei 1,0177
	jumpe 2,%L548
	jrst %L556
%L559:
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
	jrst %L548
%L556:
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
%L548:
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
	jrst %L560
	movei 1,014
	move 2,011
	pop 017,011
	pop 017,010
	jrst dsys_procctl
%L560:
	pop 017,011
	pop 017,010
	popj 17,

dsh_tty_take:
	push 017,010
	move 010,1
	skipn 0136(1)
	jrst %L563
	movei 1,014
	move 2,0135(010)
	pushj 17,dsys_procctl
%L563:
	skipn 0137(010)
	jrst %L562
	movei 1,027
	movei 2,0
	pop 017,010
	jrst dsys_procctl
%L562:
	pop 017,010
	popj 17,

dsh_tty_mode:
	movei 1,026
	movei 2,0
	pushj 17,dsys_procctl
	move 4,1
	andi 4,7
	jumpge 1,%L567
	movei 4,017
%L567:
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
	jumpn 1,%L568
	skipn 0137(012)
	jrst %L571
	move 1,012
	move 2,(011)
	movei 3,7
	pushj 17,dsh_tty_give
%L571:
	move 1,(011)
	movei 2,0777773(017)
	movei 3,0
	pushj 17,dsys_wait
	move 010,1
	movei 013,017
	came 1,(011)
	jrst %L573
	skipn 0136(012)
	jrst %L573
	pushj 17,dsh_tty_mode
	move 013,1
%L573:
	skipn 0137(012)
	jrst %L574
	move 1,012
	pushj 17,dsh_tty_take
%L574:
	movei 1,2
	came 010,(011)
	jrst %L568
	movei 1,0777773(017)
	ldb 011,[POINT 2,(1),17]
	caie 011,1
	jrst %L576
	hrrz 1,(1)
	jrst %L568
%L576:
	caie 011,2
	jrst %L577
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
	jrst %L568
%L577:
	movei 1,2
%L568:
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
	jrst %L590
%L589:
	caml 010,0777767(017)
	jrst %L583
	move 1,(017)
	move 2,010
	pushj 17,dsh_s6_get
	move 011,1
	caie 1,052
	jrst %L584
	move 1,014
	move 2,010
	pushj 17,dsh_mask_test
	jumpn 1,%L584
	move 016,010
	addi 010,1
	move 015,012
	jrst %L580
%L584:
	caie 011,077
	jrst %L587
	move 1,014
	move 2,010
	pushj 17,dsh_mask_test
	jumpe 1,%L586
%L587:
	move 1,013
	move 2,012
	pushj 17,dsh_s6_get
	came 011,1
	jrst %L583
%L586:
	addi 010,1
	aoja 012,%L580
%L583:
	movei 1,0
	jumpl 016,%L579
	move 010,016
	addi 010,1
	aos 012,015
%L580:
	camge 012,(013)
	jrst %L589
	jrst %L590
%L594:
	addi 010,1
%L590:
	caml 010,0777767(017)
	jrst %L591
	move 1,(017)
	move 2,010
	pushj 17,dsh_s6_get
	caie 1,052
	jrst %L591
	move 1,014
	move 2,010
	pushj 17,dsh_mask_test
	jumpe 1,%L594
%L591:
	came 010,0777767(017)
	tdza 1,1
	movei 1,1
%L579:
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
	jrst %L600
	movei 010,0777765(017)
	move 1,010
	move 2,4(2)
	pushj 17,dsh_s6_from_counted
	move 1,010
	move 2,[POINT 9,%LLC0,8]
	pushj 17,dsh_s6_eq_text
	movei 4,0
	jumpn 1,%L600
	move 1,011
	move 2,010
	pushj 17,dsh_alias_find
	move 010,1
	movei 4,0
	cain 1,010
	jrst %L600
	add 011,1
	move 011,0100(011)
	addi 011,014
	move 1,012
	movei 2,0
	pushj 17,dsh_argv_erase
	skipg 3(012)
	jrst %L664
	move 3,013
	move 010,3(012)
%L632:
	move 4,3(3)
	move 6,2(3)
	movem 6,(3)
	movem 4,1(3)
	addi 3,2
	sojn 010,%L632	; decrement_and_branch_until_zero
%L664:
	setzb 015,010
	caml 010,(011)
	jrst %L666
	move 014,013
%L660:
	movei 016,0777765(017)
	move 1,016
	pushj 17,dsh_s6_clear
	caml 015,(011)
	jrst %L639
%L645:
	move 2,015
	addi 015,1
	move 1,011
	pushj 17,dsh_s6_get
	move 2,1
	cain 1,040
	jrst %L639
	move 1,016
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L600
	camge 015,(011)
	jrst %L645
%L639:
	skipn 0777765(017)
	jrst %L633
	move 1,012
	move 2,010
	movei 3,0777765(017)
	pushj 17,dsh_argv_insert
	seto 4,
	jumpn 1,%L600
	move 2,3(012)
	subi 2,1
	camg 2,010
	jrst %L669
	move 1,2
	lsh 1,1
	add 1,013
%L657:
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
	jrst %L657
%L669:
	move 1,014
	addi 014,2
	addi 010,1
	pushj 17,dsh_mask_clear
%L633:
	camge 015,(011)
	jrst %L660
%L666:
	skipe 4,010
	movei 4,1
	subi 4,1
%L600:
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
	jrst %L681
%L679:
	move 1,010
	move 2,011
	pushj 17,dsh_record_get
	cain 1,052
	jrst %L678
	caie 1,077
	jrst %L675
%L678:
	move 1,012
	move 2,011
	pushj 17,dsh_mask_test
	movei 4,1
	jumpe 1,%L672
%L675:
	addi 011,1
	hrrz 4,(010)
	move 3,011
	tlc 3,0400000
	tlc 4,0400000
	camge 3,4
	jrst %L679
%L681:
	movei 4,0
%L672:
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
	jrst %L683
	movei 4,(010)
	hrl 4,2
	blt 4,013(010)
%L683:
	skipn 4,(1)
	jrst %L685
	caie 4,1
	jrst %L686
	movei 2,0
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L685
%L686:
	move 1,010
	movei 2,057
	pushj 17,dsh_s6_append
	jumpn 1,%L687
%L685:
	move 1,010
	move 2,011
	pop 017,011
	pop 017,010
	jrst dsh_s6_append_s6
%L687:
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
%L691:
	jrst %L692
%L696:
	addi 011,1
%L692:
	caml 011,(012)
	jrst %L759
	move 1,012
	move 2,011
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L696
	camge 011,(012)
	jrst %L697
%L759:
	skipn 0777660(017)
	jrst %L698
	movei 010,0777752(017)
	move 1,014
	move 2,010
	movei 3,022
	pushj 17,dsh_s6_pack
	jumpn 1,%L765
	move 1,010
	movei 2,0777743(017)
	pushj 17,dsys_stat
	jumpn 1,%L765
%L698:
	move 1,0777657(017)
	move 6,0777656(017)
	move 2,(6)
	move 3,014
	pushj 17,dsh_argv_insert
	seto 4,
	jumpn 1,%L688
	move 6,0777656(017)
	aos (6)
	jrst %L765
%L697:
	move 016,011
	movei 010,0
	caml 011,(012)
	jrst %L706
%L711:
	move 1,012
	move 2,011
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L706
	cain 1,052
	jrst %L710
	caie 1,077
	jrst %L709
%L710:
	move 1,0777774(017)
	move 2,011
	pushj 17,dsh_mask_test
	jumpn 1,%L709
	movei 010,1
%L709:
	addi 011,1
	camge 011,(012)
	jrst %L711
%L706:
	jumpn 010,%L712
	skipn 4,0777721(017)
	jrst %L713
	caie 4,1
	jrst %L714
	movei 1,0777721(017)
	movei 2,0
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L713
%L714:
	movei 1,0777721(017)
	movei 2,057
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L688
%L713:
	move 010,016
	caml 016,011
	jrst %L692
%L724:
	move 1,012
	move 2,010
	pushj 17,dsh_s6_get
	move 2,1
	movei 1,0777721(017)
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L688
	addi 010,1
	camge 010,011
	jrst %L724
	jrst %L692
%L712:
	skipe (014)
	jrst %L725
	movei 6,1
	movem 6,0777752(017)
	movsi 6,0160000
	movem 6,0777753(017)
	jrst %L726
%L725:
	move 1,014
	movei 2,0777752(017)
	movei 3,022
	pushj 17,dsh_s6_pack
	movei 4,0
	jumpn 1,%L688
%L726:
	movei 6,0777752(017)
	movem 6,0777775(017)
	move 1,6
	movei 2,0
	pushj 17,dsys_open
	move 013,1
	movei 4,0
	jumpl 1,%L688
%L731:
	move 1,013
	movei 2,0777735(017)
	pushj 17,dsys_dirread
	jumple 1,%L732
	move 4,0777735(017)
	cail 4,0
	cail 4,031
	jrst %L731
	movem 4,0777752(017)
	movei 010,0
%L741:
	movei 3,0777671(017)
	add 3,010
	move 4,045(3)
	movem 4,062(3)
	addi 010,1
	caig 010,3
	jrst %L741
	movei 010,0777705(017)
	move 1,010
	move 2,0777775(017)
	pushj 17,dsh_s6_from_counted
	jumpn 1,%L731
	movem 011,(017)
	move 1,010
	move 2,012
	move 3,0777774(017)
	move 4,016
	pushj 17,dsh_wild_match
	jumpe 1,%L731
	movei 015,0777671(017)
	move 1,015
	move 2,014
	move 3,010
	pushj 17,dsh_path_join
	jumpn 1,%L750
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
	jumpe 1,%L731
%L750:
	move 1,013
	pushj 17,dsys_close
	seto 4,
	jrst %L688
%L732:
	move 1,013
	pushj 17,dsys_close
%L765:
	movei 4,0
%L688:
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
	jrst %L805
	move 012,2
	move 015,2
%L803:
	move 4,011
	add 4,0777772(017)
	move 1,4(4)
	move 2,012
	pushj 17,dsh_has_wild
	jumpn 1,%L771
	aos 0777772(017)
	jrst %L769
%L771:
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
	jrst %L782
	move 1,016
	movei 2,0
	pushj 17,dsh_s6_get
	caie 1,057
	jrst %L782
	move 1,013
	movei 2,057
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L766
	movei 6,1
	movem 6,0777775(017)
%L782:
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
	jumpn 1,%L766
	move 2,(010)
	came 2,014
	jrst %L769
	move 1,011
	move 3,016
	pushj 17,dsh_argv_insert
	seto 4,
	jumpn 1,%L766
	aos (010)
%L769:
	addi 015,2
	addi 012,2
	aos 6,0777773(017)
	camge 6,0777774(017)
	jrst %L803
%L805:
	movei 4,0
%L766:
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
	jumpl 1,%L807
	movei 2,0
	pushj 17,dsys_dup2
	move 1,011
	pushj 17,dsys_close
%L807:
	jumpl 010,%L806
	move 1,010
	movei 2,1
	pushj 17,dsys_dup2
	move 1,010
	pop 017,011
	pop 017,010
	jrst dsys_close
%L806:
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
	jumpe 1,%L810
	movei 1,0
	pushj 17,dsys_dup
	movem 1,(011)
	jumpl 1,%L813
	move 1,012
	movei 2,0
	pushj 17,dsys_dup2
	jumpl 1,%L813
%L810:
	cain 013,1
	jrst %L814
	movei 1,1
	pushj 17,dsys_dup
	movem 1,(010)
	jumpl 1,%L813
	move 1,013
	movei 2,1
	pushj 17,dsys_dup2
	jumpl 1,%L813
%L814:
	movei 1,0
	jrst %L809
%L813:
	move 1,(011)
	move 2,(010)
	pushj 17,dsh_builtin_fds_restore
	setom (010)
	setom (011)
	seto 1,
%L809:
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
	jrst %L825
	addi 1,1
%L823:
	move 7,(1)
	movem 7,dsh_transient_v43(6)
	addi 1,1
	aos 4,6
	tlc 4,0400000
	camg 4,2
	jrst %L823
%L825:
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
	jrst %L827
	move 1,2
	pushj 17,dsh_record_path
	movei 1,dsh_transient_v43
	movei 2,0
	pushj 17,dsys_open
	move 011,1
	seto 1,
	jumpl 011,%L826
	move 1,010
	pushj 17,dsh_record_words
	add 010,1
%L827:
	trnn 013,2
	jrst %L833
	move 1,010
	pushj 17,dsh_record_path
	movei 2,015
	trnn 013,4
	movei 2,031
	movei 1,dsh_transient_v43
	pushj 17,dsys_open
	move 012,1
	jumpge 1,%L833
	camn 011,014
	jrst %L840
	move 1,011
	pushj 17,dsys_close
%L840:
	seto 1,
	jrst %L826
%L833:
	movem 011,@0777772(017)
	movem 012,@0777771(017)
	movei 1,0
%L826:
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
	jrst %L842
	came 4,2
	pushj 17,dsys_close
%L842:
	trnn 010,2
	jrst %L841
	camn 012,011
	jrst %L841
	move 1,012
	pushj 17,dsys_close
%L841:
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
	jumpe 2,%L850
	movei 6,capture%4
	movem 6,0777772(017)
	movem 2,0777773(017)
	movei 6,3
	jrst %L851
%L850:
	movei 6,2
%L851:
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
	jrst %L890
	move 4,(2)
	lsh 4,-027
	jumpn 4,%L890
	movei 011,0777762(017)
	move 1,2
	move 2,011
	pushj 17,dsh_record_copy
	move 010,(010)
	hrrzm 010,0777762(017)
	pushj 17,dsys_pipe
	movei 3,2
	camn 1,[-1]
	jrst %L853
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
	jumpe 011,%L861
	move 1,012
	pushj 17,dsys_close
	move 3,011
	jrst %L853
%L861:
	move 1,013
	pushj 17,dsh_s6_clear
	setzb 010,011
	movei 014,0777737(017)
	move 1,014
	move 2,012
	pushj 17,u_text_open_fd
	jrst %L864
%L883:
	jumpn 010,%L864
	jumpe 011,%L873
%L877:
	move 1,013
	movei 2,040
	pushj 17,dsh_s6_append
	jumpe 1,%L876
	movei 010,1
%L876:
	soje 011,%L873	; decrement_and_branch_until_zero
	jumpe 010,%L877
	jrst %L878
%L873:
	jumpn 010,%L878
	move 1,013
	move 2,012
	pushj 17,dsh_s6_append_record
	jumpe 1,%L878
	movei 010,1
%L878:
	addi 011,1
%L864:
	movei 012,0777762(017)
	move 1,014
	move 2,012
	movei 3,014
	pushj 17,u_text_gets6
	jumpge 1,%L883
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
	jrst %L890
	jumpn 010,%L890
	movei 3,0777777(017)
	ldb 4,[POINT 2,(3),17]
	caie 4,1
	jrst %L890
	hrrz 4,(3)
	movei 3,0
	jumpe 4,%L853
%L890:
	movei 3,2
%L853:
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
	jrst %L892
	movei 011,0
	caml 011,013
	jrst %L932
%L923:
	trnn 012,010
	jrst %L899
	move 4,012
	lsh 4,-010
	andi 4,037
	came 011,4
	jrst %L899
	move 1,015
	move 2,010
	movei 3,0777765(017)
	pushj 17,dsh_capture_subst
	jumpn 1,%L934
	movei 1,0777705(017)
	move 4,011
	lsh 4,1
	add 1,4
	pushj 17,dsh_mask_clear
	jrst %L907
%L899:
	movei 4,0777705(017)
	move 3,011
	lsh 3,1
	add 4,3
	move 1,015
	move 2,010
	movei 3,0777765(017)
	pushj 17,dsh_expand_record
	jumpn 1,%L934
%L907:
	move 1,010
	pushj 17,dsh_record_words
	add 010,1
	move 1,014
	move 2,3(014)
	movei 3,0777765(017)
	pushj 17,dsh_argv_insert
	seto 4,
	jumpn 1,%L892
	addi 011,1
	camge 011,013
	jrst %L923
%L932:
	movem 010,(016)
	movei 010,0777705(017)
	move 1,015
	move 2,014
	move 3,010
	pushj 17,dsh_alias_expand
	seto 4,
	jumpn 1,%L892
	jrst %L924
%L934:
	seto 4,
	jrst %L892
%L924:
	move 1,014
	move 2,010
	pushj 17,dsh_glob_argv
	move 4,1
%L892:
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
	jumpn 4,%L936
	movei 010,0777751(017)
	movei 011,0777765(017)
	move 3,010
	move 4,011
	pushj 17,dsh_split_assignment
	movei 6,2
	jumpn 1,%L936
	move 1,012
	move 2,010
	move 3,011
	movei 4,0
	pushj 17,dsh_var_set
	skipe 6,1
	movei 6,1
%L936:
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
	jumpn 4,%L952
	movei 1,0176
	jumpn 011,%L999
	movei 1,0
	jrst %L999
%L952:
	movei 013,0777753(017)
	move 1,013
	move 6,0777742(017)
	move 2,(6)
	pushj 17,dsh_s6_from_counted
	movei 4,2
	jumpn 1,%L951
	move 1,013
	pushj 17,dsh_find_function
	move 2,1
	jumpe 1,%L960
	movei 4,0176
	jumpn 011,%L951
	movem 013,(017)
	move 1,014
	move 3,012
	move 4,0777742(017)
	pushj 17,dsh_exec_function
	jrst %L999
%L960:
	caie 012,1
	jrst %L964
	move 1,013
	pushj 17,dsh_find_equal
	move 3,1
	jumple 1,%L964
	move 1,014
	move 2,013
	move 4,011
	pushj 17,dsh_exec_assignment
%L999:
	move 4,1
	jrst %L951
%L964:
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
	jumpn 1,%L951
	move 1,013
	pushj 17,dsh_builtin_id
	move 010,1
	jumpe 011,%L974
	movei 011,0176
	came 1,[-1]
	jrst %L979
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
	jrst %L998
%L974:
	move 1,(015)
	move 2,(016)
	movei 3,0777771(017)
	movei 4,0777772(017)
	pushj 17,dsh_builtin_fds
	movei 011,2
	jumpn 1,%L983
	seto 011,
	camn 010,[-1]
	jrst %L985
	cail 010,010
	cail 010,012
	jrst %L986
	move 1,014
	move 2,012
	move 3,0777742(017)
	pushj 17,dsh_builtin_source
	jrst %L997
%L986:
	move 1,014
	move 2,012
	move 3,0777742(017)
	move 4,010
	pushj 17,dsh_builtin_counted
%L997:
	move 011,1
%L985:
	movei 4,0777771(017)
	move 1,(4)
	movei 4,0777772(017)
	move 2,(4)
	pushj 17,dsh_builtin_fds_restore
%L983:
	jumpge 011,%L979
	move 015,(015)
	movem 015,(017)
	move 016,(016)
	movem 016,0777777(017)
	move 1,014
	move 2,012
	move 3,0777742(017)
	move 4,013
	pushj 17,dsh_run_external
%L998:
	move 011,1
%L979:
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
	jrst %L991
	movei 1,2
	move 2,[POINT 9,%LLC1,8]
	pushj 17,u_puts
	movei 1,2
	movei 2,0777753(017)
	pushj 17,dsh_s6_put
	movei 1,2
	pushj 17,u_crlf
%L991:
	move 4,011
%L951:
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
	jumpn 1,%L1005
	move 4,011
	addi 4,034
	move 1,0777705(017)
	camn 1,4
	jrst %L1006
	move 2,0777706(017)
	pushj 17,dsh_heap_trim
%L1006:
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
%L1005:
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
%L1037:
	move 010,(4)
	addi 4,1
	jumpe 010,%L1033
	move 6,(010)
	came 6,015
	jrst %L1031
	jrst %L1030
%L1033:
	jumpge 3,%L1031
	move 3,013
%L1031:
	addi 013,1
	caig 013,3
	jrst %L1037
%L1030:
	caie 013,4
	jrst %L1038
	seto 1,
	jumpl 3,%L1028
	move 013,3
	movei 1,020
	pushj 17,dsh_heap_alloc
	move 010,1
	seto 1,
	jumpe 010,%L1028
	move 4,012
	add 4,013
	movem 010,0110(4)
	aos 0145(012)
	hrrz 011,0145(012)
	jumpn 014,%L1044
	move 1,010
	addi 1,4
	pushj 17,dsh_s6_clear
	jrst %L1044
%L1038:
	move 1,010
	pushj 17,dsh_job_serial
	move 011,1
%L1044:
	jumpn 011,%L1046
	aos 0145(012)
	hrrz 011,0145(012)
%L1046:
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
	jumpe 014,%L1047
	move 1,010
	addi 1,4
	move 2,014
	pushj 17,dsh_s6_copy
%L1047:
	move 1,013
%L1028:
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
	jumpe 4,%L1062
%L1060:
	move 1,012
	iori 1,0400
	movei 2,0777774(017)
	movei 3,0
	pushj 17,dsys_wait
	movei 4,2
	jumpl 1,%L1050
	movei 3,0777774(017)
	ldb 4,[POINT 2,(3),17]
	caie 4,1
	jrst %L1056
	subi 010,1
	came 1,013
	jrst %L1051
	hrrz 011,(3)
	jrst %L1051
%L1056:
	caie 4,2
	jrst %L1051
	skipn 0777764(017)
	jrst %L1059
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
	jumpl 1,%L1050
%L1059:
	movei 4,1
	jrst %L1050
%L1051:
	jumpn 010,%L1060
%L1062:
	move 4,011
%L1050:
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
	jrst %L1063
	setzm 0777776(017)
	caie 2,2
	jrst %L1065
	move 1,3
	movei 2,0
	pushj 17,dsh_record_get
	caie 1,045
	jrst %L1066
	move 1,010
	movei 2,1
	movei 3,0777776(017)
	pushj 17,dsh_parse_uint
	jumpn 1,%L1068
	movei 3,0777776(017)
	skipn 4,(3)
	jrst %L1068
	cail 4,0
	cail 4,5
	trna
	jrst %L1067
%L1068:
	hrroi 4,0777776
	jrst %L1063
%L1067:
	move 011,(3)
	subi 011,1
	move 015,4
	jrst %L1065
%L1066:
	move 1,010
	movei 2,0
	movei 3,0777776(017)
	pushj 17,dsh_parse_uint
	hrroi 4,0777776
	jumpn 1,%L1063
	jrst %L1071
%L1090:
	move 4,010
	jrst %L1063
%L1071:
	movei 6,1
	movem 6,(017)
%L1065:
	seto 013,
	movei 016,0
	move 010,011
	caml 011,015
	jrst %L1089
	add 012,011
	addi 012,0110
%L1087:
	move 011,(012)
	addi 012,1
	jumpe 011,%L1075
	skipn (017)
	jrst %L1077
	movei 4,0777776(017)
	move 6,(011)
	came 6,(4)
	jrst %L1075
%L1077:
	move 1,011
	pushj 17,dsh_job_state
	skipe 0777765(017)
	jrst %L1082
	cain 1,2
	jrst %L1075
%L1082:
	skipn 0777777(017)
	jrst %L1080
	caie 1,1
	jrst %L1075
%L1080:
	cain 014,2
	jrst %L1090
	move 1,011
	pushj 17,dsh_job_serial
	jumpl 013,%L1086
	camg 1,016
	jrst %L1075
%L1086:
	move 013,010
	move 016,1
%L1075:
	addi 010,1
	camge 010,015
	jrst %L1087
%L1089:
	move 4,013
%L1063:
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
	jrst %L1091
%L1093:
	move 1,(010)
	iori 1,0400
	movei 2,(017)
	movei 3,1
	pushj 17,dsys_wait
	jumple 1,%L1091
	movei 3,(017)
	ldb 4,[POINT 2,(3),17]
	caie 4,1
	jrst %L1099
	skipe 2(010)
	sos 2(010)
	came 1,1(010)
	jrst %L1101
	hrrz 2,(3)
	move 1,010
	pushj 17,dsh_job_set_status
%L1101:
	skipe 2(010)
	jrst %L1093
	move 1,010
	movei 2,2
	pushj 17,dsh_job_set_state
	jrst %L1091
%L1099:
	caie 4,2
	jrst %L1104
	move 1,010
	movei 2,1
	jrst %L1107
%L1104:
	caie 4,3
	jrst %L1093
	move 1,010
	movei 2,0
%L1107:
	pushj 17,dsh_job_set_state
	jrst %L1093
%L1091:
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
	jrst %L1108
	movei 011,0
%L1114:
	move 1,014
	move 2,011
	pushj 17,dsh_job_poll_one
	addi 011,1
	caig 011,3
	jrst %L1114
	movei 011,0
	move 013,014
	addi 013,0110
%L1159:
	move 010,(013)
	addi 013,1
	jumpe 010,%L1117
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
	jrst %L1138
	move 2,[POINT 9,%LLC2,8]
	caie 012,2
	move 2,[POINT 9,%LLC3,8]
%L1138:
	movei 1,1
	pushj 17,u_puts
	caie 012,2
	jrst %L1150
	movei 1,1
	movei 2,040
	pushj 17,u_putc
	move 1,010
	pushj 17,dsh_job_status
	move 2,1
	movei 1,1
	pushj 17,u_put_uint
%L1150:
	skipn 4(010)
	jrst %L1153
	movei 1,1
	movei 2,040
	pushj 17,u_putc
	addi 010,4
	movei 1,1
	move 2,010
	pushj 17,dsh_s6_put
%L1153:
	movei 1,1
	pushj 17,u_crlf
	caie 012,2
	jrst %L1117
	move 1,014
	move 2,011
	pushj 17,dsh_job_release
%L1117:
	addi 011,1
	caig 011,3
	jrst %L1159
	movei 1,0
%L1108:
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
	jrst %L1164
	pushj 17,dsh_job_poll_one
	move 1,010
	pushj 17,dsh_job_state
	caie 1,2
	jrst %L1166
	move 1,010
	pushj 17,dsh_job_status
	move 013,1
	jrst %L1189
%L1166:
	jumpe 012,%L1171
	skipn 0136(011)
	jrst %L1171
	move 1,010
	pushj 17,dsh_job_tty_mode
	move 3,1
	cain 1,017
	movei 3,7
	move 1,011
	move 2,(010)
	pushj 17,dsh_tty_give
%L1171:
	move 1,010
	pushj 17,dsh_job_state
	caie 1,1
	jrst %L1175
	movei 3,1
	jumpe 012,%L1164
%L1175:
	move 1,010
	pushj 17,dsh_job_state
	caie 1,1
	jrst %L1178
	move 2,(010)
	andi 2,0377
	iori 2,02000
	movei 1,7
	pushj 17,dsys_procctl
	jumpge 1,%L1181
	jumpe 012,%L1182
	skipn 0136(011)
	jrst %L1182
	move 1,011
	pushj 17,dsh_tty_take
%L1182:
	movei 3,1
	jrst %L1164
%L1181:
	move 1,010
	movei 2,0
	pushj 17,dsh_job_set_state
%L1178:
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
	jumpe 012,%L1184
	skipn 0136(011)
	jrst %L1184
	pushj 17,dsh_tty_mode
	move 012,1
	cain 1,017
	jrst %L1185
	move 1,010
	pushj 17,dsh_job_state
	caie 1,1
	jrst %L1185
	move 1,010
	move 2,012
	pushj 17,dsh_job_set_tty
%L1185:
	move 1,011
	pushj 17,dsh_tty_take
%L1184:
	caie 013,1
	jrst %L1189
	move 1,010
	pushj 17,dsh_job_state
	cain 1,1
	jrst %L1188
%L1189:
	move 1,011
	move 2,014
	pushj 17,dsh_job_release
%L1188:
	move 3,013
%L1164:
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
	jrst %L1192
	caie 010,014
	jrst %L1194
	caie 2,1
	jrst %L1194
	setzb 1,012
	move 010,011
	addi 010,0110
%L1200:
	move 4,(010)
	addi 010,1
	jumpe 4,%L1197
	move 1,011
	move 2,012
	movei 3,0
	pushj 17,dsh_wait_job_slot
%L1197:
	addi 012,1
	move 4,1
	cail 012,0
	cail 012,4
	jrst %L1192
	jrst %L1200
%L1194:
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
	jrst %L1192
	movei 4,1
	jumpl 1,%L1192
	cain 010,016
	jrst %L1203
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
%L1203:
	add 011,1
	move 010,0110(011)
	move 2,(010)
	andi 2,0377
	iori 2,02000
	movei 1,7
	pushj 17,dsys_procctl
	movei 4,1
	jumpl 1,%L1192
	move 1,010
	movei 2,0
	pushj 17,dsh_job_set_state
	movei 4,0
%L1192:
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
	jrst %L1208
	movei 2,0
	pushj 17,pf62_child
	move 2,011
	move 3,010
	pushj 17,dsh_pipeline_collect
	jumpn 1,%L1213
	move 1,012
	movei 2,1
	pushj 17,pf62_child
	move 2,011
	move 3,010
	pushj 17,dsh_pipeline_collect
	movei 4,0
	jumpe 1,%L1207
	jrst %L1213
%L1208:
	caie 4,1
	jrst %L1213
	move 4,(3)
	cail 4,0
	cail 4,010
	trna
	jrst %L1212
%L1213:
	seto 4,
	jrst %L1207
%L1212:
	add 011,4
	movem 1,(011)
	aos (3)
	movei 4,0
%L1207:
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
	jrst %L1215
	skipl 6,(010)
	cail 6,0100
	jrst %L1215
%L1231:
	jumpe 013,%L1221
	move 1,010
	movei 2,040
	pushj 17,dsh_s6_append
	jumpn 1,%L1215
	move 1,010
	movei 2,041
	pushj 17,dsh_s6_append
	jumpn 1,%L1215
	move 1,010
	movei 2,040
	pushj 17,dsh_s6_append
	jumpn 1,%L1215
%L1221:
	move 2,(011)
	addi 011,1
	ldb 4,[POINT 10,(2),30]
	addi 2,1
	sub 2,4
	move 1,010
	pushj 17,dsh_s6_append_record
	jumpn 1,%L1215
	aos 4,013
	tlc 4,0400000
	caml 4,012
	jrst %L1215
	skipl 6,(010)
	cail 6,0100
	trna
	jrst %L1231
%L1215:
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
	jumpge 1,%L1235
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
	jrst %L1234
%L1235:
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
%L1234:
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
	jrst %L1241
	caie 3,017
	jrst %L1240
%L1241:
	lsh 4,-031
	trnn 4,1
	subi 1,1
%L1240:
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
	jrst %L1242
	subi 011,1
	sos 4,1
	tlc 4,0400000
	camg 4,010
	jrst %L1250
%L1248:
	ldb 4,[POINT 10,(011),30]
	sub 011,4
	sos 4,1
	tlc 4,0400000
	camle 4,010
	jrst %L1248
%L1250:
	move 3,011
%L1242:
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
	jumpe 2,%L1295
	skipn (4)
	jrst %L1295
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
	jrst %L1295
	skipn 1,shape(015)
	jrst %L1295
	move 4,014
	lsh 4,-042
	jumpn 4,%L1295
	move 4,014
	lsh 4,-5
	andi 4,01777
	came 4,2
	jrst %L1295
	caile 012,030
	jrst %L1295
	movei 7,017
	came 015,7
	tdza 3,3
	movei 3,1
	skipe 4,6
	movei 4,1
	came 3,4
	jrst %L1295
	trnn 1,4
	jrst %L1257
	jumpn 012,%L1258
	jrst %L1295
%L1257:
	jumpn 012,%L1295
%L1258:
	trnn 1,010
	jrst %L1255
	caie 012,1
	jrst %L1295
%L1255:
	caie 015,1
	jrst %L1259
	move 4,013
	andi 4,6
	cain 4,4
	jrst %L1295
	trnn 013,010
	jrst %L1262
	move 4,013
	ash 4,-4
	caml 4,012
	jrst %L1295
	jrst %L1260
%L1262:
	move 4,013
	ash 4,-4
	jumpn 4,%L1295
%L1260:
	move 4,013
	andi 4,1
	add 012,4
	move 4,013
	lsh 4,-1
	andi 4,1
	add 012,4
	jrst %L1264
%L1259:
	cain 015,7
	jrst %L1268
	caie 015,017
	jrst %L1266
%L1268:
	cail 013,0
	cail 013,2
	jrst %L1295
	jrst %L1264
%L1266:
	jumpn 013,%L1295
%L1264:
	move 010,2
	subi 010,1
	move 1,014
	pushj 17,children
	move 011,1
	jumpe 1,%L1302
%L1284:
	subi 011,1
	jumpe 010,%L1295
	move 4,0777777(017)
	add 4,010
	ldb 2,[POINT 10,(4),30]
	jumpe 2,%L1295
	camle 2,010
	jrst %L1295
	sub 010,2
	move 1,0777775(017)
	add 1,010
	movei 3,0
	cain 015,016
	jrst %L1283
	caie 015,017
	jrst %L1282
	cain 011,1
%L1283:
	movei 3,1
%L1282:
	move 6,0777764(017)
	movem 6,(017)
	move 4,016
	pushj 17,check
	seto 2,
	jumpn 1,%L1251
	jumpn 011,%L1284
%L1302:
	move 3,014
	lsh 3,-017
	andi 3,037
	move 4,0777776(017)
	sub 4,(016)
	addi 4,1
	seto 2,
	came 3,4
	jrst %L1251
	move 011,0777775(017)
	movei 014,0
	caml 014,012
	jrst %L1304
%L1298:
	jumpe 010,%L1295
	move 7,0777764(017)
	skipn (7)
	jrst %L1295
	move 6,0777764(017)
	sos (6)
	hrrz 4,(011)
	cail 4,0
	cail 4,0101
	jrst %L1295
	move 3,(011)
	ldb 4,[POINT 4,3,17]
	caie 4,1
	jrst %L1295
	lsh 3,-027
	cail 3,0
	cail 3,020
	jrst %L1295
	caie 015,1
	jrst %L1294
	trnn 013,010
	jrst %L1294
	move 4,013
	ash 4,-4
	came 014,4
	jrst %L1294
	move 4,(011)
	and 4,[020000000]
	jumpn 4,%L1295
	jumpe 3,%L1294
%L1295:
	seto 2,
	jrst %L1251
%L1294:
	move 1,011
	pushj 17,dsh_record_words
	camle 1,010
	jrst %L1295
	sub 010,1
	add 011,1
	addi 014,1
	camge 014,012
	jrst %L1298
%L1304:
	skipe 010
	tdza 4,4
	movei 4,1
	move 2,4
	subi 2,1
%L1251:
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
	jumpe 1,%L1310
	jumpe 2,%L1310
	cail 2,0
	cail 2,01021
	trna
	jrst %L1309
%L1310:
	seto 1,
	jrst %L1308
%L1309:
	movei 4,0777776(017)
	movem 4,(017)
	movei 3,0
	movei 4,0777777(017)
	pushj 17,check
%L1308:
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
	jrst %L1321
%L1319:
	move 1,010
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,011
	pushj 17,ir60_run_records
	skipe 0140(011)
	jrst %L1313
	move 1,010
	movei 2,1
	pushj 17,pf62_child
	move 010,1
	move 4,(1)
	andi 4,037
	cain 4,2
	jrst %L1319
%L1321:
	ldb 4,[POINT 5,(010),20]
	movem 4,dsh_nodes_active
	move 1,011
	move 2,010
	pushj 17,dsh_exec_node
	setzm dsh_nodes_active
%L1313:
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
	jumpe 3,%L1333
%L1331:
	jumpe 013,%L1326
	move 1,012
	move 2,011
	move 3,010
	pushj 17,dsys_write_words
	jrst %L1327
%L1326:
	move 1,012
	move 2,011
	move 3,010
	pushj 17,dsys_read_words
%L1327:
	jumple 1,%L1329
	move 3,1
	tlc 3,0400000
	move 4,010
	tlc 4,0400000
	camg 3,4
	jrst %L1328
%L1329:
	seto 1,
	jrst %L1322
%L1328:
	add 011,1
	sub 010,1
	jumpn 010,%L1331
%L1333:
	movei 1,0
%L1322:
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
	jumpn 1,%L1336
	movei 4,0777777(017)
	skipn 010,(4)
	jrst %L1336
	cail 010,0
	cail 010,01021
	trna
	jrst %L1335
%L1336:
	movei 1,2
	jrst %L1334
%L1335:
	move 1,010
	pushj 17,dsh_heap_alloc
	move 011,1
	movei 1,2
	jumpe 011,%L1334
	movei 1,0
	move 2,011
	move 3,010
	movei 4,0
	pushj 17,ir59_transfer
	jumpn 1,%L1340
	movei 2,(017)
	movei 3,1
	pushj 17,dsys_read_words
	jumpn 1,%L1340
	move 1,011
	move 2,010
	pushj 17,pf62_validate
	jumpn 1,%L1340
	add 010,011
	subi 010,1
	move 1,012
	move 2,010
	pushj 17,ir60_run_records
	move 013,1
%L1340:
	move 1,011
	pushj 17,dsh_heap_free
	move 1,013
%L1334:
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
	jrst %L1349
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
	jumpe 011,%L1354
	move 1,013
	pushj 17,dsys_close
	move 4,011
	jrst %L1349
%L1354:
	move 1,013
	movei 2,0777777(017)
	movei 3,1
	movei 4,1
	pushj 17,ir59_transfer
	move 011,1
	jumpn 1,%L1357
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
%L1357:
	move 1,013
	pushj 17,dsys_close
	jumpe 011,%L1362
	move 1,014
	move 2,(015)
	move 3,2
	movei 4,1
	pushj 17,dsh_cancel_group
	movei 4,2
	jrst %L1349
%L1362:
	movem 016,(017)
	move 1,014
	move 2,(015)
	move 3,2
	movei 4,1
	pushj 17,dsh_publish_background
	move 4,1
%L1349:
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
	jumpn 1,%L1367
	movei 6,0777765(017)
	movem 6,0777774(017)
	skipe 2,(6)
	jrst %L1366
%L1367:
	movei 1,0176
	jrst %L1365
%L1366:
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
	jrst %L1421
%L1395:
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
	jrst %L1384
	pushj 17,dsys_pipe
	camn 1,[-1]
	jrst %L1423
	hlrz 016,1
	hrrz 013,1
%L1384:
	move 3,0777770(017)
	caige 3,0
	movei 3,0
	move 6,013
	jumpge 013,%L1387
	movei 6,1
%L1387:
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
	jumpn 1,%L1386
	skipge (010)
	jrst %L1423
	skipge 0777770(017)
	jrst %L1391
	move 1,0777770(017)
	pushj 17,dsys_close
%L1391:
	jumpl 013,%L1392
	move 1,013
	pushj 17,dsys_close
%L1392:
	movem 016,0777770(017)
	jumpn 014,%L1393
	move 015,(010)
	skipe 0777767(017)
	jrst %L1393
	skipn 0137(011)
	jrst %L1393
	skipn 0136(011)
	jrst %L1393
	move 1,011
	move 2,015
	movei 3,7
	pushj 17,dsh_tty_give
%L1393:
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
	jrst %L1395
%L1421:
	skipn 0777767(017)
	jrst %L1396
	move 7,0777772(017)
	movem 7,(017)
	move 1,011
	move 2,015
	move 3,0777771(017)
	movei 4,0777765(017)
	move 4,(4)
	pushj 17,dsh_publish_background
	jrst %L1365
%L1396:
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
	jrst %L1399
	movei 014,0
	move 010,011
%L1413:
	skipn 1,0110(010)
	jrst %L1402
	move 7,(1)
	came 7,015
	jrst %L1402
	addi 1,4
	move 2,0777772(017)
	pushj 17,dsh_s6_copy
	skipn 0137(011)
	jrst %L1399
	skipn 0136(011)
	jrst %L1399
	pushj 17,dsh_tty_mode
	move 2,1
	cain 1,017
	jrst %L1399
	move 1,0110(010)
	pushj 17,dsh_job_set_tty
	jrst %L1399
%L1402:
	addi 010,1
	addi 014,1
	cail 014,0
	cail 014,4
	trna
	jrst %L1413
%L1399:
	skipn 0137(011)
	jrst %L1419
	jrst %L1425
%L1423:
	movei 012,2
%L1386:
	skipge 0777770(017)
	jrst %L1415
	move 1,0777770(017)
	pushj 17,dsys_close
%L1415:
	jumpl 016,%L1416
	move 1,016
	pushj 17,dsys_close
%L1416:
	jumpl 013,%L1417
	move 1,013
	pushj 17,dsys_close
%L1417:
	jumpe 015,%L1418
	move 1,011
	move 2,015
	move 3,0777771(017)
	move 4,014
	pushj 17,dsh_cancel_group
%L1418:
	skipe 0777767(017)
	jrst %L1419
	skipn 0137(011)
	jrst %L1419
	skipn 0136(011)
	jrst %L1419
%L1425:
	move 1,011
	pushj 17,dsh_tty_take
%L1419:
	move 1,012
%L1365:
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
%L1427:
	move 1,011
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,010
	pushj 17,dsh_exec_node
	jumpn 013,%L1435
	jumpn 1,%L1426
	jrst %L1430
%L1435:
	jumpe 1,%L1426
%L1430:
	move 1,011
	movei 2,1
	pushj 17,pf62_child
	move 2,1
	move 1,010
	pushj 17,dsh_exec_node
	move 012,1
	skipe 0140(010)
	jrst %L1426
	skipn 0142(010)
	jrst %L1427
%L1426:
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
	jrst %L1436
%L1460:
	movei 013,0777751(017)
	move 1,012
	move 2,010
	move 3,013
	movei 4,0
	pushj 17,dsh_expand_record
	jumpn 1,%L1444
	move 1,012
	move 2,015
	move 3,013
	movei 4,0
	pushj 17,dsh_var_set
	jumpe 1,%L1443
%L1444:
	movei 1,2
	jrst %L1436
%L1443:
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
	jrst %L1436
	skipe 0142(012)
	jrst %L1436
	addi 014,1
	ldb 4,[POINT 5,(011),15]
	move 3,014
	tlc 3,0400000
	tlc 4,0400000
	camge 3,4
	jrst %L1460
%L1436:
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
	jrst %L1501
	move 1,2
	movei 2,0
	pushj 17,ir58_arg
	move 2,1
	movei 016,0777746(017)
	move 1,014
	move 3,016
	movei 4,0
	pushj 17,dsh_expand_record
	jumpe 1,%L1464
%L1501:
	seto 1,
	jrst %L1463
%L1502:
	move 1,010
	movei 2,0
	pushj 17,pf62_child
	movem 1,(015)
	jrst %L1503
%L1464:
	move 1,010
	movei 2,0
	pushj 17,pf62_child
	move 010,1
	jumpe 1,%L1497
%L1495:
	move 4,(010)
	andi 4,037
	caie 4,017
	jrst %L1501
	ldb 4,[POINT 10,(010),30]
	aos 011,010
	sub 011,4
	subi 010,1
	movei 012,0
	ldb 4,[POINT 5,(010),15]
	cail 4,0
	cail 4,1
	trna
	jrst %L1499
%L1494:
	movei 013,0777762(017)
	move 1,014
	move 2,011
	move 3,013
	movei 4,0777776(017)
	pushj 17,dsh_expand_record
	jumpn 1,%L1501
	move 6,0777762(017)
	movem 6,(017)
	move 1,016
	move 2,013
	movei 3,0777776(017)
	movei 4,0
	pushj 17,dsh_wild_match
	jumpn 1,%L1502
	move 1,011
	pushj 17,dsh_record_words
	add 011,1
	addi 012,1
	ldb 4,[POINT 5,(010),15]
	move 3,012
	tlc 3,0400000
	tlc 4,0400000
	camge 3,4
	jrst %L1494
%L1499:
	move 1,010
	movei 2,1
	pushj 17,pf62_child
	move 010,1
	jumpn 1,%L1495
%L1497:
	setzm (015)
%L1503:
	movei 1,0
%L1463:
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
%L1505:
	movei 3,2
	skipn 2,0777774(017)
	jrst %L1504
	move 4,(2)
	andi 4,037
	jumpl 4,%L1540
	caile 4,020
	jrst %L1540
	jrst @%L1541(4)
%L1541:
	.word	.1510
	.word	.1511
	.word	.1515
	.word	.1515
	.word	.1515
	.word	.1533
	.word	.1523
	.word	.1515
	.word	.1524
	.word	.1526
	.word	.1526
	.word	.1534
	.word	.1539
	.word	.1538
	.word	.1527
	.word	.1540
	.word	.1532
%L1510:
	movei 3,0
	jrst %L1504
%L1511:
	setzm (017)
	setzm 0777777(017)
	setzm 0777776(017)
	setzm 0777775(017)
	move 1,011
	movei 3,0
	movei 4,1
	pushj 17,dsh_exec_simple_node
	jrst %L1542
%L1515:
	move 1,0777774(017)
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,011
	pushj 17,dsh_exec_node
	move 2,1
	skipe 0140(011)
	jrst %L1517
	skipn 0142(011)
	jrst %L1516
%L1517:
	move 3,2
	jrst %L1504
%L1516:
	move 1,0777774(017)
	move 4,(1)
	andi 4,037
	caie 4,3
	jrst %L1518
	move 3,2
	jumpn 2,%L1504
%L1518:
	move 4,(1)
	andi 4,037
	caie 4,4
	jrst %L1519
	movei 3,0
	jumpe 2,%L1504
%L1519:
	move 4,(1)
	andi 4,037
	caie 4,7
	jrst %L1520
	jumpe 2,%L1520
	movei 2,2
	pushj 17,pf62_child
	movem 1,0777774(017)
	movei 3,0
	jumpe 1,%L1504
	jrst %L1505
%L1520:
	move 1,0777774(017)
	movei 2,1
	pushj 17,pf62_child
	movem 1,0777774(017)
	jrst %L1505
%L1523:
	move 1,0777774(017)
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,011
	pushj 17,dsh_exec_node
	skipe 1
	tdza 3,3
	movei 3,1
	jrst %L1504
%L1524:
	move 1,011
	move 2,0777774(017)
	pushj 17,dsh_exec_for
	jrst %L1542
%L1526:
	move 3,(2)
	andi 3,037
	movei 6,012
	came 3,6
	tdza 3,3
	movei 3,1
	move 1,011
	pushj 17,dsh_exec_loop
	jrst %L1542
%L1527:
	move 1,011
	move 2,0777774(017)
	movei 3,0777774(017)
	pushj 17,dsh_case_select
	movei 3,2
	jumpn 1,%L1504
	movei 3,0
	movei 4,0777774(017)
	skipn (4)
	jrst %L1504
	jrst %L1505
%L1532:
	movei 010,0777774(017)
	move 1,(010)
	movei 2,0
	pushj 17,pf62_child
	movem 1,(010)
	jrst %L1505
%L1533:
	move 1,011
	movei 4,0777774(017)
	move 2,(4)
	movei 3,0
	jrst %L1543
%L1534:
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
	jrst %L1536
	caie 4,1
	jrst %L1535
%L1536:
	move 1,011
	move 2,3
	movei 3,1
%L1543:
	pushj 17,dsh_exec_pipeline
	jrst %L1542
%L1535:
	caie 4,020
	jrst %L1539
	move 1,011
	pushj 17,dsh_exec_background_group
	jrst %L1542
%L1538:
	move 1,011
	movei 4,0777774(017)
	move 2,(4)
	pushj 17,dsh_define_function
%L1542:
	move 3,1
	jrst %L1504
%L1539:
	movei 3,0176
	jrst %L1504
%L1540:
	movei 3,2
%L1504:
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
	jrst %L1557
%L1555:
	move 1,011
	pushj 17,dsh_record_kw
	move 012,1
	move 1,011
	pushj 17,dsh_record_words
	add 011,1
	cail 012,1
	cail 012,010
	jrst %L1551
	aoja 010,%L1548
%L1551:
	cail 012,010
	cail 012,014
	jrst %L1548
	hrroi 1,0777772
	sojl 010,%L1545	; decrement_and_branch_until_zero
%L1548:
	addi 013,1
	camge 013,014
	jrst %L1555
%L1557:
	movem 010,3(015)
	movei 1,0
%L1545:
	movei 0,010
	hrli 0,0777773(017)
	blt 0,015
	sub 017,[6,,6]
	popj 17,

	.globl	dsh_script_init
dsh_script_init:
	push 017,010
	move 010,1
	jumpe 1,%L1558
	move 1,(1)
	pushj 17,dsh_heap_free
	setzm (010)
	setzm 1(010)
	setzm 2(010)
	setzm 3(010)
%L1558:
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
	jrst %L1563
	hrroi 1,0777773
	cail 013,0
	cail 013,040
	jrst %L1562
	addi 013,1
%L1563:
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
	jumpn 1,%L1568
	movei 6,0777771(017)
	movem 6,0777776(017)
	skipe (6)
	jrst %L1567
%L1568:
	move 1,012
	jrst %L1562
%L1567:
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
	jumpn 1,%L1570
	move 1,015
	pushj 17,dsh_heap_alloc
	move 010,1
	hrroi 1,0777773
	jumpe 010,%L1562
	caml 012,011
	jrst %L1570
	move 2,010
	move 3,016
	move 4,011
%L1578:
	move 6,(3)
	movem 6,(2)
	addi 3,1
	addi 2,1
	sojn 4,%L1578	; decrement_and_branch_until_zero
%L1570:
	jumpe 013,%L1579
	move 4,010
	add 4,011
	movsi 6,2
	movem 6,(4)
	addi 011,1
%L1579:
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
	jumpn 1,%L1585
	movei 4,0777773(017)
	move 4,(4)
	move 6,0777776(017)
	came 4,(6)
	jrst %L1585
	move 011,(011)
	move 6,0777775(017)
	camn 011,(6)
	jrst %L1584
%L1585:
	camn 010,016
	jrst %L1586
	move 1,010
	pushj 17,dsh_heap_free
	jrst %L1587
%L1586:
	move 1,010
	move 2,1(014)
	pushj 17,dsh_heap_trim
%L1587:
	skipe 1,012
	jrst %L1562
	seto 1,
	jrst %L1562
%L1584:
	camn 010,016
	jrst %L1589
	move 1,016
	pushj 17,dsh_heap_free
%L1589:
	movem 010,(014)
	move 6,0777776(017)
	add 013,(6)
	movem 013,2(014)
	movem 015,1(014)
	movei 1,0
%L1562:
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
	jrst %L1593
	move 1,012
	pushj 17,dsh_script_init
	setzb 1,(016)
	jrst %L1592
%L1593:
	move 014,dsh_nodes_active
	hrroi 1,0777773
	cail 014,0
	cail 014,020
	jrst %L1592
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
	jumpe 1,%L1597
	skipn 4,1(012)
	jrst %L1620
	move 3,010
	add 3,011
	add 3,4
	add 4,011
	move 2,011
%L1603:
	subi 3,1
	subi 4,1
	move 6,(4)
	movem 6,(3)
	came 4,2
	jrst %L1603
%L1620:
	move 015,011
	add 015,010
	setzm (012)
	jrst %L1605
%L1597:
	move 1,013
	pushj 17,dsh_heap_alloc
	move 011,1
	hrroi 1,0777773
	jumpe 011,%L1592
%L1605:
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
	jumpn 013,%L1614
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
%L1614:
	move 1,011
	pushj 17,dsh_heap_free
	move 1,013
%L1592:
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
	jumpe 1,%L1623
	jumpe 010,%L1623
	jumpe 3,%L1623
	jumpe 4,%L1623
	jumpn 015,%L1622
%L1623:
	seto 4,
	jrst %L1621
%L1622:
	setzm (015)
	move 6,0134(1)
	movem 6,(4)
	move 011,2(010)
	move 014,1(010)
	move 1,010
	pushj 17,dsh_script_append
	move 4,1
	jumpn 1,%L1621
	came 011,2(010)
	jrst %L1625
	skipe 4,3(010)
	movei 4,1
	movem 4,(015)
	jrst %L1631
%L1625:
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
	jumpn 1,%L1621
	skipn 3(010)
	jrst %L1630
	movei 6,1
	movem 6,(015)
%L1631:
	movei 4,0
	jrst %L1621
%L1630:
	move 1,013
	move 2,010
	move 3,012
	pushj 17,dsh_script_execute
	move 4,1
%L1621:
	move 1,4
	movei 0,010
	hrli 0,0777773(017)
	blt 0,015
	sub 017,[6,,6]
	popj 17,

	.globl	dsh_script_finish
dsh_script_finish:
	jumpe 1,%L1634
	jumpe 2,%L1634
	jumpn 3,%L1633
%L1634:
	seto 4,
	jrst %L1632
%L1633:
	hrroi 4,0777772
	skipn 3(2)
	jrst dsh_script_execute
%L1632:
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
	jumpn 1,%L1637
	move 1,012
	move 2,011
	movei 3,(017)
	pushj 17,dsh_script_execute
	move 010,1
%L1637:
	move 1,011
	pushj 17,dsh_script_init
	jumpn 010,%L1640
	movei 4,(017)
	move 1,(4)
	jrst %L1636
%L1640:
	movei 1,2
	move 2,[POINT 9,%LLC6,8]
	pushj 17,u_puts
	movei 1,2
	pushj 17,u_crlf
	movei 1,2
%L1636:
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
