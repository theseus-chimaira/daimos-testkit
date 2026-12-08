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
	skipe 0142(6)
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
	push 017,010
	push 017,011
	push 017,012
	move 010,1
	skipl 6,0142(1)
	cail 6,3
	jrst %L76
	jumpn 3,%L75
%L76:
	movei 1,2
	jrst %L74
%L75:
	move 012,0131(1)
	move 011,0130(1)
	addi 4,1
	movem 4,0130(1)
	subi 3,1
	movem 3,0131(1)
	aos 0142(1)
	setzm 0140(1)
	setzm 0141(1)
	move 2,(2)
	subi 2,1
	pushj 17,dsh_exec_node
	skipn 0140(010)
	jrst %L77
	move 1,0141(010)
	setzm 0140(010)
%L77:
	sos 0142(010)
	movem 011,0130(010)
	movem 012,0131(010)
%L74:
	pop 017,012
	pop 017,011
	pop 017,010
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

dsh_assign_pair:
	add 017,[034,,034]
	movei 0,0777745(017)
	hrli 0,010
	blt 0,0777750(017)
	move 010,1
	move 011,4
	movei 012,0777751(017)
	movei 013,0777765(017)
	move 1,2
	move 2,3
	move 3,012
	move 4,013
	pushj 17,dsh_split_assignment
	movei 4,2
	jumpn 1,%L99
	move 1,010
	move 2,012
	move 3,013
	move 4,011
	pushj 17,dsh_var_set
	skipe 4,1
	movei 4,1
%L99:
	move 1,4
	movei 0,010
	hrli 0,0777745(017)
	blt 0,013
	sub 017,[034,,034]
	popj 17,

dsh_parse_octal:
	add 017,[2,,2]
	movem 010,0777777(017)
	move 010,2
	move 2,(1)
	seto 4,
	cail 2,0
	cail 2,4
	jrst %L113
	addi 1,1
	movei 6,0777
	movem 6,(017)
	movei 3,0
	movei 4,010
	pushj 17,u_s6_uint
	seto 4,
	jumpl 1,%L113
	movem 1,(010)
	movei 4,0
%L113:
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
	jumpl 1,%L116
	movem 1,(010)
	movei 4,0
%L116:
	move 1,4
	move 010,0777777(017)
	sub 017,[2,,2]
	popj 17,

dsh_builtin_source:
	push 017,010
	push 017,011
	push 017,012
	move 010,1
	move 4,2
	tlc 4,0400000
	movei 6,2
	camg 4,[-0377777777777]
	jrst %L118
	move 012,0131(1)
	move 011,0130(1)
	camg 4,[-0377777777776]
	jrst %L120
	move 6,3
	addi 6,2
	movem 6,0130(1)
	subi 2,2
	movem 2,0131(1)
%L120:
	move 2,1(3)
	pushj 17,dsh_execute_counted_file
	movem 011,0130(010)
	movem 012,0131(010)
	move 6,1
%L118:
	move 1,6
	pop 017,012
	pop 017,011
	pop 017,010
	popj 17,

dsh_alias_find:
	push 017,010
	push 017,011
	push 017,012
	move 010,1
	move 012,2
	movei 011,0
	addi 010,0100
%L131:
	move 2,(010)
	addi 010,1
	jumpe 2,%L124
	move 1,012
	pushj 17,dsh_s6_equal_record
	jumpn 1,%L123
%L124:
	addi 011,1
	caig 011,7
	jrst %L131
%L123:
	move 1,011
	pop 017,012
	pop 017,011
	pop 017,010
	popj 17,

dsh_alias_value:
	move 3,1
	addi 1,1
	move 4,(3)
	addi 4,5
	move 6,4
	move 7,6
	ash 6,-43
	divi 6,6
	add 1,6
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
	jrst %L136
	move 6,1(1)
	came 6,[-0122136232637]
	jrst %L150
	move 4,2(1)
	lsh 4,-036
	movei 1,020
	cain 4,063
	jrst %L135
	jrst %L150
%L136:
	cail 5,1
	cail 5,7
	jrst %L150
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
	jumpe 2,%L150
%L146:
	move 1,6
	camn 3,names%0(6)
	jrst %L135
	addi 6,1
	cail 6,0
	cail 6,020
	trna
	jrst %L146
%L150:
	seto 1,
%L135:
	popj 17,

dsh_builtin_counted:
	add 017,[054,,054]
	movei 0,0777725(017)
	hrli 0,010
	blt 0,0777731(017)
	move 012,1
	move 011,3
	move 010,4
	move 4,2
	tlc 4,0400000
	movei 3,0
	camle 4,[-0377777777777]
	move 3,1(011)
	jumpl 010,%L374
	caile 010,020
	jrst %L374
	jrst @%L375(010)
%L375:
	.word	.157
	.word	.164
	.word	.167
	.word	.211
	.word	.220
	.word	.255
	.word	.264
	.word	.272
	.word	.374
	.word	.374
	.word	.157
	.word	.306
	.word	.309
	.word	.309
	.word	.309
	.word	.310
	.word	.367
%L157:
	camle 4,[-0377777777776]
	jrst %L324
	caie 010,012
	jrst %L158
	skipn 0142(012)
	jrst %L324
%L158:
	move 6,0132(012)
	movem 6,0777776(017)
	caie 2,2
	jrst %L160
	move 1,3
	movei 2,0
	movei 3,0777776(017)
	pushj 17,dsh_parse_uint
	movei 6,2
	jumpn 1,%L151
%L160:
	movei 4,0777776(017)
	move 1,(4)
	andi 1,0377
	movem 1,(4)
	caie 010,012
	jrst %L163
	movei 6,1
	movem 6,0140(012)
	movem 1,0141(012)
	jrst %L383
%L163:
	movei 6,1
	movem 6,0136(012)
	movem 1,0137(012)
	jrst %L371
%L164:
	caie 2,2
	jrst %L201
	move 1,1(011)
	pushj 17,dsys_chdir
	movei 6,0
	jumpe 1,%L151
	jrst %L201
%L167:
	cain 2,2
	jrst %L169
	caie 2,3
	jrst %L170
	movei 013,0777732(017)
	move 1,013
	move 2,3
	pushj 17,dsh_s6_from_counted
	jumpn 1,%L324
	movei 010,0777746(017)
	move 1,010
	move 2,2(011)
	pushj 17,dsh_s6_from_counted
	jumpn 1,%L324
	move 1,012
	move 2,013
	move 3,010
	jrst %L386
%L170:
	movei 6,2
	caie 2,1
	jrst %L151
	movei 011,0
%L210:
	movei 010,0777732(017)
	movei 013,0777746(017)
	move 1,012
	move 2,011
	move 3,010
	move 4,013
	pushj 17,dsh_var_at
	movei 6,1
	jumpl 1,%L151
	jumpe 1,%L190
	movei 1,1
	move 2,010
	pushj 17,u_put_s6
	jumpn 1,%L201
	movei 1,1
	movei 2,075
	pushj 17,u_putc
	jumpn 1,%L201
	movei 1,1
	move 2,013
	pushj 17,u_put_s6
	jumpn 1,%L201
	movei 1,1
	pushj 17,u_crlf
	jumpe 1,%L190
%L201:
	movei 6,1
	jrst %L151
%L190:
	addi 011,1
	movei 6,0
	caile 011,077
	jrst %L151
	jrst %L210
%L211:
	caie 2,2
	jrst %L324
	movei 010,0777732(017)
	move 1,010
	move 2,3
	pushj 17,dsh_s6_from_counted
	jumpn 1,%L324
	move 1,012
	move 2,010
	pushj 17,dsh_var_unset
	jrst %L385
%L220:
	movei 6,2
	caie 2,2
	jrst %L151
%L169:
	movei 013,0777762(017)
	move 1,013
	move 2,3
	pushj 17,dsh_s6_from_counted
	movei 6,2
	jumpn 1,%L151
	move 1,013
	pushj 17,dsh_find_equal
	move 3,1
	jumpl 1,%L229
	caie 010,2
	jrst %L230
	movei 6,2
	jumpe 1,%L151
%L230:
	movei 6,4
	came 010,6
	tdza 4,4
	movei 4,1
	move 1,012
	move 2,013
	pushj 17,dsh_assign_pair
	jrst %L383
%L229:
	movei 6,2
	cain 010,2
	jrst %L151
	move 1,012
	move 2,013
	pushj 17,dsh_var_get
	move 010,1
	movei 011,0777746(017)
	move 1,011
	pushj 17,dsh_s6_clear
	jumpe 010,%L244
	move 1,011
	move 2,010
	pushj 17,dsh_s6_copy
%L244:
	move 1,012
	move 2,013
	move 3,011
	movei 4,1
	jrst %L384
%L255:
	caie 2,1
	jrst %L256
	movei 1,031
	movei 2,0
	pushj 17,dsys_procctl
	move 010,1
	movei 6,1
	jumpl 1,%L151
	movei 1,031
	move 2,010
	pushj 17,dsys_procctl
	movei 011,0
	movei 1,1
	move 2,010
	movei 3,3
	pushj 17,u_put_octal
	jumpn 1,%L259
	movei 1,1
	pushj 17,u_crlf
	jumpe 1,%L258
%L259:
	movei 011,1
%L258:
	move 6,011
	jrst %L151
%L256:
	caie 2,2
	jrst %L324
	move 1,3
	movei 2,0777777(017)
	pushj 17,dsh_parse_octal
	jumpn 1,%L324
	movei 4,0777777(017)
	move 2,(4)
	andi 2,0777
	movei 1,031
	pushj 17,dsys_procctl
	move 6,1
	lsh 6,-043
	jrst %L151
%L264:
	movei 6,2
	camle 4,[-0377777777776]
	jrst %L151
	movei 6,1
	movem 6,(017)
	caie 2,2
	jrst %L266
	move 1,3
	movei 2,0
	movei 3,(017)
	pushj 17,dsh_parse_uint
	movei 6,2
	jumpn 1,%L151
%L266:
	movei 7,(017)
	move 2,(7)
	move 3,2
	tlc 3,0400000
	move 1,0131(012)
	move 4,1
	tlc 4,0400000
	movei 6,1
	camle 3,4
	jrst %L151
	jumpe 2,%L371
	addm 2,0130(012)
	sub 1,2
	movem 1,0131(012)
	jrst %L371
%L272:
	caie 2,2
	jrst %L324
	movei 011,0777732(017)
	move 1,011
	move 2,3
	pushj 17,dsh_s6_from_counted
	jumpn 1,%L324
	movei 1,030
	movei 2,0
	pushj 17,dsys_procctl
	jumpge 1,%L277
	movei 2,0777746(017)
	addi 2,1
	movei 1,0
	movei 3,013
	pushj 17,u_text_getpacked_fd
	movei 6,1
	cail 1,0
	cail 1,0101
	jrst %L151
	movem 1,0777746(017)
	jrst %L285
%L277:
	movei 010,0777746(017)
	move 1,010
	pushj 17,dsh_s6_clear
%L288:
	movei 1,0
	pushj 17,dsys_readchar
	move 2,1
	movei 6,1
	jumpl 1,%L151
	cain 1,015
	jrst %L285
	cain 1,012
	jrst %L285
	cail 1,0141
	cail 1,0173
	jrst %L294
	subi 2,040
%L294:
	cail 2,040
	cail 2,0140
	jrst %L288
	move 1,010
	pushj 17,dsh_s6_append
	movei 6,1
	jumpn 1,%L151
	jrst %L288
%L285:
	move 1,012
	move 2,011
	movei 3,0777746(017)
%L386:
	movei 4,0
%L384:
	pushj 17,dsh_var_set
%L385:
	skipe 6,1
	movei 6,1
	jrst %L151
%L306:
	move 1,012
	pushj 17,dsh_builtin_jobs
	jrst %L383
%L309:
	move 1,012
	move 4,010
	pushj 17,dsh_builtin_job_control
%L383:
	move 6,1
	jrst %L151
%L310:
	caie 2,1
	jrst %L311
	addi 012,0100
	movei 011,7
%L322:
	move 010,(012)
	addi 012,1
	jumpe 010,%L314
	movei 1,1
	move 2,010
	pushj 17,u_put_s6
	movei 1,1
	movei 2,075
	pushj 17,u_putc
	move 1,010
	pushj 17,dsh_alias_value
	move 2,1
	movei 1,1
	pushj 17,u_put_s6
	movei 1,1
	pushj 17,u_crlf
%L314:
	movei 6,0
	sojl 011,%L151	; decrement_and_branch_until_zero
	jrst %L322
%L311:
	caie 2,2
	jrst %L324
	movei 010,0777762(017)
	move 1,010
	move 2,3
	pushj 17,dsh_s6_from_counted
	jumpn 1,%L324
	move 1,010
	pushj 17,dsh_find_equal
	move 3,1
	jumpg 1,%L323
%L324:
	movei 6,2
	jrst %L151
%L323:
	movei 013,0777732(017)
	movei 014,0777746(017)
	move 1,010
	move 2,3
	move 3,013
	move 4,014
	pushj 17,dsh_split_assignment
	movei 6,2
	jumpn 1,%L151
	move 1,012
	move 2,013
	pushj 17,dsh_alias_find
	move 011,1
	caie 1,010
	jrst %L346
	movei 011,0
	move 3,012
	addi 3,0100
%L352:
	move 4,(3)
	addi 3,1
	jumpe 4,%L348
	addi 011,1
	caig 011,7
	jrst %L352
%L348:
	movei 6,1
	cain 011,010
	jrst %L151
	move 010,012
	add 010,011
	movei 1,016
	pushj 17,dsh_heap_alloc
	movem 1,0100(010)
	movei 6,1
	jumpe 1,%L151
%L346:
	add 012,011
	move 010,0100(012)
	move 1,013
	move 2,010
	pushj 17,dsh_record_copy
	add 010,1
	move 1,014
	move 2,010
	pushj 17,dsh_record_copy
	jrst %L371
%L367:
	movei 6,2
	caie 2,2
	jrst %L151
	move 1,012
	move 2,3
	pushj 17,dsh_alias_find
	move 011,1
	cain 1,010
	jrst %L371
	move 010,012
	add 010,1
	move 1,0100(010)
	pushj 17,dsh_heap_free
	setzm 0100(010)
%L371:
	movei 6,0
	jrst %L151
%L374:
	seto 6,
%L151:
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
	jumpl 2,%L387
	jrst %L388
%L412:
	movei 010,1
	jrst %L392
%L413:
	movei 010,2
	jrst %L392
%L388:
	movei 013,0777753(017)
	move 1,013
	pushj 17,u_text_open_fd
	move 1,012
	pushj 17,dsh_script_init
	setzb 010,0777777(017)
%L391:
	move 1,013
	pushj 17,dsh_read_line
	camn 1,[-1]
	jrst %L392
	jumpl 1,%L412
	setzm 0777776(017)
	movei 4,0777776(017)
	movem 4,(017)
	move 1,011
	move 2,012
	movei 3,dsh_transient_v43
	movei 4,0777777(017)
	pushj 17,dsh_script_feed
	move 010,1
	jumpn 1,%L413
	movei 4,0777777(017)
	move 4,(4)
	movem 4,0132(011)
	skipn 0136(011)
	jrst %L391
%L392:
	jumpn 010,%L405
	skipe 0136(011)
	jrst %L405
	move 1,011
	move 2,012
	movei 3,0777777(017)
	pushj 17,dsh_script_finish
	jumpn 1,%L408
	movei 4,0777777(017)
	move 010,(4)
	jrst %L405
%L408:
	movei 010,2
%L405:
	move 1,012
	pushj 17,dsh_script_init
	move 1,013
	pushj 17,u_text_close
	move 1,010
%L387:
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
	jumpn 1,%L433
	move 1,010
	movei 2,dsh_transient_v43
	pop 017,010
	jrst dsh_execute_counted_file
%L433:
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
	jrst %L435
	camle 010,014
	jrst %L437
	add 012,(011)
	move 1,013
	move 2,012
	pushj 17,dsh_record_copy
%L437:
	movem 010,(011)
	movei 1,0
%L435:
	movei 0,010
	hrli 0,0777774(017)
	blt 0,014
	sub 017,[5,,5]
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
	jrst %L444
	caile 3,0100
	jrst %L444
	caig 5,0146
	jumpn 4,%L443
%L444:
	seto 1,
	jrst %L440
%L443:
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
	jrst %L440
	camle 013,016
	jrst %L446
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
%L446:
	movem 013,(015)
	movei 1,0
%L440:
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
	move 016,3
	move 015,0777767(017)
	movei 6,6
	movem 6,(017)
	skipl 6,(4)
	cail 6,0101
	jrst %L452
	movei 3,(017)
	pushj 17,dsh_append_record
	jumpe 1,%L451
%L452:
	seto 4,
	jrst %L450
%L451:
	movei 012,0
	caml 012,015
	jrst %L483
	move 010,0777766(017)
%L463:
	move 1,011
	move 2,013
	movei 3,(017)
	move 4,(010)
	addi 010,1
	pushj 17,dsh_append_record
	seto 4,
	jumpn 1,%L450
	addi 012,1
	camge 012,015
	jrst %L463
%L483:
	setzb 014,012
	move 010,016
%L475:
	move 4,(010)
	and 4,[0200000000000]
	jumpe 4,%L466
	move 1,011
	move 2,013
	movei 3,(017)
	move 4,010
	pushj 17,dsh_append_env_record
	seto 4,
	jumpn 1,%L450
	addi 014,1
%L466:
	addi 010,1
	addi 012,1
	caig 012,077
	jrst %L475
	movei 1,(017)
	move 2,(017)
	addi 2,3
	seto 4,
	caile 2,0300
	jrst %L450
	move 4,2
	camle 2,013
	jrst %L450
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
	movem 015,4(011)
	movem 014,5(011)
	move 4,2
%L450:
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
	jumpl 1,%L488
	cail 1,0
	cail 1,061
	trna
	jrst %L493
	pushj 17,dsh_heap_alloc
	move 011,1
	movei 4,2
	jumpe 1,%L488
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
	jrst %L493
	move 1,011
	pushj 17,dsh_heap_free
	movei 4,2
	jrst %L488
%L493:
	move 1,011
	pushj 17,dsys_run
	move 010,1
	camn 011,[dsh_transient_v43]
	jrst %L497
	move 1,011
	pushj 17,dsh_heap_free
%L497:
	jumpge 010,%L501
	move 1,012
	movei 2,dsh_transient_v43
	movei 3,022
	pushj 17,dsh_s6_pack
	jumpn 1,%L502
	movei 1,dsh_transient_v43
	movei 2,0777764(017)
	pushj 17,dsys_stat
	movei 4,0176
	jumpe 1,%L488
%L502:
	movei 4,0177
	jrst %L488
%L501:
	skipn 0777747(017)
	jrst %L510
	move 6,0777747(017)
	movem 010,(6)
%L510:
	movei 4,0
%L488:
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
	jumpn 1,%L511
	skipn (010)
	jrst %L513
	move 2,(010)
	subi 2,1
	move 1,010
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L513
	move 1,010
	movei 2,057
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L511
%L513:
	move 1,010
	move 2,0777776(017)
	pushj 17,dsh_s6_append_s6
	move 4,1
%L511:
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
	jrst %L531
%L529:
	camn 010,(011)
	jrst %L523
	move 1,011
	move 2,010
	pushj 17,dsh_s6_get
	caie 1,072
	jrst %L521
%L523:
	movei 013,0777760(017)
	move 6,0777747(017)
	movem 6,(017)
	move 1,013
	move 2,011
	move 3,012
	move 4,010
	pushj 17,dsh_make_path
	movei 4,2
	jumpn 1,%L518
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
	jrst %L518
	move 012,010
	addi 012,1
%L521:
	addi 010,1
	camg 010,(011)
	jrst %L529
%L531:
	movei 4,0177
%L518:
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
	jrst %L542
%L538:
	move 1,011
	move 2,010
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L543
	addi 010,1
	camge 010,(011)
	jrst %L538
%L542:
	move 1,012
	pushj 17,dsh_path_value
	move 2,1
	movei 1,0177
	jumpe 2,%L532
	jrst %L540
%L543:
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
	jrst %L532
%L540:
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
%L532:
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
	skipn 0134(010)
	jrst %L544
	movei 1,014
	move 2,011
	pop 017,011
	pop 017,010
	jrst dsys_procctl
%L544:
	pop 017,011
	pop 017,010
	popj 17,

dsh_tty_take:
	push 017,010
	move 010,1
	skipn 0134(1)
	jrst %L547
	movei 1,014
	move 2,0133(010)
	pushj 17,dsys_procctl
%L547:
	skipn 0135(010)
	jrst %L546
	movei 1,027
	movei 2,0
	pop 017,010
	jrst dsys_procctl
%L546:
	pop 017,010
	popj 17,

dsh_tty_mode:
	movei 1,026
	movei 2,0
	pushj 17,dsys_procctl
	move 4,1
	andi 4,7
	jumpge 1,%L551
	movei 4,017
%L551:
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
	jumpn 1,%L552
	skipn 0135(012)
	jrst %L555
	move 1,012
	move 2,(011)
	movei 3,7
	pushj 17,dsh_tty_give
%L555:
	move 1,(011)
	movei 2,0777773(017)
	movei 3,0
	pushj 17,dsys_wait
	move 010,1
	movei 013,017
	came 1,(011)
	jrst %L557
	skipn 0134(012)
	jrst %L557
	pushj 17,dsh_tty_mode
	move 013,1
%L557:
	skipn 0135(012)
	jrst %L558
	move 1,012
	pushj 17,dsh_tty_take
%L558:
	movei 1,2
	came 010,(011)
	jrst %L552
	movei 1,0777773(017)
	ldb 011,[POINT 2,(1),17]
	caie 011,1
	jrst %L560
	hrrz 1,(1)
	jrst %L552
%L560:
	caie 011,2
	jrst %L561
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
	jrst %L552
%L561:
	movei 1,2
%L552:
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
	jrst %L574
%L573:
	caml 010,0777767(017)
	jrst %L567
	move 1,(017)
	move 2,010
	pushj 17,dsh_s6_get
	move 011,1
	caie 1,052
	jrst %L568
	move 1,014
	move 2,010
	pushj 17,dsh_mask_test
	jumpn 1,%L568
	move 016,010
	addi 010,1
	move 015,012
	jrst %L564
%L568:
	caie 011,077
	jrst %L571
	move 1,014
	move 2,010
	pushj 17,dsh_mask_test
	jumpe 1,%L570
%L571:
	move 1,013
	move 2,012
	pushj 17,dsh_s6_get
	came 011,1
	jrst %L567
%L570:
	addi 010,1
	aoja 012,%L564
%L567:
	movei 1,0
	jumpl 016,%L563
	move 010,016
	addi 010,1
	aos 012,015
%L564:
	camge 012,(013)
	jrst %L573
	jrst %L574
%L578:
	addi 010,1
%L574:
	caml 010,0777767(017)
	jrst %L575
	move 1,(017)
	move 2,010
	pushj 17,dsh_s6_get
	caie 1,052
	jrst %L575
	move 1,014
	move 2,010
	pushj 17,dsh_mask_test
	jumpe 1,%L578
%L575:
	came 010,0777767(017)
	tdza 1,1
	movei 1,1
%L563:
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

dsh_alias_expand:
	add 017,[021,,021]
	movei 0,0777760(017)
	hrli 0,010
	blt 0,0777764(017)
	move 012,1
	move 013,2
	movei 3,0
	skipn 3(2)
	jrst %L584
	move 011,4(2)
	move 6,(011)
	caie 6,5
	jrst %L587
	move 4,1(011)
	lsh 4,-6
	camn 4,[04154514163]
	jrst %L584
%L587:
	move 1,012
	move 2,011
	pushj 17,dsh_alias_find
	move 010,1
	movei 3,0
	cain 1,010
	jrst %L584
	add 012,1
	move 1,0100(012)
	pushj 17,dsh_alias_value
	move 011,1
	move 1,013
	movei 2,0
	pushj 17,dsh_argv_erase
	setzb 012,010
	caml 010,(011)
	jrst %L616
%L613:
	movei 014,0777765(017)
	move 1,014
	pushj 17,dsh_s6_clear
	caml 012,(011)
	jrst %L600
%L606:
	move 2,012
	addi 012,1
	move 1,011
	pushj 17,dsh_record_get
	move 2,1
	cain 1,040
	jrst %L600
	move 1,014
	pushj 17,dsh_s6_append
	seto 3,
	jumpn 1,%L584
	camge 012,(011)
	jrst %L606
%L600:
	skipn 0777765(017)
	jrst %L594
	move 1,013
	move 2,010
	movei 3,0777765(017)
	pushj 17,dsh_argv_insert
	seto 3,
	jumpn 1,%L584
	addi 010,1
%L594:
	camge 012,(011)
	jrst %L613
%L616:
	skipn 1,010
	seto 1,
	move 3,1
%L584:
	move 1,3
	movei 0,010
	hrli 0,0777760(017)
	blt 0,014
	sub 017,[021,,021]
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
	jrst %L629
%L627:
	move 1,010
	move 2,011
	pushj 17,dsh_record_get
	cain 1,052
	jrst %L626
	caie 1,077
	jrst %L623
%L626:
	move 1,012
	move 2,011
	pushj 17,dsh_mask_test
	movei 4,1
	jumpe 1,%L620
%L623:
	addi 011,1
	hrrz 4,(010)
	move 3,011
	tlc 3,0400000
	tlc 4,0400000
	camge 3,4
	jrst %L627
%L629:
	movei 4,0
%L620:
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
	jrst %L631
	movei 4,(010)
	hrl 4,2
	blt 4,013(010)
%L631:
	skipn 4,(1)
	jrst %L633
	caie 4,1
	jrst %L634
	movei 2,0
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L633
%L634:
	move 1,010
	movei 2,057
	pushj 17,dsh_s6_append
	jumpn 1,%L635
%L633:
	move 1,010
	move 2,011
	pop 017,011
	pop 017,010
	jrst dsh_s6_append_s6
%L635:
	seto 1,
	pop 017,011
	pop 017,010
	popj 17,

dsh_glob_walk:
	add 017,[026,,026]
	movem 016,0777753(017)
	movei 0,0777754(017)
	hrli 0,010
	blt 0,0777761(017)
	move 012,1
	move 015,2
	move 011,3
	move 016,0777747(017)
	movei 1,0777762(017)
	hrl 1,4
	blt 1,0777775(017)
	movei 013,0777762(017)
%L658:
	jrst %L659
%L663:
	addi 011,1
%L659:
	caml 011,(012)
	jrst %L708
	move 1,012
	move 2,011
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L663
	camge 011,(012)
	jrst %L664
%L708:
	skipn 0777751(017)
	jrst %L665
	move 1,013
	movei 2,dsh_transient_v43
	movei 3,022
	pushj 17,dsh_s6_pack
	jumpn 1,%L712
	movei 1,dsh_transient_v43
	movei 2,dsh_transient_v43+022
	pushj 17,dsys_stat
	jumpn 1,%L712
%L665:
	move 1,0777750(017)
	move 2,(016)
	move 3,013
	pushj 17,dsh_argv_insert
	seto 4,
	jumpn 1,%L636
	aos (016)
	jrst %L712
%L664:
	move 014,011
	movei 010,0
	caml 011,(012)
	jrst %L670
%L675:
	move 1,012
	move 2,011
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L670
	cain 1,052
	jrst %L674
	caie 1,077
	jrst %L673
%L674:
	move 1,015
	move 2,011
	pushj 17,dsh_mask_test
	jumpn 1,%L673
	movei 010,1
%L673:
	addi 011,1
	camge 011,(012)
	jrst %L675
%L670:
	jumpn 010,%L676
	skipn 4,0777762(017)
	jrst %L677
	caie 4,1
	jrst %L678
	movei 1,0777762(017)
	movei 2,0
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L677
%L678:
	movei 1,0777762(017)
	movei 2,057
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L636
%L677:
	move 010,014
	caml 014,011
	jrst %L659
%L688:
	move 1,012
	move 2,010
	pushj 17,dsh_s6_get
	move 2,1
	movei 1,0777762(017)
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L636
	addi 010,1
	camge 010,011
	jrst %L688
	jrst %L659
%L676:
	skipe (013)
	jrst %L689
	movei 6,1
	movem 6,dsh_transient_v43
	movsi 6,0160000
	movem 6,dsh_transient_v43+1
	jrst %L690
%L689:
	move 1,013
	movei 2,dsh_transient_v43
	movei 3,022
	pushj 17,dsh_s6_pack
	movei 4,0
	jumpn 1,%L636
%L690:
	movei 1,dsh_transient_v43
	movei 2,0
	pushj 17,dsys_open
	move 010,1
	movei 4,0
	jumpl 1,%L636
%L693:
	move 1,010
	movei 2,dsh_transient_v43
	pushj 17,dsys_dirread
	jumple 1,%L694
	skipl 6,dsh_transient_v43
	cail 6,031
	jrst %L693
	movei 1,dsh_transient_v43+022
	movei 2,dsh_transient_v43
	pushj 17,dsh_s6_from_counted
	jumpn 1,%L693
	movem 011,(017)
	movei 1,dsh_transient_v43+022
	move 2,012
	move 3,015
	move 4,014
	pushj 17,dsh_wild_match
	jumpe 1,%L693
	movei 1,dsh_transient_v43+036
	move 2,013
	movei 3,dsh_transient_v43+022
	pushj 17,dsh_path_join
	jumpn 1,%L703
	movei 6,1
	movem 6,(017)
	move 6,0777750(017)
	movem 6,0777777(017)
	movem 016,0777776(017)
	move 1,012
	move 2,015
	move 3,011
	movei 4,dsh_transient_v43+036
	pushj 17,dsh_glob_walk
	jumpe 1,%L693
%L703:
	move 1,010
	pushj 17,dsys_close
	seto 4,
	jrst %L636
%L694:
	move 1,010
	pushj 17,dsys_close
%L712:
	movei 4,0
%L636:
	move 1,4
	move 016,0777753(017)
	movei 0,010
	hrli 0,0777754(017)
	blt 0,015
	sub 017,[026,,026]
	popj 17,

dsh_glob_argv:
	add 017,[047,,047]
	movem 016,0777732(017)
	movei 0,0777733(017)
	hrli 0,010
	blt 0,0777740(017)
	move 012,1
	move 014,2
	movem 3,0777772(017)
	move 6,3(1)
	movem 6,0777774(017)
	jumpe 3,%L714
	addi 014,2
%L714:
	setzm 0777771(017)
	setzb 6,0777773(017)
	caml 6,0777774(017)
	jrst %L752
%L750:
	move 6,0777773(017)
	camge 6,0777772(017)
	jrst %L719
	move 011,014
	addi 014,2
	jrst %L720
%L719:
	movei 011,0
%L720:
	move 4,012
	add 4,0777771(017)
	move 1,4(4)
	move 2,011
	pushj 17,dsh_has_wild
	jumpn 1,%L721
	aos 0777771(017)
	jrst %L717
%L721:
	movei 016,0777741(017)
	move 4,012
	add 4,0777771(017)
	move 1,016
	move 2,4(4)
	pushj 17,dsh_s6_from_counted
	move 1,012
	move 2,0777771(017)
	pushj 17,dsh_argv_erase
	movei 013,0777755(017)
	move 1,013
	pushj 17,dsh_s6_clear
	setzm 0777775(017)
	skipn 0777741(017)
	jrst %L730
	move 1,016
	movei 2,0
	pushj 17,dsh_s6_get
	caie 1,057
	jrst %L730
	move 1,013
	movei 2,057
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L713
	movei 6,1
	movem 6,0777775(017)
%L730:
	move 015,0777771(017)
	setzm (017)
	movem 012,0777777(017)
	movei 010,0777771(017)
	movem 010,0777776(017)
	move 1,016
	move 2,011
	move 3,0777775(017)
	move 4,013
	pushj 17,dsh_glob_walk
	seto 4,
	jumpn 1,%L713
	move 2,(010)
	came 2,015
	jrst %L717
	move 1,012
	move 3,016
	pushj 17,dsh_argv_insert
	seto 4,
	jumpn 1,%L713
	aos (010)
%L717:
	aos 6,0777773(017)
	camge 6,0777774(017)
	jrst %L750
%L752:
	movei 4,0
%L713:
	move 1,4
	move 016,0777732(017)
	movei 0,010
	hrli 0,0777733(017)
	blt 0,015
	sub 017,[047,,047]
	popj 17,

dsh_builtin_fds_restore:
	push 017,010
	push 017,011
	move 011,1
	move 010,2
	jumpl 1,%L754
	movei 2,0
	pushj 17,dsys_dup2
	move 1,011
	pushj 17,dsys_close
%L754:
	jumpl 010,%L753
	move 1,010
	movei 2,1
	pushj 17,dsys_dup2
	move 1,010
	pop 017,011
	pop 017,010
	jrst dsys_close
%L753:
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
	jumpe 1,%L757
	movei 1,0
	pushj 17,dsys_dup
	movem 1,(011)
	jumpl 1,%L760
	move 1,012
	movei 2,0
	pushj 17,dsys_dup2
	jumpl 1,%L760
%L757:
	cain 013,1
	jrst %L761
	movei 1,1
	pushj 17,dsys_dup
	movem 1,(010)
	jumpl 1,%L760
	move 1,013
	movei 2,1
	pushj 17,dsys_dup2
	jumpl 1,%L760
%L761:
	movei 1,0
	jrst %L756
%L760:
	move 1,(011)
	move 2,(010)
	pushj 17,dsh_builtin_fds_restore
	setom (010)
	setom (011)
	seto 1,
%L756:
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
	jrst %L766
	move 1,2
	movei 2,dsh_transient_v43
	pushj 17,dsh_plain_record
	movei 1,dsh_transient_v43
	movei 2,0
	pushj 17,dsys_open
	move 011,1
	seto 1,
	jumpl 011,%L765
	move 1,010
	pushj 17,dsh_record_words
	add 010,1
%L766:
	trnn 013,2
	jrst %L775
	move 1,010
	movei 2,dsh_transient_v43
	pushj 17,dsh_plain_record
	movei 2,015
	trnn 013,4
	movei 2,031
	movei 1,dsh_transient_v43
	pushj 17,dsys_open
	move 012,1
	jumpge 1,%L775
	camn 011,014
	jrst %L785
	move 1,011
	pushj 17,dsys_close
%L785:
	seto 1,
	jrst %L765
%L775:
	movem 011,@0777772(017)
	movem 012,@0777771(017)
	movei 1,0
%L765:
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
	jrst %L787
	came 4,2
	pushj 17,dsys_close
%L787:
	trnn 010,2
	jrst %L786
	camn 012,011
	jrst %L786
	move 1,012
	pushj 17,dsys_close
%L786:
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
	jumpe 2,%L795
	movei 6,capture%4
	movem 6,0777772(017)
	movem 2,0777773(017)
	movei 6,3
	jrst %L796
%L795:
	movei 6,2
%L796:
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
	jrst %L835
	move 4,(2)
	lsh 4,-027
	jumpn 4,%L835
	movei 011,0777762(017)
	move 2,011
	pushj 17,dsh_plain_record
	pushj 17,dsys_pipe
	movei 3,2
	camn 1,[-1]
	jrst %L798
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
	jumpe 011,%L806
	move 1,012
	pushj 17,dsys_close
	move 3,011
	jrst %L798
%L806:
	move 1,013
	pushj 17,dsh_s6_clear
	setzb 010,011
	movei 014,0777737(017)
	move 1,014
	move 2,012
	pushj 17,u_text_open_fd
	jrst %L809
%L828:
	jumpn 010,%L809
	jumpe 011,%L818
%L822:
	move 1,013
	movei 2,040
	pushj 17,dsh_s6_append
	jumpe 1,%L821
	movei 010,1
%L821:
	soje 011,%L818	; decrement_and_branch_until_zero
	jumpe 010,%L822
	jrst %L823
%L818:
	jumpn 010,%L823
	move 1,013
	move 2,012
	pushj 17,dsh_s6_append_record
	jumpe 1,%L823
	movei 010,1
%L823:
	addi 011,1
%L809:
	movei 012,0777762(017)
	move 1,014
	move 2,012
	movei 3,014
	pushj 17,u_text_gets6
	jumpge 1,%L828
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
	jrst %L835
	jumpn 010,%L835
	movei 3,0777777(017)
	ldb 4,[POINT 2,(3),17]
	caie 4,1
	jrst %L835
	hrrz 4,(3)
	movei 3,0
	jumpe 4,%L798
%L835:
	movei 3,2
%L798:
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
	jrst %L837
	movei 011,0
	caml 011,013
	jrst %L875
%L868:
	trnn 012,010
	jrst %L844
	move 4,012
	lsh 4,-010
	andi 4,037
	came 011,4
	jrst %L844
	move 1,015
	move 2,010
	movei 3,0777765(017)
	pushj 17,dsh_capture_subst
	jumpn 1,%L877
	movei 1,0777705(017)
	move 4,011
	lsh 4,1
	add 1,4
	pushj 17,dsh_mask_clear
	jrst %L852
%L844:
	movei 4,0777705(017)
	move 3,011
	lsh 3,1
	add 4,3
	move 1,015
	move 2,010
	movei 3,0777765(017)
	pushj 17,dsh_expand_record
	jumpn 1,%L877
%L852:
	move 1,010
	pushj 17,dsh_record_words
	add 010,1
	move 1,014
	move 2,3(014)
	movei 3,0777765(017)
	pushj 17,dsh_argv_insert
	seto 4,
	jumpn 1,%L837
	addi 011,1
	camge 011,013
	jrst %L868
%L875:
	movem 010,(016)
	move 1,015
	move 2,014
	pushj 17,dsh_alias_expand
	move 011,1
	seto 4,
	jumpl 1,%L837
	jrst %L869
%L877:
	seto 4,
	jrst %L837
%L869:
	move 1,014
	movei 2,0777705(017)
	move 3,011
	pushj 17,dsh_glob_argv
	move 4,1
%L837:
	move 1,4
	move 016,0777676(017)
	movei 0,010
	hrli 0,0777677(017)
	blt 0,015
	sub 017,[0103,,0103]
	popj 17,

%LLC0:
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
	jumpn 4,%L880
	movei 1,0176
	jumpn 010,%L897
	movei 1,0
	jrst %L897
%L880:
	movei 014,0777752(017)
	move 1,014
	move 6,0777741(017)
	move 2,(6)
	pushj 17,dsh_s6_from_counted
	movei 4,2
	jumpn 1,%L879
	move 1,014
	pushj 17,dsh_builtin_id
	move 011,1
	came 1,[-1]
	jrst %L888
	move 1,014
	pushj 17,dsh_find_function
	move 2,1
	jumpe 1,%L891
	movei 4,0176
	jumpn 010,%L879
	move 1,013
	move 3,012
	move 4,0777741(017)
	pushj 17,dsh_exec_function
	jrst %L897
%L891:
	caie 012,1
	jrst %L888
	move 1,014
	pushj 17,dsh_find_equal
	move 3,1
	jumple 1,%L888
	jumpn 010,%L896
	move 1,013
	move 2,014
	movei 4,0
	pushj 17,dsh_assign_pair
	jrst %L897
%L896:
	movei 1,0176
%L897:
	move 4,1
	jrst %L879
%L888:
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
	jumpn 1,%L879
	jumpe 010,%L903
	movei 010,0176
	came 011,[-1]
	jrst %L908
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
	jrst %L927
%L903:
	move 1,(015)
	move 2,(016)
	movei 3,0777770(017)
	movei 4,0777771(017)
	pushj 17,dsh_builtin_fds
	movei 010,2
	jumpn 1,%L912
	seto 010,
	camn 011,[-1]
	jrst %L914
	cail 011,010
	cail 011,012
	jrst %L915
	move 1,013
	move 2,012
	move 3,0777741(017)
	pushj 17,dsh_builtin_source
	jrst %L926
%L915:
	move 1,013
	move 2,012
	move 3,0777741(017)
	move 4,011
	pushj 17,dsh_builtin_counted
%L926:
	move 010,1
%L914:
	movei 4,0777770(017)
	move 1,(4)
	movei 4,0777771(017)
	move 2,(4)
	pushj 17,dsh_builtin_fds_restore
%L912:
	jumpge 010,%L908
	move 015,(015)
	movem 015,(017)
	move 016,(016)
	movem 016,0777777(017)
	move 1,013
	move 2,012
	move 3,0777741(017)
	move 4,014
	pushj 17,dsh_run_external
%L927:
	move 010,1
%L908:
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
	jrst %L920
	movei 1,2
	move 2,[POINT 9,%LLC0,8]
	pushj 17,u_puts
	movei 1,2
	movei 2,0777752(017)
	pushj 17,dsh_s6_put
	movei 1,2
	pushj 17,u_crlf
%L920:
	move 4,010
%L879:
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
	jumpn 1,%L933
	move 4,011
	addi 4,034
	move 1,0777705(017)
	camn 1,4
	jrst %L934
	move 2,0777706(017)
	pushj 17,dsh_heap_trim
%L934:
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
%L933:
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
%L965:
	move 010,(4)
	addi 4,1
	jumpe 010,%L961
	move 6,(010)
	came 6,015
	jrst %L959
	jrst %L958
%L961:
	jumpge 3,%L959
	move 3,013
%L959:
	addi 013,1
	caig 013,3
	jrst %L965
%L958:
	caie 013,4
	jrst %L966
	seto 1,
	jumpl 3,%L956
	move 013,3
	movei 1,020
	pushj 17,dsh_heap_alloc
	move 010,1
	seto 1,
	jumpe 010,%L956
	move 4,012
	add 4,013
	movem 010,0110(4)
	aos 0143(012)
	hrrz 011,0143(012)
	jumpn 014,%L972
	move 1,010
	addi 1,4
	pushj 17,dsh_s6_clear
	jrst %L972
%L966:
	move 1,010
	pushj 17,dsh_job_serial
	move 011,1
%L972:
	jumpn 011,%L974
	aos 0143(012)
	hrrz 011,0143(012)
%L974:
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
	jumpe 014,%L975
	move 1,010
	addi 1,4
	move 2,014
	pushj 17,dsh_s6_copy
%L975:
	move 1,013
%L956:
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
	jumpe 4,%L990
%L988:
	move 1,012
	iori 1,0400
	movei 2,0777774(017)
	movei 3,0
	pushj 17,dsys_wait
	movei 4,2
	jumpl 1,%L978
	movei 3,0777774(017)
	ldb 4,[POINT 2,(3),17]
	caie 4,1
	jrst %L984
	subi 010,1
	came 1,013
	jrst %L979
	hrrz 011,(3)
	jrst %L979
%L984:
	caie 4,2
	jrst %L979
	skipn 0777764(017)
	jrst %L987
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
	jumpl 1,%L978
%L987:
	movei 4,1
	jrst %L978
%L979:
	jumpn 010,%L988
%L990:
	move 4,011
%L978:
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
	jrst %L991
	setzm 0777776(017)
	caie 2,2
	jrst %L993
	move 1,3
	movei 2,0
	pushj 17,dsh_record_get
	caie 1,045
	jrst %L994
	move 1,010
	movei 2,1
	movei 3,0777776(017)
	pushj 17,dsh_parse_uint
	jumpn 1,%L996
	movei 3,0777776(017)
	skipn 4,(3)
	jrst %L996
	cail 4,0
	cail 4,5
	trna
	jrst %L995
%L996:
	hrroi 4,0777776
	jrst %L991
%L995:
	move 011,(3)
	subi 011,1
	move 015,4
	jrst %L993
%L994:
	move 1,010
	movei 2,0
	movei 3,0777776(017)
	pushj 17,dsh_parse_uint
	hrroi 4,0777776
	jumpn 1,%L991
	jrst %L999
%L1018:
	move 4,010
	jrst %L991
%L999:
	movei 6,1
	movem 6,(017)
%L993:
	seto 013,
	movei 016,0
	move 010,011
	caml 011,015
	jrst %L1017
	add 012,011
	addi 012,0110
%L1015:
	move 011,(012)
	addi 012,1
	jumpe 011,%L1003
	skipn (017)
	jrst %L1005
	movei 4,0777776(017)
	move 6,(011)
	came 6,(4)
	jrst %L1003
%L1005:
	move 1,011
	pushj 17,dsh_job_state
	skipe 0777765(017)
	jrst %L1010
	cain 1,2
	jrst %L1003
%L1010:
	skipn 0777777(017)
	jrst %L1008
	caie 1,1
	jrst %L1003
%L1008:
	cain 014,2
	jrst %L1018
	move 1,011
	pushj 17,dsh_job_serial
	jumpl 013,%L1014
	camg 1,016
	jrst %L1003
%L1014:
	move 013,010
	move 016,1
%L1003:
	addi 010,1
	camge 010,015
	jrst %L1015
%L1017:
	move 4,013
%L991:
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
	jrst %L1019
%L1021:
	move 1,(010)
	iori 1,0400
	movei 2,(017)
	movei 3,1
	pushj 17,dsys_wait
	jumple 1,%L1019
	movei 3,(017)
	ldb 4,[POINT 2,(3),17]
	caie 4,1
	jrst %L1027
	skipe 2(010)
	sos 2(010)
	came 1,1(010)
	jrst %L1029
	hrrz 2,(3)
	move 1,010
	pushj 17,dsh_job_set_status
%L1029:
	skipe 2(010)
	jrst %L1021
	move 1,010
	movei 2,2
	pushj 17,dsh_job_set_state
	jrst %L1019
%L1027:
	caie 4,2
	jrst %L1032
	move 1,010
	movei 2,1
	jrst %L1035
%L1032:
	caie 4,3
	jrst %L1021
	move 1,010
	movei 2,0
%L1035:
	pushj 17,dsh_job_set_state
	jrst %L1021
%L1019:
	move 010,0777777(017)
	sub 017,[2,,2]
	popj 17,

%LLC3:
	.word	0123124117120
	.word	0120105104000
%LLC1:
	.word	0104117116105
	.word	0
%LLC2:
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
	jrst %L1036
	movei 011,0
%L1042:
	move 1,014
	move 2,011
	pushj 17,dsh_job_poll_one
	addi 011,1
	caig 011,3
	jrst %L1042
	movei 011,0
	move 013,014
	addi 013,0110
%L1087:
	move 010,(013)
	addi 013,1
	jumpe 010,%L1045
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
	move 2,[POINT 9,%LLC3,8]
	cain 012,1
	jrst %L1066
	move 2,[POINT 9,%LLC1,8]
	caie 012,2
	move 2,[POINT 9,%LLC2,8]
%L1066:
	movei 1,1
	pushj 17,u_puts
	caie 012,2
	jrst %L1078
	movei 1,1
	movei 2,040
	pushj 17,u_putc
	move 1,010
	pushj 17,dsh_job_status
	move 2,1
	movei 1,1
	pushj 17,u_put_uint
%L1078:
	skipn 4(010)
	jrst %L1081
	movei 1,1
	movei 2,040
	pushj 17,u_putc
	addi 010,4
	movei 1,1
	move 2,010
	pushj 17,dsh_s6_put
%L1081:
	movei 1,1
	pushj 17,u_crlf
	caie 012,2
	jrst %L1045
	move 1,014
	move 2,011
	pushj 17,dsh_job_release
%L1045:
	addi 011,1
	caig 011,3
	jrst %L1087
	movei 1,0
%L1036:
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
	jrst %L1092
	pushj 17,dsh_job_poll_one
	move 1,010
	pushj 17,dsh_job_state
	caie 1,2
	jrst %L1094
	move 1,010
	pushj 17,dsh_job_status
	move 013,1
	jrst %L1117
%L1094:
	jumpe 012,%L1099
	skipn 0134(011)
	jrst %L1099
	move 1,010
	pushj 17,dsh_job_tty_mode
	move 3,1
	cain 1,017
	movei 3,7
	move 1,011
	move 2,(010)
	pushj 17,dsh_tty_give
%L1099:
	move 1,010
	pushj 17,dsh_job_state
	caie 1,1
	jrst %L1103
	movei 3,1
	jumpe 012,%L1092
%L1103:
	move 1,010
	pushj 17,dsh_job_state
	caie 1,1
	jrst %L1106
	move 2,(010)
	andi 2,0377
	iori 2,02000
	movei 1,7
	pushj 17,dsys_procctl
	jumpge 1,%L1109
	jumpe 012,%L1110
	skipn 0134(011)
	jrst %L1110
	move 1,011
	pushj 17,dsh_tty_take
%L1110:
	movei 3,1
	jrst %L1092
%L1109:
	move 1,010
	movei 2,0
	pushj 17,dsh_job_set_state
%L1106:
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
	jumpe 012,%L1112
	skipn 0134(011)
	jrst %L1112
	pushj 17,dsh_tty_mode
	move 012,1
	cain 1,017
	jrst %L1113
	move 1,010
	pushj 17,dsh_job_state
	caie 1,1
	jrst %L1113
	move 1,010
	move 2,012
	pushj 17,dsh_job_set_tty
%L1113:
	move 1,011
	pushj 17,dsh_tty_take
%L1112:
	caie 013,1
	jrst %L1117
	move 1,010
	pushj 17,dsh_job_state
	cain 1,1
	jrst %L1116
%L1117:
	move 1,011
	move 2,014
	pushj 17,dsh_job_release
%L1116:
	move 3,013
%L1092:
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
	jrst %L1120
	caie 010,014
	jrst %L1122
	caie 2,1
	jrst %L1122
	setzb 1,012
	move 010,011
	addi 010,0110
%L1128:
	move 4,(010)
	addi 010,1
	jumpe 4,%L1125
	move 1,011
	move 2,012
	movei 3,0
	pushj 17,dsh_wait_job_slot
%L1125:
	addi 012,1
	move 4,1
	cail 012,0
	cail 012,4
	jrst %L1120
	jrst %L1128
%L1122:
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
	jrst %L1120
	movei 4,1
	jumpl 1,%L1120
	cain 010,016
	jrst %L1131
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
%L1131:
	add 011,1
	move 010,0110(011)
	move 2,(010)
	andi 2,0377
	iori 2,02000
	movei 1,7
	pushj 17,dsys_procctl
	movei 4,1
	jumpl 1,%L1120
	move 1,010
	movei 2,0
	pushj 17,dsh_job_set_state
	movei 4,0
%L1120:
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
	jrst %L1136
	movei 2,0
	pushj 17,pf62_child
	move 2,011
	move 3,010
	pushj 17,dsh_pipeline_collect
	jumpn 1,%L1141
	move 1,012
	movei 2,1
	pushj 17,pf62_child
	move 2,011
	move 3,010
	pushj 17,dsh_pipeline_collect
	movei 4,0
	jumpe 1,%L1135
	jrst %L1141
%L1136:
	caie 4,1
	jrst %L1141
	move 4,(3)
	cail 4,0
	cail 4,010
	trna
	jrst %L1140
%L1141:
	seto 4,
	jrst %L1135
%L1140:
	add 011,4
	movem 1,(011)
	aos (3)
	movei 4,0
%L1135:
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
	jrst %L1143
	move 6,(010)
	caile 6,077
	jrst %L1143
%L1159:
	jumpe 012,%L1149
	move 1,010
	movei 2,040
	pushj 17,dsh_s6_append
	jumpn 1,%L1143
	move 1,010
	movei 2,041
	pushj 17,dsh_s6_append
	jumpn 1,%L1143
	move 1,010
	movei 2,040
	pushj 17,dsh_s6_append
	jumpn 1,%L1143
%L1149:
	move 2,(011)
	addi 011,1
	ldb 4,[POINT 10,(2),30]
	addi 2,1
	sub 2,4
	move 1,010
	pushj 17,dsh_s6_append_record
	jumpn 1,%L1143
	addi 012,1
	caml 012,013
	jrst %L1143
	move 6,(010)
	caig 6,077
	jrst %L1159
%L1143:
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

%LLC4:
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
	jumpge 1,%L1163
	movei 1,2
	move 2,[POINT 9,%LLC4,8]
	pushj 17,u_puts
	movei 1,2
	pushj 17,u_crlf
	move 1,011
	move 2,012
	move 3,013
	move 4,014
	pushj 17,dsh_cancel_group
	movei 1,2
	jrst %L1162
%L1163:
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
%L1162:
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
	jrst %L1169
	caie 3,017
	jrst %L1168
%L1169:
	lsh 4,-031
	trnn 4,1
	subi 1,1
%L1168:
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
	jrst %L1170
	subi 011,1
	sos 4,1
	tlc 4,0400000
	camg 4,010
	jrst %L1178
%L1176:
	ldb 4,[POINT 10,(011),30]
	sub 011,4
	sos 4,1
	tlc 4,0400000
	camle 4,010
	jrst %L1176
%L1178:
	move 3,011
%L1170:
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
	jumpe 2,%L1223
	skipn (4)
	jrst %L1223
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
	jrst %L1223
	skipn 1,shape(015)
	jrst %L1223
	move 4,014
	lsh 4,-042
	jumpn 4,%L1223
	move 4,014
	lsh 4,-5
	andi 4,01777
	came 4,2
	jrst %L1223
	caile 012,030
	jrst %L1223
	movei 7,017
	came 015,7
	tdza 3,3
	movei 3,1
	skipe 4,6
	movei 4,1
	came 3,4
	jrst %L1223
	trnn 1,4
	jrst %L1185
	jumpn 012,%L1186
	jrst %L1223
%L1185:
	jumpn 012,%L1223
%L1186:
	trnn 1,010
	jrst %L1183
	caie 012,1
	jrst %L1223
%L1183:
	caie 015,1
	jrst %L1187
	move 4,013
	andi 4,6
	cain 4,4
	jrst %L1223
	trnn 013,010
	jrst %L1190
	move 4,013
	ash 4,-4
	caml 4,012
	jrst %L1223
	jrst %L1188
%L1190:
	move 4,013
	ash 4,-4
	jumpn 4,%L1223
%L1188:
	move 4,013
	andi 4,1
	add 012,4
	move 4,013
	lsh 4,-1
	andi 4,1
	add 012,4
	jrst %L1192
%L1187:
	cain 015,7
	jrst %L1196
	caie 015,017
	jrst %L1194
%L1196:
	cail 013,0
	cail 013,2
	jrst %L1223
	jrst %L1192
%L1194:
	jumpn 013,%L1223
%L1192:
	move 010,2
	subi 010,1
	move 1,014
	pushj 17,children
	move 011,1
	jumpe 1,%L1230
%L1212:
	subi 011,1
	jumpe 010,%L1223
	move 4,0777777(017)
	add 4,010
	ldb 2,[POINT 10,(4),30]
	jumpe 2,%L1223
	camle 2,010
	jrst %L1223
	sub 010,2
	move 1,0777775(017)
	add 1,010
	movei 3,0
	cain 015,016
	jrst %L1211
	caie 015,017
	jrst %L1210
	cain 011,1
%L1211:
	movei 3,1
%L1210:
	move 6,0777764(017)
	movem 6,(017)
	move 4,016
	pushj 17,check
	seto 2,
	jumpn 1,%L1179
	jumpn 011,%L1212
%L1230:
	move 3,014
	lsh 3,-017
	andi 3,037
	move 4,0777776(017)
	sub 4,(016)
	addi 4,1
	seto 2,
	came 3,4
	jrst %L1179
	move 011,0777775(017)
	movei 014,0
	caml 014,012
	jrst %L1232
%L1226:
	jumpe 010,%L1223
	move 7,0777764(017)
	skipn (7)
	jrst %L1223
	move 6,0777764(017)
	sos (6)
	hrrz 4,(011)
	cail 4,0
	cail 4,0101
	jrst %L1223
	move 3,(011)
	ldb 4,[POINT 4,3,17]
	caie 4,1
	jrst %L1223
	lsh 3,-027
	cail 3,0
	cail 3,020
	jrst %L1223
	caie 015,1
	jrst %L1222
	trnn 013,010
	jrst %L1222
	move 4,013
	ash 4,-4
	came 014,4
	jrst %L1222
	move 4,(011)
	and 4,[020000000]
	jumpn 4,%L1223
	jumpe 3,%L1222
%L1223:
	seto 2,
	jrst %L1179
%L1222:
	move 1,011
	pushj 17,dsh_record_words
	camle 1,010
	jrst %L1223
	sub 010,1
	add 011,1
	addi 014,1
	camge 014,012
	jrst %L1226
%L1232:
	skipe 010
	tdza 4,4
	movei 4,1
	move 2,4
	subi 2,1
%L1179:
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
	jumpe 1,%L1238
	jumpe 2,%L1238
	cail 2,0
	cail 2,01021
	trna
	jrst %L1237
%L1238:
	seto 1,
	jrst %L1236
%L1237:
	movei 4,0777776(017)
	movem 4,(017)
	movei 3,0
	movei 4,0777777(017)
	pushj 17,check
%L1236:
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
	jrst %L1249
%L1247:
	move 1,010
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,011
	pushj 17,ir60_run_records
	skipe 0136(011)
	jrst %L1241
	move 1,010
	movei 2,1
	pushj 17,pf62_child
	move 010,1
	move 4,(1)
	andi 4,037
	cain 4,2
	jrst %L1247
%L1249:
	ldb 4,[POINT 5,(010),20]
	movem 4,dsh_nodes_active
	move 1,011
	move 2,010
	pushj 17,dsh_exec_node
	setzm dsh_nodes_active
%L1241:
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
	jumpe 3,%L1261
%L1259:
	jumpe 013,%L1254
	move 1,012
	move 2,011
	move 3,010
	pushj 17,dsys_write_words
	jrst %L1255
%L1254:
	move 1,012
	move 2,011
	move 3,010
	pushj 17,dsys_read_words
%L1255:
	jumple 1,%L1257
	move 3,1
	tlc 3,0400000
	move 4,010
	tlc 4,0400000
	camg 3,4
	jrst %L1256
%L1257:
	seto 1,
	jrst %L1250
%L1256:
	add 011,1
	sub 010,1
	jumpn 010,%L1259
%L1261:
	movei 1,0
%L1250:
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
	jumpn 1,%L1264
	movei 4,0777777(017)
	skipn 010,(4)
	jrst %L1264
	cail 010,0
	cail 010,01021
	trna
	jrst %L1263
%L1264:
	movei 1,2
	jrst %L1262
%L1263:
	move 1,010
	pushj 17,dsh_heap_alloc
	move 011,1
	movei 1,2
	jumpe 011,%L1262
	movei 1,0
	move 2,011
	move 3,010
	movei 4,0
	pushj 17,ir59_transfer
	jumpn 1,%L1268
	movei 2,(017)
	movei 3,1
	pushj 17,dsys_read_words
	jumpn 1,%L1268
	move 1,011
	move 2,010
	pushj 17,pf62_validate
	jumpn 1,%L1268
	add 010,011
	subi 010,1
	move 1,012
	move 2,010
	pushj 17,ir60_run_records
	move 013,1
%L1268:
	move 1,011
	pushj 17,dsh_heap_free
	move 1,013
%L1262:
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
	jrst %L1277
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
	jumpe 011,%L1282
	move 1,013
	pushj 17,dsys_close
	move 4,011
	jrst %L1277
%L1282:
	move 1,013
	movei 2,0777777(017)
	movei 3,1
	movei 4,1
	pushj 17,ir59_transfer
	move 011,1
	jumpn 1,%L1285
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
%L1285:
	move 1,013
	pushj 17,dsys_close
	jumpe 011,%L1290
	move 1,014
	move 2,(015)
	move 3,2
	movei 4,1
	pushj 17,dsh_cancel_group
	movei 4,2
	jrst %L1277
%L1290:
	movem 016,(017)
	move 1,014
	move 2,(015)
	move 3,2
	movei 4,1
	pushj 17,dsh_publish_background
	move 4,1
%L1277:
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
	jumpn 1,%L1295
	movei 010,0777765(017)
	skipe 2,(010)
	jrst %L1294
%L1295:
	movei 1,0176
	jrst %L1293
%L1294:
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
	jrst %L1349
%L1323:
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
	jrst %L1312
	pushj 17,dsys_pipe
	camn 1,[-1]
	jrst %L1351
	hlrz 016,1
	hrrz 014,1
%L1312:
	move 3,0777770(017)
	caige 3,0
	movei 3,0
	move 6,014
	jumpge 014,%L1315
	movei 6,1
%L1315:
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
	jumpn 1,%L1314
	skipge (010)
	jrst %L1351
	skipge 0777770(017)
	jrst %L1319
	move 1,0777770(017)
	pushj 17,dsys_close
%L1319:
	jumpl 014,%L1320
	move 1,014
	pushj 17,dsys_close
%L1320:
	movem 016,0777770(017)
	jumpn 013,%L1321
	move 015,(010)
	skipe 0777767(017)
	jrst %L1321
	skipn 0135(011)
	jrst %L1321
	skipn 0134(011)
	jrst %L1321
	move 1,011
	move 2,015
	movei 3,7
	pushj 17,dsh_tty_give
%L1321:
	movei 4,0777766(017)
	move 4,(4)
	movem 4,0777771(017)
	move 013,0777773(017)
	move 6,0777774(017)
	camge 013,(6)
	jrst %L1323
%L1349:
	skipn 0777767(017)
	jrst %L1324
	move 7,0777772(017)
	movem 7,(017)
	move 1,011
	move 2,015
	move 3,0777771(017)
	movei 4,0777765(017)
	move 4,(4)
	pushj 17,dsh_publish_background
	jrst %L1293
%L1324:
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
	jrst %L1327
	movei 013,0
	move 4,011
	addi 4,0110
%L1341:
	move 010,(4)
	addi 4,1
	jumpe 010,%L1330
	move 7,(010)
	came 7,015
	jrst %L1330
	move 1,010
	addi 1,4
	move 2,0777772(017)
	pushj 17,dsh_s6_copy
	skipn 0135(011)
	jrst %L1327
	skipn 0134(011)
	jrst %L1327
	pushj 17,dsh_tty_mode
	move 2,1
	cain 1,017
	jrst %L1327
	move 1,010
	pushj 17,dsh_job_set_tty
	jrst %L1327
%L1330:
	addi 013,1
	caig 013,3
	jrst %L1341
%L1327:
	skipn 0135(011)
	jrst %L1347
	jrst %L1353
%L1351:
	movei 012,2
%L1314:
	skipge 0777770(017)
	jrst %L1343
	move 1,0777770(017)
	pushj 17,dsys_close
%L1343:
	jumpl 016,%L1344
	move 1,016
	pushj 17,dsys_close
%L1344:
	jumpl 014,%L1345
	move 1,014
	pushj 17,dsys_close
%L1345:
	jumpe 015,%L1346
	move 1,011
	move 2,015
	move 3,0777771(017)
	move 4,013
	pushj 17,dsh_cancel_group
%L1346:
	skipe 0777767(017)
	jrst %L1347
	skipn 0135(011)
	jrst %L1347
	skipn 0134(011)
	jrst %L1347
%L1353:
	move 1,011
	pushj 17,dsh_tty_take
%L1347:
	move 1,012
%L1293:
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
%L1355:
	move 1,011
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,010
	pushj 17,dsh_exec_node
	jumpn 013,%L1363
	jumpn 1,%L1354
	jrst %L1358
%L1363:
	jumpe 1,%L1354
%L1358:
	move 1,011
	movei 2,1
	pushj 17,pf62_child
	move 2,1
	move 1,010
	pushj 17,dsh_exec_node
	move 012,1
	skipe 0136(010)
	jrst %L1354
	skipn 0140(010)
	jrst %L1355
%L1354:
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
	jrst %L1364
%L1388:
	movei 013,0777751(017)
	move 1,012
	move 2,010
	move 3,013
	movei 4,0
	pushj 17,dsh_expand_record
	jumpn 1,%L1372
	move 1,012
	move 2,015
	move 3,013
	movei 4,0
	pushj 17,dsh_var_set
	jumpe 1,%L1371
%L1372:
	movei 1,2
	jrst %L1364
%L1371:
	move 1,010
	pushj 17,dsh_record_words
	add 010,1
	move 1,011
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,012
	pushj 17,dsh_exec_node
	skipe 0136(012)
	jrst %L1364
	skipe 0140(012)
	jrst %L1364
	addi 014,1
	ldb 4,[POINT 5,(011),15]
	move 3,014
	tlc 3,0400000
	tlc 4,0400000
	camge 3,4
	jrst %L1388
%L1364:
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
	jrst %L1429
	move 1,2
	movei 2,0
	pushj 17,ir58_arg
	move 2,1
	movei 016,0777746(017)
	move 1,014
	move 3,016
	movei 4,0
	pushj 17,dsh_expand_record
	jumpe 1,%L1392
%L1429:
	seto 1,
	jrst %L1391
%L1430:
	move 1,010
	movei 2,0
	pushj 17,pf62_child
	movem 1,(015)
	jrst %L1431
%L1392:
	move 1,010
	movei 2,0
	pushj 17,pf62_child
	move 010,1
	jumpe 1,%L1425
%L1423:
	move 4,(010)
	andi 4,037
	caie 4,017
	jrst %L1429
	ldb 4,[POINT 10,(010),30]
	aos 011,010
	sub 011,4
	subi 010,1
	movei 012,0
	ldb 4,[POINT 5,(010),15]
	caml 012,4
	jrst %L1427
%L1422:
	movei 013,0777762(017)
	move 1,014
	move 2,011
	move 3,013
	movei 4,0777776(017)
	pushj 17,dsh_expand_record
	jumpn 1,%L1429
	move 6,0777762(017)
	movem 6,(017)
	move 1,016
	move 2,013
	movei 3,0777776(017)
	movei 4,0
	pushj 17,dsh_wild_match
	jumpn 1,%L1430
	move 1,011
	pushj 17,dsh_record_words
	add 011,1
	addi 012,1
	ldb 4,[POINT 5,(010),15]
	camge 012,4
	jrst %L1422
%L1427:
	move 1,010
	movei 2,1
	pushj 17,pf62_child
	move 010,1
	jumpn 1,%L1423
%L1425:
	setzm (015)
%L1431:
	movei 1,0
%L1391:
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
%L1433:
	movei 2,2
	skipn 3,0777774(017)
	jrst %L1432
	move 010,(3)
	andi 010,037
	jumpl 010,%L1468
	caile 010,020
	jrst %L1468
	jrst @%L1469(010)
%L1469:
	.word	.1438
	.word	.1439
	.word	.1443
	.word	.1443
	.word	.1443
	.word	.1461
	.word	.1451
	.word	.1443
	.word	.1452
	.word	.1454
	.word	.1454
	.word	.1462
	.word	.1467
	.word	.1466
	.word	.1455
	.word	.1468
	.word	.1460
%L1438:
	movei 2,0
	jrst %L1432
%L1439:
	setzm (017)
	setzm 0777777(017)
	setzm 0777776(017)
	setzm 0777775(017)
	move 1,011
	move 2,0777774(017)
	movei 3,0
	movei 4,1
	pushj 17,dsh_exec_simple_node
	jrst %L1470
%L1443:
	move 1,0777774(017)
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,011
	pushj 17,dsh_exec_node
	skipe 0136(011)
	jrst %L1470
	skipe 0140(011)
	jrst %L1470
	caie 010,3
	jrst %L1446
	move 2,1
	jumpn 1,%L1432
%L1446:
	caie 010,4
	jrst %L1447
	movei 2,0
	jumpe 1,%L1432
%L1447:
	caie 010,7
	jrst %L1448
	jumpe 1,%L1448
	move 1,0777774(017)
	movei 2,2
	pushj 17,pf62_child
	movem 1,0777774(017)
	movei 2,0
	jumpe 1,%L1432
	jrst %L1433
%L1448:
	move 1,0777774(017)
	movei 2,1
	pushj 17,pf62_child
	movem 1,0777774(017)
	jrst %L1433
%L1451:
	move 1,0777774(017)
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,011
	pushj 17,dsh_exec_node
	skipe 1
	tdza 2,2
	movei 2,1
	jrst %L1432
%L1452:
	move 1,011
	move 2,0777774(017)
	pushj 17,dsh_exec_for
	jrst %L1470
%L1454:
	movei 6,012
	came 010,6
	tdza 3,3
	movei 3,1
	move 1,011
	move 2,0777774(017)
	pushj 17,dsh_exec_loop
	jrst %L1470
%L1455:
	move 1,011
	move 2,0777774(017)
	movei 3,0777774(017)
	pushj 17,dsh_case_select
	movei 2,2
	jumpn 1,%L1432
	movei 2,0
	movei 4,0777774(017)
	skipn (4)
	jrst %L1432
	jrst %L1433
%L1460:
	movei 010,0777774(017)
	move 1,(010)
	movei 2,0
	pushj 17,pf62_child
	movem 1,(010)
	jrst %L1433
%L1461:
	move 1,011
	movei 4,0777774(017)
	move 2,(4)
	movei 3,0
	jrst %L1471
%L1462:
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
	jrst %L1464
	caie 4,1
	jrst %L1463
%L1464:
	move 1,011
	move 2,3
	movei 3,1
%L1471:
	pushj 17,dsh_exec_pipeline
	jrst %L1470
%L1463:
	caie 4,020
	jrst %L1467
	move 1,011
	pushj 17,dsh_exec_background_group
	jrst %L1470
%L1466:
	move 1,011
	movei 4,0777774(017)
	move 2,(4)
	pushj 17,dsh_define_function
%L1470:
	move 2,1
	jrst %L1432
%L1467:
	movei 2,0176
	jrst %L1432
%L1468:
	movei 2,2
%L1432:
	move 1,2
	move 010,0777772(017)
	move 011,0777773(017)
	sub 017,[7,,7]
	popj 17,

dsh_exec_node:
	push 017,010
	move 010,1
	pushj 17,dsh_exec_node_raw
	movem 1,0132(010)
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
	jrst %L1485
%L1483:
	move 1,011
	pushj 17,dsh_record_kw
	move 012,1
	move 1,011
	pushj 17,dsh_record_words
	add 011,1
	cail 012,1
	cail 012,010
	jrst %L1479
	aoja 010,%L1476
%L1479:
	cail 012,010
	cail 012,014
	jrst %L1476
	hrroi 1,0777772
	sojl 010,%L1473	; decrement_and_branch_until_zero
%L1476:
	addi 013,1
	camge 013,014
	jrst %L1483
%L1485:
	movem 010,3(015)
	movei 1,0
%L1473:
	movei 0,010
	hrli 0,0777773(017)
	blt 0,015
	sub 017,[6,,6]
	popj 17,

	.globl	dsh_script_init
dsh_script_init:
	push 017,010
	move 010,1
	jumpe 1,%L1486
	move 1,(1)
	pushj 17,dsh_heap_free
	setzm (010)
	setzm 1(010)
	setzm 2(010)
	setzm 3(010)
%L1486:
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
	jrst %L1491
	hrroi 1,0777773
	caile 013,037
	jrst %L1490
	addi 013,1
%L1491:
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
	jumpn 1,%L1496
	movei 6,0777771(017)
	movem 6,0777776(017)
	skipe (6)
	jrst %L1495
%L1496:
	move 1,012
	jrst %L1490
%L1495:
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
	jumpn 1,%L1498
	move 1,015
	pushj 17,dsh_heap_alloc
	move 010,1
	hrroi 1,0777773
	jumpe 010,%L1490
	caml 012,011
	jrst %L1498
	move 2,010
	move 3,016
	move 4,011
%L1506:
	move 6,(3)
	movem 6,(2)
	addi 3,1
	addi 2,1
	sojn 4,%L1506	; decrement_and_branch_until_zero
%L1498:
	jumpe 013,%L1507
	move 4,010
	add 4,011
	movsi 6,2
	movem 6,(4)
	addi 011,1
%L1507:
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
	jumpn 1,%L1513
	movei 4,0777773(017)
	move 4,(4)
	move 6,0777776(017)
	came 4,(6)
	jrst %L1513
	move 011,(011)
	move 6,0777775(017)
	camn 011,(6)
	jrst %L1512
%L1513:
	camn 010,016
	jrst %L1514
	move 1,010
	pushj 17,dsh_heap_free
	jrst %L1515
%L1514:
	move 1,010
	move 2,1(014)
	pushj 17,dsh_heap_trim
%L1515:
	skipe 1,012
	jrst %L1490
	seto 1,
	jrst %L1490
%L1512:
	camn 010,016
	jrst %L1517
	move 1,016
	pushj 17,dsh_heap_free
%L1517:
	movem 010,(014)
	move 6,0777776(017)
	add 013,(6)
	movem 013,2(014)
	movem 015,1(014)
	movei 1,0
%L1490:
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
	jrst %L1521
	move 1,2
	pushj 17,dsh_script_init
	setzb 1,(016)
	jrst %L1520
%L1521:
	move 014,dsh_nodes_active
	hrroi 1,0777773
	caile 014,017
	jrst %L1520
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
	jumpe 1,%L1525
	skipn 4,1(012)
	jrst %L1548
	move 3,010
	add 3,011
	add 3,4
	add 4,011
	move 2,011
%L1531:
	subi 3,1
	subi 4,1
	move 6,(4)
	movem 6,(3)
	came 4,2
	jrst %L1531
%L1548:
	move 015,011
	add 015,010
	setzm (012)
	jrst %L1533
%L1525:
	move 1,013
	pushj 17,dsh_heap_alloc
	move 011,1
	hrroi 1,0777773
	jumpe 011,%L1520
%L1533:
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
	jumpn 013,%L1542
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
	movem 016,0132(7)
%L1542:
	move 1,011
	pushj 17,dsh_heap_free
	move 1,013
%L1520:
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
	jumpe 1,%L1551
	jumpe 010,%L1551
	jumpe 3,%L1551
	jumpe 4,%L1551
	jumpn 015,%L1550
%L1551:
	seto 4,
	jrst %L1549
%L1550:
	setzm (015)
	move 6,0132(1)
	movem 6,(4)
	move 011,2(010)
	move 014,1(010)
	move 1,010
	pushj 17,dsh_script_append
	move 4,1
	jumpn 1,%L1549
	came 011,2(010)
	jrst %L1553
	skipe 4,3(010)
	movei 4,1
	movem 4,(015)
	jrst %L1559
%L1553:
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
	jumpn 1,%L1549
	skipn 3(010)
	jrst %L1558
	movei 6,1
	movem 6,(015)
%L1559:
	movei 4,0
	jrst %L1549
%L1558:
	move 1,013
	move 2,010
	move 3,012
	pushj 17,dsh_script_execute
	move 4,1
%L1549:
	move 1,4
	movei 0,010
	hrli 0,0777773(017)
	blt 0,015
	sub 017,[6,,6]
	popj 17,

	.globl	dsh_script_finish
dsh_script_finish:
	jumpe 1,%L1562
	jumpe 2,%L1562
	jumpn 3,%L1561
%L1562:
	seto 4,
	jrst %L1560
%L1561:
	hrroi 4,0777772
	skipn 3(2)
	jrst dsh_script_execute
%L1560:
	move 1,4
	popj 17,

%LLC5:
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
	jumpn 1,%L1565
	move 1,012
	move 2,011
	movei 3,(017)
	pushj 17,dsh_script_execute
	move 010,1
%L1565:
	move 1,011
	pushj 17,dsh_script_init
	jumpn 010,%L1568
	movei 4,(017)
	move 1,(4)
	jrst %L1564
%L1568:
	movei 1,2
	move 2,[POINT 9,%LLC5,8]
	pushj 17,u_puts
	movei 1,2
	pushj 17,u_crlf
	movei 1,2
%L1564:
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
