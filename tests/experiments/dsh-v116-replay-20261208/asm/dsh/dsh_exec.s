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
	move 011,1
	movei 010,dsh_functions
%L19:
	move 4,010
	skipn 2,(010)
	jrst %L10
	move 1,011
	pushj 17,dsh_s6_equal_record
	move 4,010
	jumpn 1,%L10
	addi 010,1
	caie 010,dsh_functions+4
	jrst %L19
	movei 4,0
%L10:
	move 1,4
	pop 017,011
	pop 017,010
	popj 17,

dsh_define_function:
	add 017,[023,,023]
	movem 016,0777756(017)
	movei 0,0777757(017)
	hrli 0,010
	blt 0,0777764(017)
	move 016,1
	move 010,2
	ldb 4,[POINT 5,(2),15]
	jumpe 4,%L24
	move 1,2
	movei 2,0
	pushj 17,pf62_child
	jumpn 1,%L23
%L24:
	movei 3,2
	jrst %L22
%L23:
	move 1,010
	movei 2,0
	pushj 17,ir58_arg
	move 2,1
	movei 014,0777765(017)
	move 1,014
	pushj 17,dsh_s6_from_counted
	movei 3,2
	jumpn 1,%L22
	move 1,014
	pushj 17,dsh_find_function
	move 012,1
	movei 3,2
	jumpe 1,%L22
	movei 013,0
	skipe 4,(1)
	ldb 013,[POINT 5,0777777(4),20]
	move 1,010
	movei 2,0
	pushj 17,pf62_child
	ldb 015,[POINT 5,(1),20]
	ldb 010,[POINT 10,(1),30]
	move 011,1
	addi 011,1
	sub 011,010
	move 4,dsh_function_nodes_used
	sub 4,013
	add 4,015
	movei 3,2
	caile 4,010
	jrst %L22
	skipn (012)
	jrst %L37
	skipe 0142(016)
	jrst %L22
%L37:
	move 1,014
	pushj 17,dsh_record_words
	add 1,010
	pushj 17,dsh_heap_alloc
	move 2,1
	movei 3,2
	jumpe 1,%L22
	jumpe 010,%L62
	move 3,1
	move 1,011
	move 4,010
%L49:
	move 6,(1)
	movem 6,(3)
	addi 1,1
	addi 3,1
	sojn 4,%L49	; decrement_and_branch_until_zero
%L62:
	add 010,2
	move 1,014
	move 2,010
	pushj 17,dsh_record_copy
	jumpe 013,%L55
	move 1,(012)
	ldb 4,[POINT 10,0777777(1),30]
	sub 1,4
	pushj 17,dsh_heap_free
%L55:
	movem 010,(012)
	move 4,dsh_function_nodes_used
	sub 4,013
	add 4,015
	movem 4,dsh_function_nodes_used
	movei 3,0
%L22:
	move 1,3
	move 016,0777756(017)
	movei 0,010
	hrli 0,0777757(017)
	blt 0,015
	sub 017,[023,,023]
	popj 17,

dsh_exec_function:
	push 017,010
	push 017,011
	push 017,012
	move 010,1
	skipl 6,0142(1)
	cail 6,3
	jrst %L65
	jumpn 3,%L64
%L65:
	movei 1,2
	jrst %L63
%L64:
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
	jrst %L66
	move 1,0141(010)
	setzm 0140(010)
%L66:
	sos 0142(010)
	movem 011,0130(010)
	movem 012,0131(010)
%L63:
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
	jrst %L75
%L73:
	move 1,012
	move 2,010
	pushj 17,dsh_s6_get
	move 2,1
	move 1,013
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L67
	addi 010,1
	camge 010,011
	jrst %L73
%L75:
	movei 4,0
%L67:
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
	jrst %L84
%L82:
	move 1,010
	move 2,011
	pushj 17,dsh_s6_get
	move 4,011
	cain 1,075
	jrst %L76
	addi 011,1
	camge 011,(010)
	jrst %L82
%L84:
	seto 4,
%L76:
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
	jumpn 1,%L87
	addi 010,1
	move 1,012
	move 2,011
	move 3,010
	move 4,(011)
	pushj 17,dsh_copy_range
	movei 4,0
	jumpe 1,%L85
%L87:
	seto 4,
%L85:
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
	jumpn 1,%L88
	move 1,010
	move 2,012
	move 3,013
	move 4,011
	pushj 17,dsh_var_set
	skipe 4,1
	movei 4,1
%L88:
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
	jrst %L102
	addi 1,1
	movei 6,0777
	movem 6,(017)
	movei 3,0
	movei 4,010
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
	jumpl 1,%L105
	movem 1,(010)
	movei 4,0
%L105:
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
	jrst %L107
	move 012,0131(1)
	move 011,0130(1)
	camg 4,[-0377777777776]
	jrst %L109
	move 6,3
	addi 6,2
	movem 6,0130(1)
	subi 2,2
	movem 2,0131(1)
%L109:
	move 2,1(3)
	pushj 17,dsh_execute_counted_file
	movem 011,0130(010)
	movem 012,0131(010)
	move 6,1
%L107:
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
%L120:
	move 2,(010)
	addi 010,1
	jumpe 2,%L113
	move 1,012
	pushj 17,dsh_s6_equal_record
	jumpn 1,%L112
%L113:
	addi 011,1
	caig 011,7
	jrst %L120
%L112:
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
	.long	59736778981
dsh_builtin_id:
	move 5,(1)
	caie 5,7
	jrst %L125
	move 3,1(1)
	came 3,[-0122136232637]
	jrst %L126
	move 4,2(1)
	lsh 4,-036
	movei 2,021
	cain 4,063
	jrst %L124
%L126:
	came 3,[-0342022223622]
	jrst %L139
	move 4,2(1)
	lsh 4,-036
	movei 2,022
	cain 4,044
	jrst %L124
	jrst %L139
%L125:
	cail 5,1
	cail 5,7
	jrst %L139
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
	move 1,3
	lsh 1,0(4)
	movei 6,0
	jumpe 2,%L139
%L135:
	move 2,6
	camn 1,names%0(6)
	jrst %L124
	addi 6,1
	cail 6,0
	cail 6,021
	trna
	jrst %L135
%L139:
	seto 2,
%L124:
	move 1,2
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
	jumpl 010,%L363
	caile 010,021
	jrst %L363
	jrst @%L364(010)
%L364:
	.word	.146
	.word	.153
	.word	.156
	.word	.200
	.word	.209
	.word	.244
	.word	.253
	.word	.261
	.word	.363
	.word	.363
	.word	.146
	.word	.295
	.word	.298
	.word	.298
	.word	.298
	.word	.299
	.word	.363
	.word	.356
%L146:
	camle 4,[-0377777777776]
	jrst %L313
	caie 010,012
	jrst %L147
	skipn 0142(012)
	jrst %L313
%L147:
	move 6,0132(012)
	movem 6,0777776(017)
	caie 2,2
	jrst %L149
	move 1,3
	movei 2,0
	movei 3,0777776(017)
	pushj 17,dsh_parse_uint
	movei 6,2
	jumpn 1,%L140
%L149:
	movei 4,0777776(017)
	move 1,(4)
	andi 1,0377
	movem 1,(4)
	caie 010,012
	jrst %L152
	movei 6,1
	movem 6,0140(012)
	movem 1,0141(012)
	jrst %L372
%L152:
	movei 6,1
	movem 6,0136(012)
	movem 1,0137(012)
	jrst %L360
%L153:
	caie 2,2
	jrst %L190
	move 1,1(011)
	pushj 17,dsys_chdir
	movei 6,0
	jumpe 1,%L140
	jrst %L190
%L156:
	cain 2,2
	jrst %L158
	caie 2,3
	jrst %L159
	movei 013,0777732(017)
	move 1,013
	move 2,3
	pushj 17,dsh_s6_from_counted
	jumpn 1,%L313
	movei 010,0777746(017)
	move 1,010
	move 2,2(011)
	pushj 17,dsh_s6_from_counted
	jumpn 1,%L313
	move 1,012
	move 2,013
	move 3,010
	jrst %L375
%L159:
	movei 6,2
	caie 2,1
	jrst %L140
	movei 011,0
%L199:
	movei 010,0777732(017)
	movei 013,0777746(017)
	move 1,012
	move 2,011
	move 3,010
	move 4,013
	pushj 17,dsh_var_at
	movei 6,1
	jumpl 1,%L140
	jumpe 1,%L179
	movei 1,1
	move 2,010
	pushj 17,u_put_s6
	jumpn 1,%L190
	movei 1,1
	movei 2,075
	pushj 17,u_putc
	jumpn 1,%L190
	movei 1,1
	move 2,013
	pushj 17,u_put_s6
	jumpn 1,%L190
	movei 1,1
	pushj 17,u_crlf
	jumpe 1,%L179
%L190:
	movei 6,1
	jrst %L140
%L179:
	addi 011,1
	movei 6,0
	caile 011,077
	jrst %L140
	jrst %L199
%L200:
	caie 2,2
	jrst %L313
	movei 010,0777732(017)
	move 1,010
	move 2,3
	pushj 17,dsh_s6_from_counted
	jumpn 1,%L313
	move 1,012
	move 2,010
	pushj 17,dsh_var_unset
	jrst %L374
%L209:
	movei 6,2
	caie 2,2
	jrst %L140
%L158:
	movei 013,0777762(017)
	move 1,013
	move 2,3
	pushj 17,dsh_s6_from_counted
	movei 6,2
	jumpn 1,%L140
	move 1,013
	pushj 17,dsh_find_equal
	move 3,1
	jumpl 1,%L218
	caie 010,2
	jrst %L219
	movei 6,2
	jumpe 1,%L140
%L219:
	movei 6,4
	came 010,6
	tdza 4,4
	movei 4,1
	move 1,012
	move 2,013
	pushj 17,dsh_assign_pair
	jrst %L372
%L218:
	movei 6,2
	cain 010,2
	jrst %L140
	move 1,012
	move 2,013
	pushj 17,dsh_var_get
	move 010,1
	movei 011,0777746(017)
	move 1,011
	pushj 17,dsh_s6_clear
	jumpe 010,%L233
	move 1,011
	move 2,010
	pushj 17,dsh_s6_copy
%L233:
	move 1,012
	move 2,013
	move 3,011
	movei 4,1
	jrst %L373
%L244:
	caie 2,1
	jrst %L245
	movei 1,031
	movei 2,0
	pushj 17,dsys_procctl
	move 010,1
	movei 6,1
	jumpl 1,%L140
	movei 1,031
	move 2,010
	pushj 17,dsys_procctl
	movei 011,0
	movei 1,1
	move 2,010
	movei 3,3
	pushj 17,u_put_octal
	jumpn 1,%L248
	movei 1,1
	pushj 17,u_crlf
	jumpe 1,%L247
%L248:
	movei 011,1
%L247:
	move 6,011
	jrst %L140
%L245:
	caie 2,2
	jrst %L313
	move 1,3
	movei 2,0777777(017)
	pushj 17,dsh_parse_octal
	jumpn 1,%L313
	movei 4,0777777(017)
	move 2,(4)
	andi 2,0777
	movei 1,031
	pushj 17,dsys_procctl
	move 6,1
	lsh 6,-043
	jrst %L140
%L253:
	movei 6,2
	camle 4,[-0377777777776]
	jrst %L140
	movei 6,1
	movem 6,(017)
	caie 2,2
	jrst %L255
	move 1,3
	movei 2,0
	movei 3,(017)
	pushj 17,dsh_parse_uint
	movei 6,2
	jumpn 1,%L140
%L255:
	movei 7,(017)
	move 2,(7)
	move 3,2
	tlc 3,0400000
	move 1,0131(012)
	move 4,1
	tlc 4,0400000
	movei 6,1
	camle 3,4
	jrst %L140
	jumpe 2,%L360
	addm 2,0130(012)
	sub 1,2
	movem 1,0131(012)
	jrst %L360
%L261:
	caie 2,2
	jrst %L313
	movei 011,0777732(017)
	move 1,011
	move 2,3
	pushj 17,dsh_s6_from_counted
	jumpn 1,%L313
	movei 1,030
	movei 2,0
	pushj 17,dsys_procctl
	jumpge 1,%L266
	movei 2,0777746(017)
	addi 2,1
	movei 1,0
	movei 3,013
	pushj 17,u_text_getpacked_fd
	movei 6,1
	cail 1,0
	cail 1,0101
	jrst %L140
	movem 1,0777746(017)
	jrst %L274
%L266:
	movei 010,0777746(017)
	move 1,010
	pushj 17,dsh_s6_clear
%L277:
	movei 1,0
	pushj 17,dsys_readchar
	move 2,1
	movei 6,1
	jumpl 1,%L140
	cain 1,015
	jrst %L274
	cain 1,012
	jrst %L274
	cail 1,0141
	cail 1,0173
	jrst %L283
	subi 2,040
%L283:
	cail 2,040
	cail 2,0140
	jrst %L277
	move 1,010
	pushj 17,dsh_s6_append
	movei 6,1
	jumpn 1,%L140
	jrst %L277
%L274:
	move 1,012
	move 2,011
	movei 3,0777746(017)
%L375:
	movei 4,0
%L373:
	pushj 17,dsh_var_set
%L374:
	skipe 6,1
	movei 6,1
	jrst %L140
%L295:
	move 1,012
	pushj 17,dsh_builtin_jobs
	jrst %L372
%L298:
	move 1,012
	move 4,010
	pushj 17,dsh_builtin_job_control
%L372:
	move 6,1
	jrst %L140
%L299:
	caie 2,1
	jrst %L300
	addi 012,0100
	movei 011,7
%L311:
	move 010,(012)
	addi 012,1
	jumpe 010,%L303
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
%L303:
	movei 6,0
	sojl 011,%L140	; decrement_and_branch_until_zero
	jrst %L311
%L300:
	caie 2,2
	jrst %L313
	movei 010,0777762(017)
	move 1,010
	move 2,3
	pushj 17,dsh_s6_from_counted
	jumpn 1,%L313
	move 1,010
	pushj 17,dsh_find_equal
	move 3,1
	jumpg 1,%L312
%L313:
	movei 6,2
	jrst %L140
%L312:
	movei 013,0777732(017)
	movei 014,0777746(017)
	move 1,010
	move 2,3
	move 3,013
	move 4,014
	pushj 17,dsh_split_assignment
	movei 6,2
	jumpn 1,%L140
	move 1,012
	move 2,013
	pushj 17,dsh_alias_find
	move 011,1
	caie 1,010
	jrst %L335
	movei 011,0
	move 3,012
	addi 3,0100
%L341:
	move 4,(3)
	addi 3,1
	jumpe 4,%L337
	addi 011,1
	caig 011,7
	jrst %L341
%L337:
	movei 6,1
	cain 011,010
	jrst %L140
	move 010,012
	add 010,011
	movei 1,016
	pushj 17,dsh_heap_alloc
	movem 1,0100(010)
	movei 6,1
	jumpe 1,%L140
%L335:
	add 012,011
	move 010,0100(012)
	move 1,013
	move 2,010
	pushj 17,dsh_record_copy
	add 010,1
	move 1,014
	move 2,010
	pushj 17,dsh_record_copy
	jrst %L360
%L356:
	movei 6,2
	caie 2,2
	jrst %L140
	move 1,012
	move 2,3
	pushj 17,dsh_alias_find
	move 011,1
	cain 1,010
	jrst %L360
	move 010,012
	add 010,1
	move 1,0100(010)
	pushj 17,dsh_heap_free
	setzm 0100(010)
%L360:
	movei 6,0
	jrst %L140
%L363:
	seto 6,
%L140:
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
	jumpl 2,%L376
	jrst %L377
%L401:
	movei 010,1
	jrst %L381
%L402:
	movei 010,2
	jrst %L381
%L377:
	movei 013,0777753(017)
	move 1,013
	pushj 17,u_text_open_fd
	move 1,012
	pushj 17,dsh_script_init
	setzb 010,0777777(017)
%L380:
	move 1,013
	pushj 17,dsh_read_line
	camn 1,[-1]
	jrst %L381
	jumpl 1,%L401
	setzm 0777776(017)
	movei 4,0777776(017)
	movem 4,(017)
	move 1,011
	move 2,012
	movei 3,dsh_transient_v43
	movei 4,0777777(017)
	pushj 17,dsh_script_feed
	move 010,1
	jumpn 1,%L402
	movei 4,0777777(017)
	move 4,(4)
	movem 4,0132(011)
	skipn 0136(011)
	jrst %L380
%L381:
	jumpn 010,%L394
	skipe 0136(011)
	jrst %L394
	move 1,011
	move 2,012
	movei 3,0777777(017)
	pushj 17,dsh_script_finish
	jumpn 1,%L397
	movei 4,0777777(017)
	move 010,(4)
	jrst %L394
%L397:
	movei 010,2
%L394:
	move 1,012
	pushj 17,dsh_script_init
	move 1,013
	pushj 17,u_text_close
	move 1,010
%L376:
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
	jumpn 1,%L422
	move 1,010
	movei 2,dsh_transient_v43
	pop 017,010
	jrst dsh_execute_counted_file
%L422:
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
	jrst %L424
	camle 010,014
	jrst %L426
	add 012,(011)
	move 1,013
	move 2,012
	pushj 17,dsh_record_copy
%L426:
	movem 010,(011)
	movei 1,0
%L424:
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
	jrst %L433
	caile 3,0100
	jrst %L433
	caig 5,0146
	jumpn 4,%L432
%L433:
	seto 1,
	jrst %L429
%L432:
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
	jrst %L429
	camle 013,016
	jrst %L435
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
%L435:
	movem 013,(015)
	movei 1,0
%L429:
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
	jrst %L441
	movei 3,(017)
	pushj 17,dsh_append_record
	jumpe 1,%L440
%L441:
	seto 4,
	jrst %L439
%L440:
	movei 012,0
	caml 012,015
	jrst %L472
	move 010,0777766(017)
%L452:
	move 1,011
	move 2,013
	movei 3,(017)
	move 4,(010)
	addi 010,1
	pushj 17,dsh_append_record
	seto 4,
	jumpn 1,%L439
	addi 012,1
	camge 012,015
	jrst %L452
%L472:
	setzb 014,012
	move 010,016
%L464:
	move 4,(010)
	and 4,[0200000000000]
	jumpe 4,%L455
	move 1,011
	move 2,013
	movei 3,(017)
	move 4,010
	pushj 17,dsh_append_env_record
	seto 4,
	jumpn 1,%L439
	addi 014,1
%L455:
	addi 010,1
	addi 012,1
	caig 012,077
	jrst %L464
	movei 1,(017)
	move 2,(017)
	addi 2,3
	seto 4,
	caile 2,0300
	jrst %L439
	move 4,2
	camle 2,013
	jrst %L439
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
%L439:
	move 1,4
	move 016,0777771(017)
	movei 0,010
	hrli 0,0777772(017)
	blt 0,015
	sub 017,[010,,010]
	popj 17,

dsh_path_exists:
	add 017,[010,,010]
	movem 010,0777771(017)
	movei 010,0
	movei 2,dsh_transient_v43
	movei 3,022
	pushj 17,dsh_s6_pack
	jumpn 1,%L478
	movei 1,dsh_transient_v43
	movei 2,0777772(017)
	pushj 17,dsys_stat
	jumpn 1,%L478
	movei 010,1
%L478:
	move 1,010
	move 010,0777771(017)
	sub 017,[010,,010]
	popj 17,

dsh_query_path:
	push 017,010
	push 017,011
	move 010,1
	pushj 17,dsh_path_exists
	movei 4,0177
	jumpe 1,%L493
	movei 011,0
	movei 1,1
	move 2,010
	pushj 17,dsh_s6_put
	jumpn 1,%L496
	movei 1,1
	pushj 17,u_crlf
	jumpe 1,%L495
%L496:
	movei 011,1
%L495:
	move 4,011
%L493:
	move 1,4
	pop 017,011
	pop 017,010
	popj 17,

dsh_launch_path:
	add 017,[015,,015]
	movem 016,0777764(017)
	movei 0,0777765(017)
	hrli 0,010
	blt 0,0777772(017)
	move 015,1
	move 012,2
	move 013,3
	move 014,4
	move 016,0777762(017)
	movei 011,dsh_transient_v43
	movem 3,(017)
	movem 4,0777777(017)
	movem 016,0777776(017)
	move 6,0777761(017)
	movem 6,0777775(017)
	move 6,0777760(017)
	movem 6,0777774(017)
	move 6,0777757(017)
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
	move 6,0777761(017)
	movem 6,0777775(017)
	move 6,0777760(017)
	movem 6,0777774(017)
	move 6,0777757(017)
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
	pushj 17,dsh_path_exists
	skipe 1
	tdza 4,4
	movei 4,1
	addi 4,0176
	jrst %L497
%L510:
	skipn 0777756(017)
	jrst %L512
	move 6,0777756(017)
	movem 010,(6)
%L512:
	movei 4,0
%L497:
	move 1,4
	move 016,0777764(017)
	movei 0,010
	hrli 0,0777765(017)
	blt 0,015
	sub 017,[015,,015]
	popj 17,

dsh_make_path:
	push 017,010
	move 010,1
	pushj 17,dsh_copy_range
	seto 4,
	jumpn 1,%L513
	skipn (010)
	jrst %L515
	move 2,(010)
	subi 2,1
	move 1,010
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L515
	move 1,010
	movei 2,057
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L513
%L515:
	move 1,010
	move 2,0777776(017)
	pushj 17,dsh_s6_append_s6
	move 4,1
%L513:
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
	move 014,3
	move 015,4
	setzb 013,010
	camle 010,(2)
	jrst %L537
%L535:
	camn 010,(011)
	jrst %L525
	move 1,011
	move 2,010
	pushj 17,dsh_s6_get
	caie 1,072
	jrst %L523
%L525:
	movei 012,0777760(017)
	move 6,0777747(017)
	movem 6,(017)
	move 1,012
	move 2,011
	move 3,013
	move 4,010
	pushj 17,dsh_make_path
	movei 4,2
	jumpn 1,%L520
	jumpn 014,%L528
	move 1,012
	pushj 17,dsh_query_path
	jrst %L529
%L528:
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
	move 3,014
	move 4,015
	pushj 17,dsh_launch_path
%L529:
	move 4,1
	caie 1,0177
	jrst %L520
	move 013,010
	addi 013,1
%L523:
	addi 010,1
	camg 010,(011)
	jrst %L535
%L537:
	movei 4,0177
%L520:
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
	caie 1,057
	jrst %L541
	jumpn 013,%L544
	move 1,011
	pushj 17,dsh_query_path
	jrst %L538
%L544:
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
	jrst %L538
%L541:
	addi 010,1
	camge 010,(011)
	jrst %L546
%L550:
	move 1,012
	pushj 17,dsh_path_value
	move 2,1
	movei 1,0177
	jumpe 2,%L538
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
%L538:
	move 016,0777764(017)
	movei 0,010
	hrli 0,0777765(017)
	blt 0,015
	sub 017,[015,,015]
	popj 17,

%LLC0:
	.word	0101114111101
	.word	0123040000000
%LLC1:
	.word	0102125111114
	.word	0124111116040
	.word	0
%LLC2:
	.word	0106125116103
	.word	0124111117116
	.word	040000000000
dsh_whence:
	add 017,[025,,025]
	movei 0,0777754(017)
	hrli 0,010
	blt 0,0777757(017)
	move 012,1
	move 010,3
	caie 2,2
	jrst %L553
	movei 013,0777760(017)
	move 1,013
	move 2,1(3)
	pushj 17,dsh_s6_from_counted
	jumpn 1,%L553
	skipe 0777760(017)
	jrst %L552
%L553:
	movei 1,2
	jrst %L551
%L552:
	move 1,013
	pushj 17,dsh_builtin_id
	move 011,1
	cain 1,017
	jrst %L562
	move 1,012
	move 2,1(010)
	pushj 17,dsh_alias_find
	move 010,1
	cain 1,010
	jrst %L562
	movei 011,0
	movei 1,1
	move 2,[POINT 9,%LLC0,8]
	pushj 17,u_puts
	jumpn 1,%L569
	add 012,010
	move 1,0100(012)
	pushj 17,dsh_alias_value
	move 2,1
	movei 1,1
	pushj 17,u_put_s6
	jumpn 1,%L569
	movei 1,1
	pushj 17,u_crlf
	jumpe 1,%L568
%L569:
	movei 011,1
%L568:
	move 1,011
	jrst %L551
%L562:
	move 2,[POINT 9,%LLC1,8]
	came 011,[-1]
	jrst %L584
	move 1,013
	pushj 17,dsh_find_function
	jumpe 1,%L591
	skipe (1)
	jrst %L590
%L591:
	setzm (017)
	movei 6,1
	movem 6,0777777(017)
	setzm 0777776(017)
	setzm 0777775(017)
	setzm 0777774(017)
	move 1,012
	setzb 2,3
	move 4,013
	pushj 17,dsh_launch_external
	jrst %L551
%L590:
	move 2,[POINT 9,%LLC2,8]
%L584:
	movei 010,0
	movei 1,1
	pushj 17,u_puts
	jumpn 1,%L598
	movei 1,1
	movei 2,0777760(017)
	pushj 17,dsh_s6_put
	jumpn 1,%L598
	movei 1,1
	pushj 17,u_crlf
	jumpe 1,%L597
%L598:
	movei 010,1
%L597:
	move 1,010
%L551:
	movei 0,010
	hrli 0,0777754(017)
	blt 0,013
	sub 017,[025,,025]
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
	jrst %L603
	movei 1,014
	move 2,011
	pop 017,011
	pop 017,010
	jrst dsys_procctl
%L603:
	pop 017,011
	pop 017,010
	popj 17,

dsh_tty_take:
	push 017,010
	move 010,1
	skipn 0134(1)
	jrst %L606
	movei 1,014
	move 2,0133(010)
	pushj 17,dsys_procctl
%L606:
	skipn 0135(010)
	jrst %L605
	movei 1,027
	movei 2,0
	pop 017,010
	jrst dsys_procctl
%L605:
	pop 017,010
	popj 17,

dsh_tty_mode:
	movei 1,026
	movei 2,0
	pushj 17,dsys_procctl
	move 4,1
	andi 4,7
	jumpge 1,%L610
	movei 4,017
%L610:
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
	jumpn 1,%L611
	skipn 0135(012)
	jrst %L614
	move 1,012
	move 2,(011)
	movei 3,7
	pushj 17,dsh_tty_give
%L614:
	move 1,(011)
	movei 2,0777773(017)
	movei 3,0
	pushj 17,dsys_wait
	move 010,1
	movei 013,017
	came 1,(011)
	jrst %L616
	skipn 0134(012)
	jrst %L616
	pushj 17,dsh_tty_mode
	move 013,1
%L616:
	skipn 0135(012)
	jrst %L617
	move 1,012
	pushj 17,dsh_tty_take
%L617:
	movei 1,2
	came 010,(011)
	jrst %L611
	movei 1,0777773(017)
	ldb 011,[POINT 2,(1),17]
	caie 011,1
	jrst %L619
	hrrz 1,(1)
	jrst %L611
%L619:
	caie 011,2
	jrst %L620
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
	jrst %L611
%L620:
	movei 1,2
%L611:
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
	jrst %L633
%L632:
	caml 010,0777767(017)
	jrst %L626
	move 1,(017)
	move 2,010
	pushj 17,dsh_s6_get
	move 011,1
	caie 1,052
	jrst %L627
	move 1,014
	move 2,010
	pushj 17,dsh_mask_test
	jumpn 1,%L627
	move 016,010
	addi 010,1
	move 015,012
	jrst %L623
%L627:
	caie 011,077
	jrst %L630
	move 1,014
	move 2,010
	pushj 17,dsh_mask_test
	jumpe 1,%L629
%L630:
	move 1,013
	move 2,012
	pushj 17,dsh_s6_get
	came 011,1
	jrst %L626
%L629:
	addi 010,1
	aoja 012,%L623
%L626:
	movei 1,0
	jumpl 016,%L622
	move 010,016
	addi 010,1
	aos 012,015
%L623:
	camge 012,(013)
	jrst %L632
	jrst %L633
%L637:
	addi 010,1
%L633:
	caml 010,0777767(017)
	jrst %L634
	move 1,(017)
	move 2,010
	pushj 17,dsh_s6_get
	caie 1,052
	jrst %L634
	move 1,014
	move 2,010
	pushj 17,dsh_mask_test
	jumpe 1,%L637
%L634:
	came 010,0777767(017)
	tdza 1,1
	movei 1,1
%L622:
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
	jrst %L643
	move 011,4(2)
	move 6,(011)
	caie 6,5
	jrst %L646
	move 4,1(011)
	lsh 4,-6
	camn 4,[04154514163]
	jrst %L643
%L646:
	move 1,012
	move 2,011
	pushj 17,dsh_alias_find
	move 010,1
	movei 3,0
	cain 1,010
	jrst %L643
	add 012,1
	move 1,0100(012)
	pushj 17,dsh_alias_value
	move 011,1
	move 1,013
	movei 2,0
	pushj 17,dsh_argv_erase
	setzb 012,010
	caml 010,(011)
	jrst %L675
%L672:
	movei 014,0777765(017)
	move 1,014
	pushj 17,dsh_s6_clear
	caml 012,(011)
	jrst %L659
%L665:
	move 2,012
	addi 012,1
	move 1,011
	pushj 17,dsh_record_get
	move 2,1
	cain 1,040
	jrst %L659
	move 1,014
	pushj 17,dsh_s6_append
	seto 3,
	jumpn 1,%L643
	camge 012,(011)
	jrst %L665
%L659:
	skipn 0777765(017)
	jrst %L653
	move 1,013
	move 2,010
	movei 3,0777765(017)
	pushj 17,dsh_argv_insert
	seto 3,
	jumpn 1,%L643
	addi 010,1
%L653:
	camge 012,(011)
	jrst %L672
%L675:
	skipn 1,010
	seto 1,
	move 3,1
%L643:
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
	jrst %L688
%L686:
	move 1,010
	move 2,011
	pushj 17,dsh_record_get
	cain 1,052
	jrst %L685
	caie 1,077
	jrst %L682
%L685:
	move 1,012
	move 2,011
	pushj 17,dsh_mask_test
	movei 4,1
	jumpe 1,%L679
%L682:
	addi 011,1
	hrrz 4,(010)
	move 3,011
	tlc 3,0400000
	tlc 4,0400000
	camge 3,4
	jrst %L686
%L688:
	movei 4,0
%L679:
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
	jrst %L690
	movei 4,(010)
	hrl 4,2
	blt 4,013(010)
%L690:
	skipn 4,(1)
	jrst %L692
	caie 4,1
	jrst %L693
	movei 2,0
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L692
%L693:
	move 1,010
	movei 2,057
	pushj 17,dsh_s6_append
	jumpn 1,%L694
%L692:
	move 1,010
	move 2,011
	pop 017,011
	pop 017,010
	jrst dsh_s6_append_s6
%L694:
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
%L717:
	jrst %L718
%L722:
	addi 011,1
%L718:
	caml 011,(012)
	jrst %L767
	move 1,012
	move 2,011
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L722
	camge 011,(012)
	jrst %L723
%L767:
	skipn 0777751(017)
	jrst %L724
	move 1,013
	movei 2,dsh_transient_v43
	movei 3,022
	pushj 17,dsh_s6_pack
	jumpn 1,%L771
	movei 1,dsh_transient_v43
	movei 2,dsh_transient_v43+022
	pushj 17,dsys_stat
	jumpn 1,%L771
%L724:
	move 1,0777750(017)
	move 2,(016)
	move 3,013
	pushj 17,dsh_argv_insert
	seto 4,
	jumpn 1,%L695
	aos (016)
	jrst %L771
%L723:
	move 014,011
	movei 010,0
	caml 011,(012)
	jrst %L729
%L734:
	move 1,012
	move 2,011
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L729
	cain 1,052
	jrst %L733
	caie 1,077
	jrst %L732
%L733:
	move 1,015
	move 2,011
	pushj 17,dsh_mask_test
	jumpn 1,%L732
	movei 010,1
%L732:
	addi 011,1
	camge 011,(012)
	jrst %L734
%L729:
	jumpn 010,%L735
	skipn 4,0777762(017)
	jrst %L736
	caie 4,1
	jrst %L737
	movei 1,0777762(017)
	movei 2,0
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L736
%L737:
	movei 1,0777762(017)
	movei 2,057
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L695
%L736:
	move 010,014
	caml 014,011
	jrst %L718
%L747:
	move 1,012
	move 2,010
	pushj 17,dsh_s6_get
	move 2,1
	movei 1,0777762(017)
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L695
	addi 010,1
	camge 010,011
	jrst %L747
	jrst %L718
%L735:
	skipe (013)
	jrst %L748
	movei 6,1
	movem 6,dsh_transient_v43
	movsi 6,0160000
	movem 6,dsh_transient_v43+1
	jrst %L749
%L748:
	move 1,013
	movei 2,dsh_transient_v43
	movei 3,022
	pushj 17,dsh_s6_pack
	movei 4,0
	jumpn 1,%L695
%L749:
	movei 1,dsh_transient_v43
	movei 2,0
	pushj 17,dsys_open
	move 010,1
	movei 4,0
	jumpl 1,%L695
%L752:
	move 1,010
	movei 2,dsh_transient_v43
	pushj 17,dsys_dirread
	jumple 1,%L753
	skipl 6,dsh_transient_v43
	cail 6,031
	jrst %L752
	movei 1,dsh_transient_v43+022
	movei 2,dsh_transient_v43
	pushj 17,dsh_s6_from_counted
	jumpn 1,%L752
	movem 011,(017)
	movei 1,dsh_transient_v43+022
	move 2,012
	move 3,015
	move 4,014
	pushj 17,dsh_wild_match
	jumpe 1,%L752
	movei 1,dsh_transient_v43+036
	move 2,013
	movei 3,dsh_transient_v43+022
	pushj 17,dsh_path_join
	jumpn 1,%L762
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
	jumpe 1,%L752
%L762:
	move 1,010
	pushj 17,dsys_close
	seto 4,
	jrst %L695
%L753:
	move 1,010
	pushj 17,dsys_close
%L771:
	movei 4,0
%L695:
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
	jumpe 3,%L773
	addi 014,2
%L773:
	setzm 0777771(017)
	setzb 6,0777773(017)
	caml 6,0777774(017)
	jrst %L811
%L809:
	move 6,0777773(017)
	camge 6,0777772(017)
	jrst %L778
	move 011,014
	addi 014,2
	jrst %L779
%L778:
	movei 011,0
%L779:
	move 4,012
	add 4,0777771(017)
	move 1,4(4)
	move 2,011
	pushj 17,dsh_has_wild
	jumpn 1,%L780
	aos 0777771(017)
	jrst %L776
%L780:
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
	jrst %L789
	move 1,016
	movei 2,0
	pushj 17,dsh_s6_get
	caie 1,057
	jrst %L789
	move 1,013
	movei 2,057
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L772
	movei 6,1
	movem 6,0777775(017)
%L789:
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
	jumpn 1,%L772
	move 2,(010)
	came 2,015
	jrst %L776
	move 1,012
	move 3,016
	pushj 17,dsh_argv_insert
	seto 4,
	jumpn 1,%L772
	aos (010)
%L776:
	aos 6,0777773(017)
	camge 6,0777774(017)
	jrst %L809
%L811:
	movei 4,0
%L772:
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
	jumpl 1,%L813
	movei 2,0
	pushj 17,dsys_dup2
	move 1,011
	pushj 17,dsys_close
%L813:
	jumpl 010,%L812
	move 1,010
	movei 2,1
	pushj 17,dsys_dup2
	move 1,010
	pop 017,011
	pop 017,010
	jrst dsys_close
%L812:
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
	jumpe 1,%L816
	movei 1,0
	pushj 17,dsys_dup
	movem 1,(011)
	jumpl 1,%L819
	move 1,012
	movei 2,0
	pushj 17,dsys_dup2
	jumpl 1,%L819
%L816:
	cain 013,1
	jrst %L820
	movei 1,1
	pushj 17,dsys_dup
	movem 1,(010)
	jumpl 1,%L819
	move 1,013
	movei 2,1
	pushj 17,dsys_dup2
	jumpl 1,%L819
%L820:
	movei 1,0
	jrst %L815
%L819:
	move 1,(011)
	move 2,(010)
	pushj 17,dsh_builtin_fds_restore
	setom (010)
	setom (011)
	seto 1,
%L815:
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
	jrst %L825
	move 1,2
	movei 2,dsh_transient_v43
	pushj 17,dsh_plain_record
	movei 1,dsh_transient_v43
	movei 2,0
	pushj 17,dsys_open
	move 011,1
	seto 1,
	jumpl 011,%L824
	move 1,010
	pushj 17,dsh_record_words
	add 010,1
%L825:
	trnn 013,2
	jrst %L834
	move 1,010
	movei 2,dsh_transient_v43
	pushj 17,dsh_plain_record
	movei 2,015
	trnn 013,4
	movei 2,031
	movei 1,dsh_transient_v43
	pushj 17,dsys_open
	move 012,1
	jumpge 1,%L834
	camn 011,014
	jrst %L844
	move 1,011
	pushj 17,dsys_close
%L844:
	seto 1,
	jrst %L824
%L834:
	movem 011,@0777772(017)
	movem 012,@0777771(017)
	movei 1,0
%L824:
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
	jrst %L846
	came 4,2
	pushj 17,dsys_close
%L846:
	trnn 010,2
	jrst %L845
	camn 012,011
	jrst %L845
	move 1,012
	pushj 17,dsys_close
%L845:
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
	jumpe 2,%L854
	movei 6,capture%4
	movem 6,0777772(017)
	movem 2,0777773(017)
	movei 6,3
	jrst %L855
%L854:
	movei 6,2
%L855:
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
	jrst %L894
	move 4,(2)
	lsh 4,-027
	jumpn 4,%L894
	movei 011,0777762(017)
	move 2,011
	pushj 17,dsh_plain_record
	pushj 17,dsys_pipe
	movei 3,2
	camn 1,[-1]
	jrst %L857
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
	jumpe 011,%L865
	move 1,012
	pushj 17,dsys_close
	move 3,011
	jrst %L857
%L865:
	move 1,013
	pushj 17,dsh_s6_clear
	setzb 010,011
	movei 014,0777737(017)
	move 1,014
	move 2,012
	pushj 17,u_text_open_fd
	jrst %L868
%L887:
	jumpn 010,%L868
	jumpe 011,%L877
%L881:
	move 1,013
	movei 2,040
	pushj 17,dsh_s6_append
	jumpe 1,%L880
	movei 010,1
%L880:
	soje 011,%L877	; decrement_and_branch_until_zero
	jumpe 010,%L881
	jrst %L882
%L877:
	jumpn 010,%L882
	move 1,013
	move 2,012
	pushj 17,dsh_s6_append_record
	jumpe 1,%L882
	movei 010,1
%L882:
	addi 011,1
%L868:
	movei 012,0777762(017)
	move 1,014
	move 2,012
	movei 3,014
	pushj 17,u_text_gets6
	jumpge 1,%L887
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
	jrst %L894
	jumpn 010,%L894
	movei 3,0777777(017)
	ldb 4,[POINT 2,(3),17]
	caie 4,1
	jrst %L894
	hrrz 4,(3)
	movei 3,0
	jumpe 4,%L857
%L894:
	movei 3,2
%L857:
	move 1,3
	movei 0,010
	hrli 0,0777731(017)
	blt 0,015
	sub 017,[050,,050]
	popj 17,

dsh_expand_node_argv:
	add 017,[0110,,0110]
	movem 016,0777671(017)
	movei 0,0777672(017)
	hrli 0,010
	blt 0,0777677(017)
	movem 1,0777774(017)
	move 011,3
	movem 4,0777775(017)
	ldb 6,[POINT 5,(2),15]
	movem 6,0777776(017)
	setzm 0777777(017)
	move 3,(2)
	ldb 015,[POINT 4,(2),10]
	move 4,3
	lsh 4,-031
	andi 4,0760
	lsh 4,4
	ior 015,4
	move 010,2
	addi 010,1
	lsh 3,-5
	andi 3,01777
	sub 010,3
	movei 013,0
	seto 1,
	caile 6,030
	jrst %L896
	movei 012,0
	caml 012,6
	jrst %L954
	movei 7,0777700(017)
	movem 7,(017)
	move 014,011
	addi 014,4
%L947:
	move 1,010
	pushj 17,dsh_record_words
	move 016,1
	caig 012,1
	jrst %L903
	trne 015,010
	jrst %L903
	move 6,(010)
	came 6,(013)
	jrst %L903
	movei 2,1
	caml 2,1
	jrst %L905
	move 7,1(010)
	came 7,1(013)
	jrst %L905
	move 3,010
	addi 3,1
	move 4,013
	addi 4,1
%L911:
	addi 4,1
	addi 2,1
	caml 2,016
	jrst %L905
	addi 3,1
	move 6,(3)
	camn 6,(4)
	jrst %L911
%L905:
	came 2,016
	jrst %L903
	skipe 0777777(017)
	jrst %L913
	movei 2,0777700(017)
	subi 2,2
	move 4,012
	lsh 4,1
	add 2,4
	move 1,0777777(014)
	pushj 17,dsh_has_wild
	jumpn 1,%L903
%L913:
	move 7,0777777(014)
	movem 7,(014)
	aos 3(011)
	move 6,(017)
	move 4,0777777(6)
	move 7,0777776(6)
	movem 7,(6)
	movem 4,1(6)
	movei 6,1
	movem 6,0777777(017)
	jrst %L922
%L903:
	setzm 0777777(017)
	trnn 015,010
	jrst %L923
	move 4,015
	lsh 4,-010
	andi 4,037
	came 012,4
	jrst %L923
	move 1,0777774(017)
	move 2,010
	movei 3,0777760(017)
	pushj 17,dsh_capture_subst
	jumpn 1,%L958
	movei 1,0777700(017)
	move 4,012
	lsh 4,1
	add 1,4
	pushj 17,dsh_mask_clear
	jrst %L931
%L923:
	movei 4,0777700(017)
	move 3,012
	lsh 3,1
	add 4,3
	move 1,0777774(017)
	move 2,010
	movei 3,0777760(017)
	pushj 17,dsh_expand_record
	jumpn 1,%L958
%L931:
	move 1,011
	move 2,3(011)
	movei 3,0777760(017)
	pushj 17,dsh_argv_insert
	jumpn 1,%L958
%L922:
	move 013,010
	add 010,016
	movei 7,2
	addm 7,(017)
	addi 014,1
	addi 012,1
	camge 012,0777776(017)
	jrst %L947
%L954:
	move 6,0777775(017)
	movem 010,(6)
	move 1,0777774(017)
	move 2,011
	pushj 17,dsh_alias_expand
	move 012,1
	seto 1,
	jumpl 012,%L896
	jrst %L948
%L958:
	seto 1,
	jrst %L896
%L948:
	move 1,011
	movei 2,0777700(017)
	move 3,012
	pushj 17,dsh_glob_argv
%L896:
	move 016,0777671(017)
	movei 0,010
	hrli 0,0777672(017)
	blt 0,015
	sub 017,[0110,,0110]
	popj 17,

%LLC3:
	.word	055126000000
%LLC4:
	.word	055055000000
%LLC5:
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
	move 014,1
	movem 2,0777772(017)
	movem 3,0777773(017)
	move 011,4
	move 012,0777741(017)
	movei 015,0
	jumpn 4,%L960
	movei 1,0176
	skipe 0777736(017)
	jrst %L1008
	movei 1,0
	jrst %L1008
%L960:
	movei 010,0777752(017)
	move 1,010
	move 2,(012)
	pushj 17,dsh_s6_from_counted
	movei 4,2
	jumpn 1,%L959
	jrst %L963
%L1043:
	movei 013,020
	jrst %L969
%L963:
	move 1,010
	pushj 17,dsh_builtin_id
	move 013,1
	caie 1,022
	jrst %L969
%L997:
	movei 015,1
	soje 011,%L1044	; decrement_and_branch_until_zero
	movei 010,0777752(017)
	addi 012,1
	move 1,010
	move 2,(012)
	pushj 17,dsh_s6_from_counted
	jumpn 1,%L1044
	move 1,010
	move 2,[POINT 9,%LLC3,8]
	pushj 17,dsh_s6_eq_text
	jumpn 1,%L1043
	move 1,010
	move 2,[POINT 9,%LLC4,8]
	pushj 17,dsh_s6_eq_text
	jumpe 1,%L981
	soje 011,%L1044	; decrement_and_branch_until_zero
	addi 012,1
	move 1,010
	move 2,(012)
	pushj 17,dsh_s6_from_counted
	jumpe 1,%L991
	jrst %L1044
%L981:
	skipn 0777752(017)
	jrst %L991
	move 1,010
	movei 2,0
	pushj 17,dsh_s6_get
	cain 1,055
	jrst %L1044
%L991:
	move 1,010
	pushj 17,dsh_builtin_id
	move 013,1
	cain 1,022
	jrst %L997
%L969:
	came 013,[-1]
	jrst %L998
	jumpn 015,%L998
	movei 010,0777752(017)
	move 1,010
	pushj 17,dsh_find_function
	move 2,1
	jumpe 1,%L1002
	skipn (1)
	jrst %L1002
	movei 4,0176
	skipe 0777736(017)
	jrst %L959
	move 1,014
	move 3,011
	move 4,012
	pushj 17,dsh_exec_function
	jrst %L1008
%L1002:
	caie 011,1
	jrst %L998
	move 1,010
	pushj 17,dsh_find_equal
	move 3,1
	jumple 1,%L998
	skipe 0777736(017)
	jrst %L1007
	move 1,014
	move 2,010
	movei 4,0
	pushj 17,dsh_assign_pair
	jrst %L1008
%L1007:
	movei 1,0176
%L1008:
	move 4,1
	jrst %L959
%L998:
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
	jumpn 1,%L959
	skipn 0777736(017)
	jrst %L1014
	movei 010,0176
	came 013,[-1]
	jrst %L1019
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
	move 1,014
	move 2,011
	move 3,012
	movei 4,0777752(017)
	pushj 17,dsh_launch_external
	jrst %L1046
%L1014:
	move 1,(015)
	move 2,(016)
	movei 3,0777770(017)
	movei 4,0777771(017)
	pushj 17,dsh_builtin_fds
	movei 010,2
	jumpn 1,%L1023
	seto 010,
	camn 013,[-1]
	jrst %L1025
	cail 013,010
	cail 013,012
	jrst %L1026
	move 1,014
	move 2,011
	move 3,012
	pushj 17,dsh_builtin_source
	jrst %L1045
%L1026:
	caie 013,020
	jrst %L1028
	move 1,014
	move 2,011
	move 3,012
	pushj 17,dsh_whence
	jrst %L1045
%L1044:
	movei 4,2
	jrst %L959
%L1028:
	move 1,014
	move 2,011
	move 3,012
	move 4,013
	pushj 17,dsh_builtin_counted
%L1045:
	move 010,1
%L1025:
	movei 4,0777770(017)
	move 1,(4)
	movei 4,0777771(017)
	move 2,(4)
	pushj 17,dsh_builtin_fds_restore
%L1023:
	jumpge 010,%L1019
	move 015,(015)
	movem 015,(017)
	move 016,(016)
	movem 016,0777777(017)
	move 1,014
	move 2,011
	move 3,012
	movei 4,0777752(017)
	pushj 17,dsh_run_external
%L1046:
	move 010,1
%L1019:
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
	jrst %L1033
	caie 013,020
	jrst %L1034
	movei 1,0777752(017)
	move 2,1(012)
	pushj 17,dsh_s6_from_counted
%L1034:
	movei 1,2
	move 2,[POINT 9,%LLC5,8]
	pushj 17,u_puts
	movei 1,2
	movei 2,0777752(017)
	pushj 17,dsh_s6_put
	movei 1,2
	pushj 17,u_crlf
%L1033:
	move 4,010
%L959:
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
	jumpn 1,%L1052
	move 4,011
	addi 4,034
	move 1,0777705(017)
	camn 1,4
	jrst %L1053
	move 2,0777706(017)
	pushj 17,dsh_heap_trim
%L1053:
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
%L1052:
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
%L1084:
	move 010,(4)
	addi 4,1
	jumpe 010,%L1080
	move 6,(010)
	came 6,015
	jrst %L1078
	jrst %L1077
%L1080:
	jumpge 3,%L1078
	move 3,013
%L1078:
	addi 013,1
	caig 013,3
	jrst %L1084
%L1077:
	caie 013,4
	jrst %L1085
	seto 1,
	jumpl 3,%L1075
	move 013,3
	movei 1,020
	pushj 17,dsh_heap_alloc
	move 010,1
	seto 1,
	jumpe 010,%L1075
	move 4,012
	add 4,013
	movem 010,0110(4)
	aos 0143(012)
	hrrz 011,0143(012)
	jumpn 014,%L1091
	move 1,010
	addi 1,4
	pushj 17,dsh_s6_clear
	jrst %L1091
%L1085:
	move 1,010
	pushj 17,dsh_job_serial
	move 011,1
%L1091:
	jumpn 011,%L1093
	aos 0143(012)
	hrrz 011,0143(012)
%L1093:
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
	jumpe 014,%L1094
	move 1,010
	addi 1,4
	move 2,014
	pushj 17,dsh_s6_copy
%L1094:
	move 1,013
%L1075:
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
	jumpe 4,%L1109
%L1107:
	move 1,012
	iori 1,0400
	movei 2,0777774(017)
	movei 3,0
	pushj 17,dsys_wait
	movei 4,2
	jumpl 1,%L1097
	movei 3,0777774(017)
	ldb 4,[POINT 2,(3),17]
	caie 4,1
	jrst %L1103
	subi 010,1
	came 1,013
	jrst %L1098
	hrrz 011,(3)
	jrst %L1098
%L1103:
	caie 4,2
	jrst %L1098
	skipn 0777764(017)
	jrst %L1106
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
	jumpl 1,%L1097
%L1106:
	movei 4,1
	jrst %L1097
%L1098:
	jumpn 010,%L1107
%L1109:
	move 4,011
%L1097:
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
	jrst %L1110
	setzm 0777776(017)
	caie 2,2
	jrst %L1112
	move 1,3
	movei 2,0
	pushj 17,dsh_record_get
	caie 1,045
	jrst %L1113
	move 1,010
	movei 2,1
	movei 3,0777776(017)
	pushj 17,dsh_parse_uint
	jumpn 1,%L1115
	movei 3,0777776(017)
	skipn 4,(3)
	jrst %L1115
	cail 4,0
	cail 4,5
	trna
	jrst %L1114
%L1115:
	hrroi 4,0777776
	jrst %L1110
%L1114:
	move 011,(3)
	subi 011,1
	move 015,4
	jrst %L1112
%L1113:
	move 1,010
	movei 2,0
	movei 3,0777776(017)
	pushj 17,dsh_parse_uint
	hrroi 4,0777776
	jumpn 1,%L1110
	jrst %L1118
%L1137:
	move 4,010
	jrst %L1110
%L1118:
	movei 6,1
	movem 6,(017)
%L1112:
	seto 013,
	movei 016,0
	move 010,011
	caml 011,015
	jrst %L1136
	add 012,011
	addi 012,0110
%L1134:
	move 011,(012)
	addi 012,1
	jumpe 011,%L1122
	skipn (017)
	jrst %L1124
	movei 4,0777776(017)
	move 6,(011)
	came 6,(4)
	jrst %L1122
%L1124:
	move 1,011
	pushj 17,dsh_job_state
	skipe 0777765(017)
	jrst %L1129
	cain 1,2
	jrst %L1122
%L1129:
	skipn 0777777(017)
	jrst %L1127
	caie 1,1
	jrst %L1122
%L1127:
	cain 014,2
	jrst %L1137
	move 1,011
	pushj 17,dsh_job_serial
	jumpl 013,%L1133
	camg 1,016
	jrst %L1122
%L1133:
	move 013,010
	move 016,1
%L1122:
	addi 010,1
	camge 010,015
	jrst %L1134
%L1136:
	move 4,013
%L1110:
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
	jrst %L1138
%L1140:
	move 1,(010)
	iori 1,0400
	movei 2,(017)
	movei 3,1
	pushj 17,dsys_wait
	jumple 1,%L1138
	movei 3,(017)
	ldb 4,[POINT 2,(3),17]
	caie 4,1
	jrst %L1146
	skipe 2(010)
	sos 2(010)
	came 1,1(010)
	jrst %L1148
	hrrz 2,(3)
	move 1,010
	pushj 17,dsh_job_set_status
%L1148:
	skipe 2(010)
	jrst %L1140
	move 1,010
	movei 2,2
	pushj 17,dsh_job_set_state
	jrst %L1138
%L1146:
	caie 4,2
	jrst %L1151
	move 1,010
	movei 2,1
	jrst %L1154
%L1151:
	caie 4,3
	jrst %L1140
	move 1,010
	movei 2,0
%L1154:
	pushj 17,dsh_job_set_state
	jrst %L1140
%L1138:
	move 010,0777777(017)
	sub 017,[2,,2]
	popj 17,

%LLC8:
	.word	0123124117120
	.word	0120105104000
%LLC6:
	.word	0104117116105
	.word	0
%LLC7:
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
	jrst %L1155
	movei 011,0
%L1161:
	move 1,014
	move 2,011
	pushj 17,dsh_job_poll_one
	addi 011,1
	caig 011,3
	jrst %L1161
	movei 011,0
	move 013,014
	addi 013,0110
%L1206:
	move 010,(013)
	addi 013,1
	jumpe 010,%L1164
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
	move 2,[POINT 9,%LLC8,8]
	cain 012,1
	jrst %L1185
	move 2,[POINT 9,%LLC6,8]
	caie 012,2
	move 2,[POINT 9,%LLC7,8]
%L1185:
	movei 1,1
	pushj 17,u_puts
	caie 012,2
	jrst %L1197
	movei 1,1
	movei 2,040
	pushj 17,u_putc
	move 1,010
	pushj 17,dsh_job_status
	move 2,1
	movei 1,1
	pushj 17,u_put_uint
%L1197:
	skipn 4(010)
	jrst %L1200
	movei 1,1
	movei 2,040
	pushj 17,u_putc
	addi 010,4
	movei 1,1
	move 2,010
	pushj 17,dsh_s6_put
%L1200:
	movei 1,1
	pushj 17,u_crlf
	caie 012,2
	jrst %L1164
	move 1,014
	move 2,011
	pushj 17,dsh_job_release
%L1164:
	addi 011,1
	caig 011,3
	jrst %L1206
	movei 1,0
%L1155:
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
	jrst %L1211
	pushj 17,dsh_job_poll_one
	move 1,010
	pushj 17,dsh_job_state
	caie 1,2
	jrst %L1213
	move 1,010
	pushj 17,dsh_job_status
	move 013,1
	jrst %L1236
%L1213:
	jumpe 012,%L1218
	skipn 0134(011)
	jrst %L1218
	move 1,010
	pushj 17,dsh_job_tty_mode
	move 3,1
	cain 1,017
	movei 3,7
	move 1,011
	move 2,(010)
	pushj 17,dsh_tty_give
%L1218:
	move 1,010
	pushj 17,dsh_job_state
	caie 1,1
	jrst %L1222
	movei 3,1
	jumpe 012,%L1211
%L1222:
	move 1,010
	pushj 17,dsh_job_state
	caie 1,1
	jrst %L1225
	move 2,(010)
	andi 2,0377
	iori 2,02000
	movei 1,7
	pushj 17,dsys_procctl
	jumpge 1,%L1228
	jumpe 012,%L1229
	skipn 0134(011)
	jrst %L1229
	move 1,011
	pushj 17,dsh_tty_take
%L1229:
	movei 3,1
	jrst %L1211
%L1228:
	move 1,010
	movei 2,0
	pushj 17,dsh_job_set_state
%L1225:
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
	jumpe 012,%L1231
	skipn 0134(011)
	jrst %L1231
	pushj 17,dsh_tty_mode
	move 012,1
	cain 1,017
	jrst %L1232
	move 1,010
	pushj 17,dsh_job_state
	caie 1,1
	jrst %L1232
	move 1,010
	move 2,012
	pushj 17,dsh_job_set_tty
%L1232:
	move 1,011
	pushj 17,dsh_tty_take
%L1231:
	caie 013,1
	jrst %L1236
	move 1,010
	pushj 17,dsh_job_state
	cain 1,1
	jrst %L1235
%L1236:
	move 1,011
	move 2,014
	pushj 17,dsh_job_release
%L1235:
	move 3,013
%L1211:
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
	jrst %L1239
	caie 010,014
	jrst %L1241
	caie 2,1
	jrst %L1241
	setzb 1,012
	move 010,011
	addi 010,0110
%L1247:
	move 4,(010)
	addi 010,1
	jumpe 4,%L1244
	move 1,011
	move 2,012
	movei 3,0
	pushj 17,dsh_wait_job_slot
%L1244:
	addi 012,1
	move 4,1
	cail 012,0
	cail 012,4
	jrst %L1239
	jrst %L1247
%L1241:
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
	jrst %L1239
	movei 4,1
	jumpl 1,%L1239
	cain 010,016
	jrst %L1250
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
%L1250:
	add 011,1
	move 010,0110(011)
	move 2,(010)
	andi 2,0377
	iori 2,02000
	movei 1,7
	pushj 17,dsys_procctl
	movei 4,1
	jumpl 1,%L1239
	move 1,010
	movei 2,0
	pushj 17,dsh_job_set_state
	movei 4,0
%L1239:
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
	jrst %L1255
	movei 2,0
	pushj 17,pf62_child
	move 2,011
	move 3,010
	pushj 17,dsh_pipeline_collect
	jumpn 1,%L1260
	move 1,012
	movei 2,1
	pushj 17,pf62_child
	move 2,011
	move 3,010
	pushj 17,dsh_pipeline_collect
	movei 4,0
	jumpe 1,%L1254
	jrst %L1260
%L1255:
	caie 4,1
	jrst %L1260
	move 4,(3)
	cail 4,0
	cail 4,010
	trna
	jrst %L1259
%L1260:
	seto 4,
	jrst %L1254
%L1259:
	add 011,4
	movem 1,(011)
	aos (3)
	movei 4,0
%L1254:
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
	jrst %L1262
	move 6,(010)
	caile 6,077
	jrst %L1262
%L1278:
	jumpe 012,%L1268
	move 1,010
	movei 2,040
	pushj 17,dsh_s6_append
	jumpn 1,%L1262
	move 1,010
	movei 2,041
	pushj 17,dsh_s6_append
	jumpn 1,%L1262
	move 1,010
	movei 2,040
	pushj 17,dsh_s6_append
	jumpn 1,%L1262
%L1268:
	move 2,(011)
	addi 011,1
	ldb 4,[POINT 10,(2),30]
	addi 2,1
	sub 2,4
	move 1,010
	pushj 17,dsh_s6_append_record
	jumpn 1,%L1262
	addi 012,1
	caml 012,013
	jrst %L1262
	move 6,(010)
	caig 6,077
	jrst %L1278
%L1262:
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

%LLC9:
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
	jumpge 1,%L1282
	movei 1,2
	move 2,[POINT 9,%LLC9,8]
	pushj 17,u_puts
	movei 1,2
	pushj 17,u_crlf
	move 1,011
	move 2,012
	move 3,013
	move 4,014
	pushj 17,dsh_cancel_group
	movei 1,2
	jrst %L1281
%L1282:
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
%L1281:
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
	jrst %L1288
	caie 3,017
	jrst %L1287
%L1288:
	lsh 4,-031
	trnn 4,1
	subi 1,1
%L1287:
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
	jrst %L1289
	subi 011,1
	sos 4,1
	tlc 4,0400000
	camg 4,010
	jrst %L1297
%L1295:
	ldb 4,[POINT 10,(011),30]
	sub 011,4
	sos 4,1
	tlc 4,0400000
	camle 4,010
	jrst %L1295
%L1297:
	move 3,011
%L1289:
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
	jumpe 2,%L1342
	skipn (4)
	jrst %L1342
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
	jrst %L1342
	skipn 1,shape(015)
	jrst %L1342
	move 4,014
	lsh 4,-042
	jumpn 4,%L1342
	move 4,014
	lsh 4,-5
	andi 4,01777
	came 4,2
	jrst %L1342
	caile 012,030
	jrst %L1342
	movei 7,017
	came 015,7
	tdza 3,3
	movei 3,1
	skipe 4,6
	movei 4,1
	came 3,4
	jrst %L1342
	trnn 1,4
	jrst %L1304
	jumpn 012,%L1305
	jrst %L1342
%L1304:
	jumpn 012,%L1342
%L1305:
	trnn 1,010
	jrst %L1302
	caie 012,1
	jrst %L1342
%L1302:
	caie 015,1
	jrst %L1306
	move 4,013
	andi 4,6
	cain 4,4
	jrst %L1342
	trnn 013,010
	jrst %L1309
	move 4,013
	ash 4,-4
	caml 4,012
	jrst %L1342
	jrst %L1307
%L1309:
	move 4,013
	ash 4,-4
	jumpn 4,%L1342
%L1307:
	move 4,013
	andi 4,1
	add 012,4
	move 4,013
	lsh 4,-1
	andi 4,1
	add 012,4
	jrst %L1311
%L1306:
	cain 015,7
	jrst %L1315
	caie 015,017
	jrst %L1313
%L1315:
	cail 013,0
	cail 013,2
	jrst %L1342
	jrst %L1311
%L1313:
	jumpn 013,%L1342
%L1311:
	move 010,2
	subi 010,1
	move 1,014
	pushj 17,children
	move 011,1
	jumpe 1,%L1349
%L1331:
	subi 011,1
	jumpe 010,%L1342
	move 4,0777777(017)
	add 4,010
	ldb 2,[POINT 10,(4),30]
	jumpe 2,%L1342
	camle 2,010
	jrst %L1342
	sub 010,2
	move 1,0777775(017)
	add 1,010
	movei 3,0
	cain 015,016
	jrst %L1330
	caie 015,017
	jrst %L1329
	cain 011,1
%L1330:
	movei 3,1
%L1329:
	move 6,0777764(017)
	movem 6,(017)
	move 4,016
	pushj 17,check
	seto 2,
	jumpn 1,%L1298
	jumpn 011,%L1331
%L1349:
	move 3,014
	lsh 3,-017
	andi 3,037
	move 4,0777776(017)
	sub 4,(016)
	addi 4,1
	seto 2,
	came 3,4
	jrst %L1298
	move 011,0777775(017)
	movei 014,0
	caml 014,012
	jrst %L1351
%L1345:
	jumpe 010,%L1342
	move 7,0777764(017)
	skipn (7)
	jrst %L1342
	move 6,0777764(017)
	sos (6)
	hrrz 4,(011)
	cail 4,0
	cail 4,0101
	jrst %L1342
	move 3,(011)
	ldb 4,[POINT 4,3,17]
	caie 4,1
	jrst %L1342
	lsh 3,-027
	cail 3,0
	cail 3,020
	jrst %L1342
	caie 015,1
	jrst %L1341
	trnn 013,010
	jrst %L1341
	move 4,013
	ash 4,-4
	came 014,4
	jrst %L1341
	move 4,(011)
	and 4,[020000000]
	jumpn 4,%L1342
	jumpe 3,%L1341
%L1342:
	seto 2,
	jrst %L1298
%L1341:
	move 1,011
	pushj 17,dsh_record_words
	camle 1,010
	jrst %L1342
	sub 010,1
	add 011,1
	addi 014,1
	camge 014,012
	jrst %L1345
%L1351:
	skipe 010
	tdza 4,4
	movei 4,1
	move 2,4
	subi 2,1
%L1298:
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
	jumpe 1,%L1357
	jumpe 2,%L1357
	cail 2,0
	cail 2,01021
	trna
	jrst %L1356
%L1357:
	seto 1,
	jrst %L1355
%L1356:
	movei 4,0777776(017)
	movem 4,(017)
	movei 3,0
	movei 4,0777777(017)
	pushj 17,check
%L1355:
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
	jrst %L1368
%L1366:
	move 1,010
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,011
	pushj 17,ir60_run_records
	skipe 0136(011)
	jrst %L1360
	move 1,010
	movei 2,1
	pushj 17,pf62_child
	move 010,1
	move 4,(1)
	andi 4,037
	cain 4,2
	jrst %L1366
%L1368:
	ldb 4,[POINT 5,(010),20]
	movem 4,dsh_nodes_active
	move 1,011
	move 2,010
	pushj 17,dsh_exec_node
	setzm dsh_nodes_active
%L1360:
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
	jumpe 3,%L1380
%L1378:
	jumpe 013,%L1373
	move 1,012
	move 2,011
	move 3,010
	pushj 17,dsys_write_words
	jrst %L1374
%L1373:
	move 1,012
	move 2,011
	move 3,010
	pushj 17,dsys_read_words
%L1374:
	jumple 1,%L1376
	move 3,1
	tlc 3,0400000
	move 4,010
	tlc 4,0400000
	camg 3,4
	jrst %L1375
%L1376:
	seto 1,
	jrst %L1369
%L1375:
	add 011,1
	sub 010,1
	jumpn 010,%L1378
%L1380:
	movei 1,0
%L1369:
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
	jumpn 1,%L1383
	movei 4,0777777(017)
	skipn 010,(4)
	jrst %L1383
	cail 010,0
	cail 010,01021
	trna
	jrst %L1382
%L1383:
	movei 1,2
	jrst %L1381
%L1382:
	move 1,010
	pushj 17,dsh_heap_alloc
	move 011,1
	movei 1,2
	jumpe 011,%L1381
	movei 1,0
	move 2,011
	move 3,010
	movei 4,0
	pushj 17,ir59_transfer
	jumpn 1,%L1387
	movei 2,(017)
	movei 3,1
	pushj 17,dsys_read_words
	jumpn 1,%L1387
	move 1,011
	move 2,010
	pushj 17,pf62_validate
	jumpn 1,%L1387
	add 010,011
	subi 010,1
	move 1,012
	move 2,010
	pushj 17,ir60_run_records
	move 013,1
%L1387:
	move 1,011
	pushj 17,dsh_heap_free
	move 1,013
%L1381:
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
	jrst %L1396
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
	jumpe 011,%L1401
	move 1,013
	pushj 17,dsys_close
	move 4,011
	jrst %L1396
%L1401:
	move 1,013
	movei 2,0777777(017)
	movei 3,1
	movei 4,1
	pushj 17,ir59_transfer
	move 011,1
	jumpn 1,%L1404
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
%L1404:
	move 1,013
	pushj 17,dsys_close
	jumpe 011,%L1409
	move 1,014
	move 2,(015)
	move 3,2
	movei 4,1
	pushj 17,dsh_cancel_group
	movei 4,2
	jrst %L1396
%L1409:
	movem 016,(017)
	move 1,014
	move 2,(015)
	move 3,2
	movei 4,1
	pushj 17,dsh_publish_background
	move 4,1
%L1396:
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
	jumpn 1,%L1414
	movei 010,0777765(017)
	skipe 2,(010)
	jrst %L1413
%L1414:
	movei 1,0176
	jrst %L1412
%L1413:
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
	jrst %L1468
%L1442:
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
	jrst %L1431
	pushj 17,dsys_pipe
	camn 1,[-1]
	jrst %L1470
	hlrz 016,1
	hrrz 014,1
%L1431:
	move 3,0777770(017)
	caige 3,0
	movei 3,0
	move 6,014
	jumpge 014,%L1434
	movei 6,1
%L1434:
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
	jumpn 1,%L1433
	skipge (010)
	jrst %L1470
	skipge 0777770(017)
	jrst %L1438
	move 1,0777770(017)
	pushj 17,dsys_close
%L1438:
	jumpl 014,%L1439
	move 1,014
	pushj 17,dsys_close
%L1439:
	movem 016,0777770(017)
	jumpn 013,%L1440
	move 015,(010)
	skipe 0777767(017)
	jrst %L1440
	skipn 0135(011)
	jrst %L1440
	skipn 0134(011)
	jrst %L1440
	move 1,011
	move 2,015
	movei 3,7
	pushj 17,dsh_tty_give
%L1440:
	movei 4,0777766(017)
	move 4,(4)
	movem 4,0777771(017)
	move 013,0777773(017)
	move 6,0777774(017)
	camge 013,(6)
	jrst %L1442
%L1468:
	skipn 0777767(017)
	jrst %L1443
	move 7,0777772(017)
	movem 7,(017)
	move 1,011
	move 2,015
	move 3,0777771(017)
	movei 4,0777765(017)
	move 4,(4)
	pushj 17,dsh_publish_background
	jrst %L1412
%L1443:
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
	jrst %L1446
	movei 013,0
	move 4,011
	addi 4,0110
%L1460:
	move 010,(4)
	addi 4,1
	jumpe 010,%L1449
	move 7,(010)
	came 7,015
	jrst %L1449
	move 1,010
	addi 1,4
	move 2,0777772(017)
	pushj 17,dsh_s6_copy
	skipn 0135(011)
	jrst %L1446
	skipn 0134(011)
	jrst %L1446
	pushj 17,dsh_tty_mode
	move 2,1
	cain 1,017
	jrst %L1446
	move 1,010
	pushj 17,dsh_job_set_tty
	jrst %L1446
%L1449:
	addi 013,1
	caig 013,3
	jrst %L1460
%L1446:
	skipn 0135(011)
	jrst %L1466
	jrst %L1472
%L1470:
	movei 012,2
%L1433:
	skipge 0777770(017)
	jrst %L1462
	move 1,0777770(017)
	pushj 17,dsys_close
%L1462:
	jumpl 016,%L1463
	move 1,016
	pushj 17,dsys_close
%L1463:
	jumpl 014,%L1464
	move 1,014
	pushj 17,dsys_close
%L1464:
	jumpe 015,%L1465
	move 1,011
	move 2,015
	move 3,0777771(017)
	move 4,013
	pushj 17,dsh_cancel_group
%L1465:
	skipe 0777767(017)
	jrst %L1466
	skipn 0135(011)
	jrst %L1466
	skipn 0134(011)
	jrst %L1466
%L1472:
	move 1,011
	pushj 17,dsh_tty_take
%L1466:
	move 1,012
%L1412:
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
%L1474:
	move 1,011
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,010
	pushj 17,dsh_exec_node
	jumpn 013,%L1482
	jumpn 1,%L1473
	jrst %L1477
%L1482:
	jumpe 1,%L1473
%L1477:
	move 1,011
	movei 2,1
	pushj 17,pf62_child
	move 2,1
	move 1,010
	pushj 17,dsh_exec_node
	move 012,1
	skipe 0136(010)
	jrst %L1473
	skipn 0140(010)
	jrst %L1474
%L1473:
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
	jrst %L1483
%L1507:
	movei 013,0777751(017)
	move 1,012
	move 2,010
	move 3,013
	movei 4,0
	pushj 17,dsh_expand_record
	jumpn 1,%L1491
	move 1,012
	move 2,015
	move 3,013
	movei 4,0
	pushj 17,dsh_var_set
	jumpe 1,%L1490
%L1491:
	movei 1,2
	jrst %L1483
%L1490:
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
	jrst %L1483
	skipe 0140(012)
	jrst %L1483
	addi 014,1
	ldb 4,[POINT 5,(011),15]
	move 3,014
	tlc 3,0400000
	tlc 4,0400000
	camge 3,4
	jrst %L1507
%L1483:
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
	jrst %L1548
	move 1,2
	movei 2,0
	pushj 17,ir58_arg
	move 2,1
	movei 016,0777746(017)
	move 1,014
	move 3,016
	movei 4,0
	pushj 17,dsh_expand_record
	jumpe 1,%L1511
%L1548:
	seto 1,
	jrst %L1510
%L1549:
	move 1,010
	movei 2,0
	pushj 17,pf62_child
	movem 1,(015)
	jrst %L1550
%L1511:
	move 1,010
	movei 2,0
	pushj 17,pf62_child
	move 010,1
	jumpe 1,%L1544
%L1542:
	move 4,(010)
	andi 4,037
	caie 4,017
	jrst %L1548
	ldb 4,[POINT 10,(010),30]
	aos 011,010
	sub 011,4
	subi 010,1
	movei 012,0
	ldb 4,[POINT 5,(010),15]
	caml 012,4
	jrst %L1546
%L1541:
	movei 013,0777762(017)
	move 1,014
	move 2,011
	move 3,013
	movei 4,0777776(017)
	pushj 17,dsh_expand_record
	jumpn 1,%L1548
	move 6,0777762(017)
	movem 6,(017)
	move 1,016
	move 2,013
	movei 3,0777776(017)
	movei 4,0
	pushj 17,dsh_wild_match
	jumpn 1,%L1549
	move 1,011
	pushj 17,dsh_record_words
	add 011,1
	addi 012,1
	ldb 4,[POINT 5,(010),15]
	camge 012,4
	jrst %L1541
%L1546:
	move 1,010
	movei 2,1
	pushj 17,pf62_child
	move 010,1
	jumpn 1,%L1542
%L1544:
	setzm (015)
%L1550:
	movei 1,0
%L1510:
	move 016,0777737(017)
	movei 0,010
	hrli 0,0777740(017)
	blt 0,015
	sub 017,[042,,042]
	popj 17,

dsh_exec_node:
	add 017,[7,,7]
	movem 010,0777772(017)
	movem 011,0777773(017)
	move 011,1
	movem 2,0777774(017)
%L1552:
	movei 3,2
	skipn 2,0777774(017)
	jrst %L1558
	move 010,(2)
	andi 010,037
	jumpl 010,%L1591
	caile 010,020
	jrst %L1591
	jrst @%L1592(010)
%L1592:
	.word	.1557
	.word	.1559
	.word	.1563
	.word	.1563
	.word	.1563
	.word	.1582
	.word	.1572
	.word	.1563
	.word	.1573
	.word	.1575
	.word	.1575
	.word	.1583
	.word	.1590
	.word	.1589
	.word	.1576
	.word	.1591
	.word	.1581
%L1557:
	movei 3,0
	jrst %L1558
%L1559:
	setzm (017)
	setzm 0777777(017)
	setzm 0777776(017)
	setzm 0777775(017)
	move 1,011
	movei 3,0
	movei 4,1
	pushj 17,dsh_exec_simple_node
	jrst %L1593
%L1563:
	move 1,0777774(017)
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,011
	pushj 17,dsh_exec_node
	move 3,1
	skipe 0136(011)
	jrst %L1558
	skipe 0140(011)
	jrst %L1558
	cain 010,3
	jumpn 1,%L1558
	cain 010,4
	jumpe 3,%L1558
	caie 010,7
	jrst %L1569
	jumpe 3,%L1569
	move 1,0777774(017)
	movei 2,2
	pushj 17,pf62_child
	movem 1,0777774(017)
	movei 3,0
	jumpe 1,%L1558
	jrst %L1552
%L1569:
	move 1,0777774(017)
	movei 2,1
	pushj 17,pf62_child
	movem 1,0777774(017)
	jrst %L1552
%L1572:
	move 1,0777774(017)
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,011
	pushj 17,dsh_exec_node
	skipe 1
	tdza 3,3
	movei 3,1
	jrst %L1558
%L1573:
	move 1,011
	move 2,0777774(017)
	pushj 17,dsh_exec_for
	jrst %L1593
%L1575:
	movei 6,012
	came 010,6
	tdza 3,3
	movei 3,1
	move 1,011
	move 2,0777774(017)
	pushj 17,dsh_exec_loop
	jrst %L1593
%L1576:
	move 1,011
	move 2,0777774(017)
	movei 3,0777774(017)
	pushj 17,dsh_case_select
	movei 3,2
	jumpn 1,%L1558
	movei 3,0
	movei 4,0777774(017)
	skipn (4)
	jrst %L1558
	jrst %L1552
%L1581:
	movei 010,0777774(017)
	move 1,(010)
	movei 2,0
	pushj 17,pf62_child
	movem 1,(010)
	jrst %L1552
%L1582:
	move 1,011
	movei 4,0777774(017)
	move 2,(4)
	movei 3,0
	jrst %L1594
%L1583:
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
	jrst %L1585
	caie 4,1
	jrst %L1584
%L1585:
	move 1,011
	move 2,3
	movei 3,1
%L1594:
	pushj 17,dsh_exec_pipeline
	jrst %L1593
%L1584:
	caie 4,020
	jrst %L1590
	move 1,011
	pushj 17,dsh_exec_background_group
	jrst %L1593
%L1589:
	move 1,011
	movei 4,0777774(017)
	move 2,(4)
	pushj 17,dsh_define_function
%L1593:
	move 3,1
	jrst %L1558
%L1590:
	movei 3,0176
	jrst %L1558
%L1591:
	movei 3,2
%L1558:
	movem 3,0132(011)
	move 1,3
	move 010,0777772(017)
	move 011,0777773(017)
	sub 017,[7,,7]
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
	jrst %L1607
%L1605:
	move 1,011
	pushj 17,dsh_record_kw
	move 012,1
	move 1,011
	pushj 17,dsh_record_words
	add 011,1
	cail 012,1
	cail 012,010
	jrst %L1601
	aoja 010,%L1598
%L1601:
	cail 012,010
	cail 012,014
	jrst %L1598
	hrroi 1,0777772
	sojl 010,%L1595	; decrement_and_branch_until_zero
%L1598:
	addi 013,1
	camge 013,014
	jrst %L1605
%L1607:
	movem 010,3(015)
	movei 1,0
%L1595:
	movei 0,010
	hrli 0,0777773(017)
	blt 0,015
	sub 017,[6,,6]
	popj 17,

	.globl	dsh_script_init
dsh_script_init:
	push 017,010
	move 010,1
	jumpe 1,%L1608
	move 1,(1)
	pushj 17,dsh_heap_free
	setzm (010)
	setzm 1(010)
	setzm 2(010)
	setzm 3(010)
%L1608:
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
	jrst %L1613
	hrroi 1,0777773
	caile 013,037
	jrst %L1612
	addi 013,1
%L1613:
	movei 2,040
	sub 2,013
	setzm (017)
	movei 6,0777770(017)
	movem 6,0777775(017)
	movem 6,0777777(017)
	move 1,0777774(017)
	movei 3,0777771(017)
	movei 4,0
	pushj 17,@dsh_parser_entries_v110
	move 012,1
	jumpn 1,%L1618
	movei 6,0777771(017)
	movem 6,0777776(017)
	skipe (6)
	jrst %L1617
%L1618:
	move 1,012
	jrst %L1612
%L1617:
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
	jumpn 1,%L1620
	move 1,015
	pushj 17,dsh_heap_alloc
	move 010,1
	hrroi 1,0777773
	jumpe 010,%L1612
	caml 012,011
	jrst %L1620
	move 2,010
	move 3,016
	move 4,011
%L1628:
	move 6,(3)
	movem 6,(2)
	addi 3,1
	addi 2,1
	sojn 4,%L1628	; decrement_and_branch_until_zero
%L1620:
	jumpe 013,%L1629
	move 4,010
	add 4,011
	movsi 6,2
	movem 6,(4)
	addi 011,1
%L1629:
	add 011,010
	movem 011,(017)
	movei 011,0777772(017)
	movem 011,0777777(017)
	move 1,0777774(017)
	move 6,0777776(017)
	move 2,(6)
	movei 3,0777773(017)
	movei 4,0
	pushj 17,@dsh_parser_entries_v110
	move 012,1
	jumpn 1,%L1635
	movei 4,0777773(017)
	move 4,(4)
	move 6,0777776(017)
	came 4,(6)
	jrst %L1635
	move 011,(011)
	move 6,0777775(017)
	camn 011,(6)
	jrst %L1634
%L1635:
	camn 010,016
	jrst %L1636
	move 1,010
	pushj 17,dsh_heap_free
	jrst %L1637
%L1636:
	move 1,010
	move 2,1(014)
	pushj 17,dsh_heap_trim
%L1637:
	skipe 1,012
	jrst %L1612
	seto 1,
	jrst %L1612
%L1634:
	camn 010,016
	jrst %L1639
	move 1,016
	pushj 17,dsh_heap_free
%L1639:
	movem 010,(014)
	move 6,0777776(017)
	add 013,(6)
	movem 013,2(014)
	movem 015,1(014)
	movei 1,0
%L1612:
	move 016,0777761(017)
	movei 0,010
	hrli 0,0777762(017)
	blt 0,015
	sub 017,[020,,020]
	popj 17,

dsh_script_execute:
	add 017,[023,,023]
	movem 016,0777756(017)
	movei 0,0777757(017)
	hrli 0,010
	blt 0,0777764(017)
	movem 1,0777770(017)
	move 012,2
	movem 3,0777771(017)
	skipe 4,2(2)
	jrst %L1643
	move 1,2
	pushj 17,dsh_script_init
	move 6,0777771(017)
	setzb 1,(6)
	jrst %L1642
%L1643:
	move 014,dsh_nodes_active
	hrroi 1,0777773
	caile 014,017
	jrst %L1642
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
	jumpe 1,%L1647
	skipn 4,1(012)
	jrst %L1672
	move 3,010
	add 3,011
	add 3,4
	add 4,011
	move 2,011
%L1653:
	subi 3,1
	subi 4,1
	move 6,(4)
	movem 6,(3)
	came 4,2
	jrst %L1653
%L1672:
	move 015,011
	add 015,010
	setzm (012)
	jrst %L1655
%L1647:
	move 1,013
	pushj 17,dsh_heap_alloc
	move 011,1
	hrroi 1,0777773
	jumpe 011,%L1642
%L1655:
	movem 010,(017)
	movei 016,0777765(017)
	movem 016,0777777(017)
	movei 010,0777766(017)
	movem 010,0777776(017)
	setzm 0777775(017)
	movei 4,0777767(017)
	movem 4,0777774(017)
	setzm 0777773(017)
	movei 6,dsh_transient_v43
	movem 6,0777772(017)
	move 1,015
	move 2,2(012)
	move 3,011
	move 4,013
	pushj 17,@dsh_parser_entries_v110+1
	move 013,1
	move 1,012
	pushj 17,dsh_script_init
	jumpn 013,%L1664
	move 6,014
	add 6,(010)
	movem 6,dsh_nodes_active
	move 010,dsh_script_workspace
	movem 012,dsh_script_workspace
	move 2,011
	add 2,(016)
	move 1,0777770(017)
	pushj 17,dsh_exec_node
	move 6,0777771(017)
	movem 1,(6)
	movem 010,dsh_script_workspace
	movem 014,dsh_nodes_active
	movem 011,(012)
	jrst %L1670
%L1664:
	move 1,011
	pushj 17,dsh_heap_free
%L1670:
	move 1,013
%L1642:
	move 016,0777756(017)
	movei 0,010
	hrli 0,0777757(017)
	blt 0,015
	sub 017,[023,,023]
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
	jumpe 1,%L1675
	jumpe 010,%L1675
	jumpe 3,%L1675
	jumpe 4,%L1675
	jumpn 015,%L1674
%L1675:
	seto 4,
	jrst %L1673
%L1674:
	setzm (015)
	move 6,0132(1)
	movem 6,(4)
	move 011,2(010)
	move 014,1(010)
	move 1,010
	pushj 17,dsh_script_append
	move 4,1
	jumpn 1,%L1673
	came 011,2(010)
	jrst %L1677
	skipe 4,3(010)
	movei 4,1
	movem 4,(015)
	jrst %L1683
%L1677:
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
	jumpn 1,%L1673
	skipn 3(010)
	jrst %L1682
	movei 6,1
	movem 6,(015)
%L1683:
	movei 4,0
	jrst %L1673
%L1682:
	move 1,013
	move 2,010
	move 3,012
	pushj 17,dsh_script_execute
	move 4,1
%L1673:
	move 1,4
	movei 0,010
	hrli 0,0777773(017)
	blt 0,015
	sub 017,[6,,6]
	popj 17,

	.globl	dsh_script_finish
dsh_script_finish:
	jumpe 1,%L1686
	jumpe 2,%L1686
	jumpn 3,%L1685
%L1686:
	seto 4,
	jrst %L1684
%L1685:
	hrroi 4,0777772
	skipn 3(2)
	jrst dsh_script_execute
%L1684:
	move 1,4
	popj 17,

%LLC10:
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
	jumpn 1,%L1689
	move 1,012
	move 2,011
	movei 3,(017)
	pushj 17,dsh_script_execute
	move 010,1
%L1689:
	move 1,011
	pushj 17,dsh_script_init
	jumpn 010,%L1692
	movei 4,(017)
	move 1,(4)
	jrst %L1688
%L1692:
	movei 1,2
	move 2,[POINT 9,%LLC10,8]
	pushj 17,u_puts
	movei 1,2
	pushj 17,u_crlf
	movei 1,2
%L1688:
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
