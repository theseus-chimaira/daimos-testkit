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
dsh_builtin_id:
	move 5,(1)
	caie 5,7
	jrst %L125
	move 6,1(1)
	came 6,[-0122136232637]
	jrst %L139
	move 4,2(1)
	lsh 4,-036
	movei 1,020
	cain 4,063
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
	lsh 3,0(4)
	movei 6,0
	jumpe 2,%L139
%L135:
	move 1,6
	camn 3,names%0(6)
	jrst %L124
	addi 6,1
	cail 6,0
	cail 6,020
	trna
	jrst %L135
%L139:
	seto 1,
%L124:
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
	caile 010,020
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
	jumpl 1,%L477
	cail 1,0
	cail 1,061
	trna
	jrst %L482
	pushj 17,dsh_heap_alloc
	move 011,1
	movei 4,2
	jumpe 1,%L477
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
	jrst %L482
	move 1,011
	pushj 17,dsh_heap_free
	movei 4,2
	jrst %L477
%L482:
	move 1,011
	pushj 17,dsys_run
	move 010,1
	camn 011,[dsh_transient_v43]
	jrst %L486
	move 1,011
	pushj 17,dsh_heap_free
%L486:
	jumpge 010,%L490
	move 1,012
	movei 2,dsh_transient_v43
	movei 3,022
	pushj 17,dsh_s6_pack
	jumpn 1,%L491
	movei 1,dsh_transient_v43
	movei 2,0777764(017)
	pushj 17,dsys_stat
	movei 4,0176
	jumpe 1,%L477
%L491:
	movei 4,0177
	jrst %L477
%L490:
	skipn 0777747(017)
	jrst %L499
	move 6,0777747(017)
	movem 010,(6)
%L499:
	movei 4,0
%L477:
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
	jumpn 1,%L500
	skipn (010)
	jrst %L502
	move 2,(010)
	subi 2,1
	move 1,010
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L502
	move 1,010
	movei 2,057
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L500
%L502:
	move 1,010
	move 2,0777776(017)
	pushj 17,dsh_s6_append_s6
	move 4,1
%L500:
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
	jrst %L520
%L518:
	camn 010,(011)
	jrst %L512
	move 1,011
	move 2,010
	pushj 17,dsh_s6_get
	caie 1,072
	jrst %L510
%L512:
	movei 013,0777760(017)
	move 6,0777747(017)
	movem 6,(017)
	move 1,013
	move 2,011
	move 3,012
	move 4,010
	pushj 17,dsh_make_path
	movei 4,2
	jumpn 1,%L507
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
	jrst %L507
	move 012,010
	addi 012,1
%L510:
	addi 010,1
	camg 010,(011)
	jrst %L518
%L520:
	movei 4,0177
%L507:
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
	jrst %L531
%L527:
	move 1,011
	move 2,010
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L532
	addi 010,1
	camge 010,(011)
	jrst %L527
%L531:
	move 1,012
	pushj 17,dsh_path_value
	move 2,1
	movei 1,0177
	jumpe 2,%L521
	jrst %L529
%L532:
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
	jrst %L521
%L529:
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
%L521:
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
	jrst %L533
	movei 1,014
	move 2,011
	pop 017,011
	pop 017,010
	jrst dsys_procctl
%L533:
	pop 017,011
	pop 017,010
	popj 17,

dsh_tty_take:
	push 017,010
	move 010,1
	skipn 0134(1)
	jrst %L536
	movei 1,014
	move 2,0133(010)
	pushj 17,dsys_procctl
%L536:
	skipn 0135(010)
	jrst %L535
	movei 1,027
	movei 2,0
	pop 017,010
	jrst dsys_procctl
%L535:
	pop 017,010
	popj 17,

dsh_tty_mode:
	movei 1,026
	movei 2,0
	pushj 17,dsys_procctl
	move 4,1
	andi 4,7
	jumpge 1,%L540
	movei 4,017
%L540:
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
	jumpn 1,%L541
	skipn 0135(012)
	jrst %L544
	move 1,012
	move 2,(011)
	movei 3,7
	pushj 17,dsh_tty_give
%L544:
	move 1,(011)
	movei 2,0777773(017)
	movei 3,0
	pushj 17,dsys_wait
	move 010,1
	movei 013,017
	came 1,(011)
	jrst %L546
	skipn 0134(012)
	jrst %L546
	pushj 17,dsh_tty_mode
	move 013,1
%L546:
	skipn 0135(012)
	jrst %L547
	move 1,012
	pushj 17,dsh_tty_take
%L547:
	movei 1,2
	came 010,(011)
	jrst %L541
	movei 1,0777773(017)
	ldb 011,[POINT 2,(1),17]
	caie 011,1
	jrst %L549
	hrrz 1,(1)
	jrst %L541
%L549:
	caie 011,2
	jrst %L550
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
	jrst %L541
%L550:
	movei 1,2
%L541:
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
	jrst %L563
%L562:
	caml 010,0777767(017)
	jrst %L556
	move 1,(017)
	move 2,010
	pushj 17,dsh_s6_get
	move 011,1
	caie 1,052
	jrst %L557
	move 1,014
	move 2,010
	pushj 17,dsh_mask_test
	jumpn 1,%L557
	move 016,010
	addi 010,1
	move 015,012
	jrst %L553
%L557:
	caie 011,077
	jrst %L560
	move 1,014
	move 2,010
	pushj 17,dsh_mask_test
	jumpe 1,%L559
%L560:
	move 1,013
	move 2,012
	pushj 17,dsh_s6_get
	came 011,1
	jrst %L556
%L559:
	addi 010,1
	aoja 012,%L553
%L556:
	movei 1,0
	jumpl 016,%L552
	move 010,016
	addi 010,1
	aos 012,015
%L553:
	camge 012,(013)
	jrst %L562
	jrst %L563
%L567:
	addi 010,1
%L563:
	caml 010,0777767(017)
	jrst %L564
	move 1,(017)
	move 2,010
	pushj 17,dsh_s6_get
	caie 1,052
	jrst %L564
	move 1,014
	move 2,010
	pushj 17,dsh_mask_test
	jumpe 1,%L567
%L564:
	came 010,0777767(017)
	tdza 1,1
	movei 1,1
%L552:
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
	jrst %L573
	move 011,4(2)
	move 6,(011)
	caie 6,5
	jrst %L576
	move 4,1(011)
	lsh 4,-6
	camn 4,[04154514163]
	jrst %L573
%L576:
	move 1,012
	move 2,011
	pushj 17,dsh_alias_find
	move 010,1
	movei 3,0
	cain 1,010
	jrst %L573
	add 012,1
	move 1,0100(012)
	pushj 17,dsh_alias_value
	move 011,1
	move 1,013
	movei 2,0
	pushj 17,dsh_argv_erase
	setzb 012,010
	caml 010,(011)
	jrst %L605
%L602:
	movei 014,0777765(017)
	move 1,014
	pushj 17,dsh_s6_clear
	caml 012,(011)
	jrst %L589
%L595:
	move 2,012
	addi 012,1
	move 1,011
	pushj 17,dsh_record_get
	move 2,1
	cain 1,040
	jrst %L589
	move 1,014
	pushj 17,dsh_s6_append
	seto 3,
	jumpn 1,%L573
	camge 012,(011)
	jrst %L595
%L589:
	skipn 0777765(017)
	jrst %L583
	move 1,013
	move 2,010
	movei 3,0777765(017)
	pushj 17,dsh_argv_insert
	seto 3,
	jumpn 1,%L573
	addi 010,1
%L583:
	camge 012,(011)
	jrst %L602
%L605:
	skipn 1,010
	seto 1,
	move 3,1
%L573:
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
	jrst %L618
%L616:
	move 1,010
	move 2,011
	pushj 17,dsh_record_get
	cain 1,052
	jrst %L615
	caie 1,077
	jrst %L612
%L615:
	move 1,012
	move 2,011
	pushj 17,dsh_mask_test
	movei 4,1
	jumpe 1,%L609
%L612:
	addi 011,1
	hrrz 4,(010)
	move 3,011
	tlc 3,0400000
	tlc 4,0400000
	camge 3,4
	jrst %L616
%L618:
	movei 4,0
%L609:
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
	jrst %L620
	movei 4,(010)
	hrl 4,2
	blt 4,013(010)
%L620:
	skipn 4,(1)
	jrst %L622
	caie 4,1
	jrst %L623
	movei 2,0
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L622
%L623:
	move 1,010
	movei 2,057
	pushj 17,dsh_s6_append
	jumpn 1,%L624
%L622:
	move 1,010
	move 2,011
	pop 017,011
	pop 017,010
	jrst dsh_s6_append_s6
%L624:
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
%L647:
	jrst %L648
%L652:
	addi 011,1
%L648:
	caml 011,(012)
	jrst %L697
	move 1,012
	move 2,011
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L652
	camge 011,(012)
	jrst %L653
%L697:
	skipn 0777751(017)
	jrst %L654
	move 1,013
	movei 2,dsh_transient_v43
	movei 3,022
	pushj 17,dsh_s6_pack
	jumpn 1,%L701
	movei 1,dsh_transient_v43
	movei 2,dsh_transient_v43+022
	pushj 17,dsys_stat
	jumpn 1,%L701
%L654:
	move 1,0777750(017)
	move 2,(016)
	move 3,013
	pushj 17,dsh_argv_insert
	seto 4,
	jumpn 1,%L625
	aos (016)
	jrst %L701
%L653:
	move 014,011
	movei 010,0
	caml 011,(012)
	jrst %L659
%L664:
	move 1,012
	move 2,011
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L659
	cain 1,052
	jrst %L663
	caie 1,077
	jrst %L662
%L663:
	move 1,015
	move 2,011
	pushj 17,dsh_mask_test
	jumpn 1,%L662
	movei 010,1
%L662:
	addi 011,1
	camge 011,(012)
	jrst %L664
%L659:
	jumpn 010,%L665
	skipn 4,0777762(017)
	jrst %L666
	caie 4,1
	jrst %L667
	movei 1,0777762(017)
	movei 2,0
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L666
%L667:
	movei 1,0777762(017)
	movei 2,057
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L625
%L666:
	move 010,014
	caml 014,011
	jrst %L648
%L677:
	move 1,012
	move 2,010
	pushj 17,dsh_s6_get
	move 2,1
	movei 1,0777762(017)
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L625
	addi 010,1
	camge 010,011
	jrst %L677
	jrst %L648
%L665:
	skipe (013)
	jrst %L678
	movei 6,1
	movem 6,dsh_transient_v43
	movsi 6,0160000
	movem 6,dsh_transient_v43+1
	jrst %L679
%L678:
	move 1,013
	movei 2,dsh_transient_v43
	movei 3,022
	pushj 17,dsh_s6_pack
	movei 4,0
	jumpn 1,%L625
%L679:
	movei 1,dsh_transient_v43
	movei 2,0
	pushj 17,dsys_open
	move 010,1
	movei 4,0
	jumpl 1,%L625
%L682:
	move 1,010
	movei 2,dsh_transient_v43
	pushj 17,dsys_dirread
	jumple 1,%L683
	skipl 6,dsh_transient_v43
	cail 6,031
	jrst %L682
	movei 1,dsh_transient_v43+022
	movei 2,dsh_transient_v43
	pushj 17,dsh_s6_from_counted
	jumpn 1,%L682
	movem 011,(017)
	movei 1,dsh_transient_v43+022
	move 2,012
	move 3,015
	move 4,014
	pushj 17,dsh_wild_match
	jumpe 1,%L682
	movei 1,dsh_transient_v43+036
	move 2,013
	movei 3,dsh_transient_v43+022
	pushj 17,dsh_path_join
	jumpn 1,%L692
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
	jumpe 1,%L682
%L692:
	move 1,010
	pushj 17,dsys_close
	seto 4,
	jrst %L625
%L683:
	move 1,010
	pushj 17,dsys_close
%L701:
	movei 4,0
%L625:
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
	jumpe 3,%L703
	addi 014,2
%L703:
	setzm 0777771(017)
	setzb 6,0777773(017)
	caml 6,0777774(017)
	jrst %L741
%L739:
	move 6,0777773(017)
	camge 6,0777772(017)
	jrst %L708
	move 011,014
	addi 014,2
	jrst %L709
%L708:
	movei 011,0
%L709:
	move 4,012
	add 4,0777771(017)
	move 1,4(4)
	move 2,011
	pushj 17,dsh_has_wild
	jumpn 1,%L710
	aos 0777771(017)
	jrst %L706
%L710:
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
	jrst %L719
	move 1,016
	movei 2,0
	pushj 17,dsh_s6_get
	caie 1,057
	jrst %L719
	move 1,013
	movei 2,057
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L702
	movei 6,1
	movem 6,0777775(017)
%L719:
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
	jumpn 1,%L702
	move 2,(010)
	came 2,015
	jrst %L706
	move 1,012
	move 3,016
	pushj 17,dsh_argv_insert
	seto 4,
	jumpn 1,%L702
	aos (010)
%L706:
	aos 6,0777773(017)
	camge 6,0777774(017)
	jrst %L739
%L741:
	movei 4,0
%L702:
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
	jumpl 1,%L743
	movei 2,0
	pushj 17,dsys_dup2
	move 1,011
	pushj 17,dsys_close
%L743:
	jumpl 010,%L742
	move 1,010
	movei 2,1
	pushj 17,dsys_dup2
	move 1,010
	pop 017,011
	pop 017,010
	jrst dsys_close
%L742:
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
	jumpe 1,%L746
	movei 1,0
	pushj 17,dsys_dup
	movem 1,(011)
	jumpl 1,%L749
	move 1,012
	movei 2,0
	pushj 17,dsys_dup2
	jumpl 1,%L749
%L746:
	cain 013,1
	jrst %L750
	movei 1,1
	pushj 17,dsys_dup
	movem 1,(010)
	jumpl 1,%L749
	move 1,013
	movei 2,1
	pushj 17,dsys_dup2
	jumpl 1,%L749
%L750:
	movei 1,0
	jrst %L745
%L749:
	move 1,(011)
	move 2,(010)
	pushj 17,dsh_builtin_fds_restore
	setom (010)
	setom (011)
	seto 1,
%L745:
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
	jrst %L755
	move 1,2
	movei 2,dsh_transient_v43
	pushj 17,dsh_plain_record
	movei 1,dsh_transient_v43
	movei 2,0
	pushj 17,dsys_open
	move 011,1
	seto 1,
	jumpl 011,%L754
	move 1,010
	pushj 17,dsh_record_words
	add 010,1
%L755:
	trnn 013,2
	jrst %L764
	move 1,010
	movei 2,dsh_transient_v43
	pushj 17,dsh_plain_record
	movei 2,015
	trnn 013,4
	movei 2,031
	movei 1,dsh_transient_v43
	pushj 17,dsys_open
	move 012,1
	jumpge 1,%L764
	camn 011,014
	jrst %L774
	move 1,011
	pushj 17,dsys_close
%L774:
	seto 1,
	jrst %L754
%L764:
	movem 011,@0777772(017)
	movem 012,@0777771(017)
	movei 1,0
%L754:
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
	jrst %L776
	came 4,2
	pushj 17,dsys_close
%L776:
	trnn 010,2
	jrst %L775
	camn 012,011
	jrst %L775
	move 1,012
	pushj 17,dsys_close
%L775:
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
	jumpe 2,%L784
	movei 6,capture%4
	movem 6,0777772(017)
	movem 2,0777773(017)
	movei 6,3
	jrst %L785
%L784:
	movei 6,2
%L785:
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
	jrst %L824
	move 4,(2)
	lsh 4,-027
	jumpn 4,%L824
	movei 011,0777762(017)
	move 2,011
	pushj 17,dsh_plain_record
	pushj 17,dsys_pipe
	movei 3,2
	camn 1,[-1]
	jrst %L787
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
	jumpe 011,%L795
	move 1,012
	pushj 17,dsys_close
	move 3,011
	jrst %L787
%L795:
	move 1,013
	pushj 17,dsh_s6_clear
	setzb 010,011
	movei 014,0777737(017)
	move 1,014
	move 2,012
	pushj 17,u_text_open_fd
	jrst %L798
%L817:
	jumpn 010,%L798
	jumpe 011,%L807
%L811:
	move 1,013
	movei 2,040
	pushj 17,dsh_s6_append
	jumpe 1,%L810
	movei 010,1
%L810:
	soje 011,%L807	; decrement_and_branch_until_zero
	jumpe 010,%L811
	jrst %L812
%L807:
	jumpn 010,%L812
	move 1,013
	move 2,012
	pushj 17,dsh_s6_append_record
	jumpe 1,%L812
	movei 010,1
%L812:
	addi 011,1
%L798:
	movei 012,0777762(017)
	move 1,014
	move 2,012
	movei 3,014
	pushj 17,u_text_gets6
	jumpge 1,%L817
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
	jrst %L824
	jumpn 010,%L824
	movei 3,0777777(017)
	ldb 4,[POINT 2,(3),17]
	caie 4,1
	jrst %L824
	hrrz 4,(3)
	movei 3,0
	jumpe 4,%L787
%L824:
	movei 3,2
%L787:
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
	jrst %L826
	movei 011,0
	caml 011,013
	jrst %L864
%L857:
	trnn 012,010
	jrst %L833
	move 4,012
	lsh 4,-010
	andi 4,037
	came 011,4
	jrst %L833
	move 1,015
	move 2,010
	movei 3,0777765(017)
	pushj 17,dsh_capture_subst
	jumpn 1,%L866
	movei 1,0777705(017)
	move 4,011
	lsh 4,1
	add 1,4
	pushj 17,dsh_mask_clear
	jrst %L841
%L833:
	movei 4,0777705(017)
	move 3,011
	lsh 3,1
	add 4,3
	move 1,015
	move 2,010
	movei 3,0777765(017)
	pushj 17,dsh_expand_record
	jumpn 1,%L866
%L841:
	move 1,010
	pushj 17,dsh_record_words
	add 010,1
	move 1,014
	move 2,3(014)
	movei 3,0777765(017)
	pushj 17,dsh_argv_insert
	seto 4,
	jumpn 1,%L826
	addi 011,1
	camge 011,013
	jrst %L857
%L864:
	movem 010,(016)
	move 1,015
	move 2,014
	pushj 17,dsh_alias_expand
	move 011,1
	seto 4,
	jumpl 1,%L826
	jrst %L858
%L866:
	seto 4,
	jrst %L826
%L858:
	move 1,014
	movei 2,0777705(017)
	move 3,011
	pushj 17,dsh_glob_argv
	move 4,1
%L826:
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
	move 014,0777736(017)
	jumpn 4,%L869
	movei 1,0176
	jumpn 014,%L887
	movei 1,0
	jrst %L887
%L869:
	movei 010,0777752(017)
	move 1,010
	move 6,0777741(017)
	move 2,(6)
	pushj 17,dsh_s6_from_counted
	movei 4,2
	jumpn 1,%L868
	move 1,010
	pushj 17,dsh_builtin_id
	move 011,1
	came 1,[-1]
	jrst %L877
	move 1,010
	pushj 17,dsh_find_function
	move 2,1
	jumpe 1,%L881
	skipn (1)
	jrst %L881
	movei 4,0176
	jumpn 014,%L868
	move 1,013
	move 3,012
	move 4,0777741(017)
	pushj 17,dsh_exec_function
	jrst %L887
%L881:
	caie 012,1
	jrst %L877
	move 1,010
	pushj 17,dsh_find_equal
	move 3,1
	jumple 1,%L877
	jumpn 014,%L886
	move 1,013
	move 2,010
	movei 4,0
	pushj 17,dsh_assign_pair
	jrst %L887
%L886:
	movei 1,0176
%L887:
	move 4,1
	jrst %L868
%L877:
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
	jumpn 1,%L868
	jumpe 014,%L893
	movei 010,0176
	came 011,[-1]
	jrst %L898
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
	movei 4,0777752(017)
	pushj 17,dsh_launch_external
	jrst %L917
%L893:
	move 1,(015)
	move 2,(016)
	movei 3,0777770(017)
	movei 4,0777771(017)
	pushj 17,dsh_builtin_fds
	movei 010,2
	jumpn 1,%L902
	seto 010,
	camn 011,[-1]
	jrst %L904
	cail 011,010
	cail 011,012
	jrst %L905
	move 1,013
	move 2,012
	move 3,0777741(017)
	pushj 17,dsh_builtin_source
	jrst %L916
%L905:
	move 1,013
	move 2,012
	move 3,0777741(017)
	move 4,011
	pushj 17,dsh_builtin_counted
%L916:
	move 010,1
%L904:
	movei 4,0777770(017)
	move 1,(4)
	movei 4,0777771(017)
	move 2,(4)
	pushj 17,dsh_builtin_fds_restore
%L902:
	jumpge 010,%L898
	move 015,(015)
	movem 015,(017)
	move 016,(016)
	movem 016,0777777(017)
	move 1,013
	move 2,012
	move 3,0777741(017)
	movei 4,0777752(017)
	pushj 17,dsh_run_external
%L917:
	move 010,1
%L898:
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
	jrst %L910
	movei 1,2
	move 2,[POINT 9,%LLC0,8]
	pushj 17,u_puts
	movei 1,2
	movei 2,0777752(017)
	pushj 17,dsh_s6_put
	movei 1,2
	pushj 17,u_crlf
%L910:
	move 4,010
%L868:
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
	jumpn 1,%L923
	move 4,011
	addi 4,034
	move 1,0777705(017)
	camn 1,4
	jrst %L924
	move 2,0777706(017)
	pushj 17,dsh_heap_trim
%L924:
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
%L923:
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
%L955:
	move 010,(4)
	addi 4,1
	jumpe 010,%L951
	move 6,(010)
	came 6,015
	jrst %L949
	jrst %L948
%L951:
	jumpge 3,%L949
	move 3,013
%L949:
	addi 013,1
	caig 013,3
	jrst %L955
%L948:
	caie 013,4
	jrst %L956
	seto 1,
	jumpl 3,%L946
	move 013,3
	movei 1,020
	pushj 17,dsh_heap_alloc
	move 010,1
	seto 1,
	jumpe 010,%L946
	move 4,012
	add 4,013
	movem 010,0110(4)
	aos 0143(012)
	hrrz 011,0143(012)
	jumpn 014,%L962
	move 1,010
	addi 1,4
	pushj 17,dsh_s6_clear
	jrst %L962
%L956:
	move 1,010
	pushj 17,dsh_job_serial
	move 011,1
%L962:
	jumpn 011,%L964
	aos 0143(012)
	hrrz 011,0143(012)
%L964:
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
	jumpe 014,%L965
	move 1,010
	addi 1,4
	move 2,014
	pushj 17,dsh_s6_copy
%L965:
	move 1,013
%L946:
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
	jumpe 4,%L980
%L978:
	move 1,012
	iori 1,0400
	movei 2,0777774(017)
	movei 3,0
	pushj 17,dsys_wait
	movei 4,2
	jumpl 1,%L968
	movei 3,0777774(017)
	ldb 4,[POINT 2,(3),17]
	caie 4,1
	jrst %L974
	subi 010,1
	came 1,013
	jrst %L969
	hrrz 011,(3)
	jrst %L969
%L974:
	caie 4,2
	jrst %L969
	skipn 0777764(017)
	jrst %L977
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
	jumpl 1,%L968
%L977:
	movei 4,1
	jrst %L968
%L969:
	jumpn 010,%L978
%L980:
	move 4,011
%L968:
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
	jrst %L981
	setzm 0777776(017)
	caie 2,2
	jrst %L983
	move 1,3
	movei 2,0
	pushj 17,dsh_record_get
	caie 1,045
	jrst %L984
	move 1,010
	movei 2,1
	movei 3,0777776(017)
	pushj 17,dsh_parse_uint
	jumpn 1,%L986
	movei 3,0777776(017)
	skipn 4,(3)
	jrst %L986
	cail 4,0
	cail 4,5
	trna
	jrst %L985
%L986:
	hrroi 4,0777776
	jrst %L981
%L985:
	move 011,(3)
	subi 011,1
	move 015,4
	jrst %L983
%L984:
	move 1,010
	movei 2,0
	movei 3,0777776(017)
	pushj 17,dsh_parse_uint
	hrroi 4,0777776
	jumpn 1,%L981
	jrst %L989
%L1008:
	move 4,010
	jrst %L981
%L989:
	movei 6,1
	movem 6,(017)
%L983:
	seto 013,
	movei 016,0
	move 010,011
	caml 011,015
	jrst %L1007
	add 012,011
	addi 012,0110
%L1005:
	move 011,(012)
	addi 012,1
	jumpe 011,%L993
	skipn (017)
	jrst %L995
	movei 4,0777776(017)
	move 6,(011)
	came 6,(4)
	jrst %L993
%L995:
	move 1,011
	pushj 17,dsh_job_state
	skipe 0777765(017)
	jrst %L1000
	cain 1,2
	jrst %L993
%L1000:
	skipn 0777777(017)
	jrst %L998
	caie 1,1
	jrst %L993
%L998:
	cain 014,2
	jrst %L1008
	move 1,011
	pushj 17,dsh_job_serial
	jumpl 013,%L1004
	camg 1,016
	jrst %L993
%L1004:
	move 013,010
	move 016,1
%L993:
	addi 010,1
	camge 010,015
	jrst %L1005
%L1007:
	move 4,013
%L981:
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
	jrst %L1009
%L1011:
	move 1,(010)
	iori 1,0400
	movei 2,(017)
	movei 3,1
	pushj 17,dsys_wait
	jumple 1,%L1009
	movei 3,(017)
	ldb 4,[POINT 2,(3),17]
	caie 4,1
	jrst %L1017
	skipe 2(010)
	sos 2(010)
	came 1,1(010)
	jrst %L1019
	hrrz 2,(3)
	move 1,010
	pushj 17,dsh_job_set_status
%L1019:
	skipe 2(010)
	jrst %L1011
	move 1,010
	movei 2,2
	pushj 17,dsh_job_set_state
	jrst %L1009
%L1017:
	caie 4,2
	jrst %L1022
	move 1,010
	movei 2,1
	jrst %L1025
%L1022:
	caie 4,3
	jrst %L1011
	move 1,010
	movei 2,0
%L1025:
	pushj 17,dsh_job_set_state
	jrst %L1011
%L1009:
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
	jrst %L1026
	movei 011,0
%L1032:
	move 1,014
	move 2,011
	pushj 17,dsh_job_poll_one
	addi 011,1
	caig 011,3
	jrst %L1032
	movei 011,0
	move 013,014
	addi 013,0110
%L1077:
	move 010,(013)
	addi 013,1
	jumpe 010,%L1035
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
	jrst %L1056
	move 2,[POINT 9,%LLC1,8]
	caie 012,2
	move 2,[POINT 9,%LLC2,8]
%L1056:
	movei 1,1
	pushj 17,u_puts
	caie 012,2
	jrst %L1068
	movei 1,1
	movei 2,040
	pushj 17,u_putc
	move 1,010
	pushj 17,dsh_job_status
	move 2,1
	movei 1,1
	pushj 17,u_put_uint
%L1068:
	skipn 4(010)
	jrst %L1071
	movei 1,1
	movei 2,040
	pushj 17,u_putc
	addi 010,4
	movei 1,1
	move 2,010
	pushj 17,dsh_s6_put
%L1071:
	movei 1,1
	pushj 17,u_crlf
	caie 012,2
	jrst %L1035
	move 1,014
	move 2,011
	pushj 17,dsh_job_release
%L1035:
	addi 011,1
	caig 011,3
	jrst %L1077
	movei 1,0
%L1026:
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
	jrst %L1082
	pushj 17,dsh_job_poll_one
	move 1,010
	pushj 17,dsh_job_state
	caie 1,2
	jrst %L1084
	move 1,010
	pushj 17,dsh_job_status
	move 013,1
	jrst %L1107
%L1084:
	jumpe 012,%L1089
	skipn 0134(011)
	jrst %L1089
	move 1,010
	pushj 17,dsh_job_tty_mode
	move 3,1
	cain 1,017
	movei 3,7
	move 1,011
	move 2,(010)
	pushj 17,dsh_tty_give
%L1089:
	move 1,010
	pushj 17,dsh_job_state
	caie 1,1
	jrst %L1093
	movei 3,1
	jumpe 012,%L1082
%L1093:
	move 1,010
	pushj 17,dsh_job_state
	caie 1,1
	jrst %L1096
	move 2,(010)
	andi 2,0377
	iori 2,02000
	movei 1,7
	pushj 17,dsys_procctl
	jumpge 1,%L1099
	jumpe 012,%L1100
	skipn 0134(011)
	jrst %L1100
	move 1,011
	pushj 17,dsh_tty_take
%L1100:
	movei 3,1
	jrst %L1082
%L1099:
	move 1,010
	movei 2,0
	pushj 17,dsh_job_set_state
%L1096:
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
	jumpe 012,%L1102
	skipn 0134(011)
	jrst %L1102
	pushj 17,dsh_tty_mode
	move 012,1
	cain 1,017
	jrst %L1103
	move 1,010
	pushj 17,dsh_job_state
	caie 1,1
	jrst %L1103
	move 1,010
	move 2,012
	pushj 17,dsh_job_set_tty
%L1103:
	move 1,011
	pushj 17,dsh_tty_take
%L1102:
	caie 013,1
	jrst %L1107
	move 1,010
	pushj 17,dsh_job_state
	cain 1,1
	jrst %L1106
%L1107:
	move 1,011
	move 2,014
	pushj 17,dsh_job_release
%L1106:
	move 3,013
%L1082:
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
	jrst %L1110
	caie 010,014
	jrst %L1112
	caie 2,1
	jrst %L1112
	setzb 1,012
	move 010,011
	addi 010,0110
%L1118:
	move 4,(010)
	addi 010,1
	jumpe 4,%L1115
	move 1,011
	move 2,012
	movei 3,0
	pushj 17,dsh_wait_job_slot
%L1115:
	addi 012,1
	move 4,1
	cail 012,0
	cail 012,4
	jrst %L1110
	jrst %L1118
%L1112:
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
	jrst %L1110
	movei 4,1
	jumpl 1,%L1110
	cain 010,016
	jrst %L1121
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
%L1121:
	add 011,1
	move 010,0110(011)
	move 2,(010)
	andi 2,0377
	iori 2,02000
	movei 1,7
	pushj 17,dsys_procctl
	movei 4,1
	jumpl 1,%L1110
	move 1,010
	movei 2,0
	pushj 17,dsh_job_set_state
	movei 4,0
%L1110:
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
	jrst %L1126
	movei 2,0
	pushj 17,pf62_child
	move 2,011
	move 3,010
	pushj 17,dsh_pipeline_collect
	jumpn 1,%L1131
	move 1,012
	movei 2,1
	pushj 17,pf62_child
	move 2,011
	move 3,010
	pushj 17,dsh_pipeline_collect
	movei 4,0
	jumpe 1,%L1125
	jrst %L1131
%L1126:
	caie 4,1
	jrst %L1131
	move 4,(3)
	cail 4,0
	cail 4,010
	trna
	jrst %L1130
%L1131:
	seto 4,
	jrst %L1125
%L1130:
	add 011,4
	movem 1,(011)
	aos (3)
	movei 4,0
%L1125:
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
	jrst %L1133
	move 6,(010)
	caile 6,077
	jrst %L1133
%L1149:
	jumpe 012,%L1139
	move 1,010
	movei 2,040
	pushj 17,dsh_s6_append
	jumpn 1,%L1133
	move 1,010
	movei 2,041
	pushj 17,dsh_s6_append
	jumpn 1,%L1133
	move 1,010
	movei 2,040
	pushj 17,dsh_s6_append
	jumpn 1,%L1133
%L1139:
	move 2,(011)
	addi 011,1
	ldb 4,[POINT 10,(2),30]
	addi 2,1
	sub 2,4
	move 1,010
	pushj 17,dsh_s6_append_record
	jumpn 1,%L1133
	addi 012,1
	caml 012,013
	jrst %L1133
	move 6,(010)
	caig 6,077
	jrst %L1149
%L1133:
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
	jumpge 1,%L1153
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
	jrst %L1152
%L1153:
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
%L1152:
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
	jrst %L1159
	caie 3,017
	jrst %L1158
%L1159:
	lsh 4,-031
	trnn 4,1
	subi 1,1
%L1158:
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
	jrst %L1160
	subi 011,1
	sos 4,1
	tlc 4,0400000
	camg 4,010
	jrst %L1168
%L1166:
	ldb 4,[POINT 10,(011),30]
	sub 011,4
	sos 4,1
	tlc 4,0400000
	camle 4,010
	jrst %L1166
%L1168:
	move 3,011
%L1160:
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
	jumpe 2,%L1213
	skipn (4)
	jrst %L1213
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
	jrst %L1213
	skipn 1,shape(015)
	jrst %L1213
	move 4,014
	lsh 4,-042
	jumpn 4,%L1213
	move 4,014
	lsh 4,-5
	andi 4,01777
	came 4,2
	jrst %L1213
	caile 012,030
	jrst %L1213
	movei 7,017
	came 015,7
	tdza 3,3
	movei 3,1
	skipe 4,6
	movei 4,1
	came 3,4
	jrst %L1213
	trnn 1,4
	jrst %L1175
	jumpn 012,%L1176
	jrst %L1213
%L1175:
	jumpn 012,%L1213
%L1176:
	trnn 1,010
	jrst %L1173
	caie 012,1
	jrst %L1213
%L1173:
	caie 015,1
	jrst %L1177
	move 4,013
	andi 4,6
	cain 4,4
	jrst %L1213
	trnn 013,010
	jrst %L1180
	move 4,013
	ash 4,-4
	caml 4,012
	jrst %L1213
	jrst %L1178
%L1180:
	move 4,013
	ash 4,-4
	jumpn 4,%L1213
%L1178:
	move 4,013
	andi 4,1
	add 012,4
	move 4,013
	lsh 4,-1
	andi 4,1
	add 012,4
	jrst %L1182
%L1177:
	cain 015,7
	jrst %L1186
	caie 015,017
	jrst %L1184
%L1186:
	cail 013,0
	cail 013,2
	jrst %L1213
	jrst %L1182
%L1184:
	jumpn 013,%L1213
%L1182:
	move 010,2
	subi 010,1
	move 1,014
	pushj 17,children
	move 011,1
	jumpe 1,%L1220
%L1202:
	subi 011,1
	jumpe 010,%L1213
	move 4,0777777(017)
	add 4,010
	ldb 2,[POINT 10,(4),30]
	jumpe 2,%L1213
	camle 2,010
	jrst %L1213
	sub 010,2
	move 1,0777775(017)
	add 1,010
	movei 3,0
	cain 015,016
	jrst %L1201
	caie 015,017
	jrst %L1200
	cain 011,1
%L1201:
	movei 3,1
%L1200:
	move 6,0777764(017)
	movem 6,(017)
	move 4,016
	pushj 17,check
	seto 2,
	jumpn 1,%L1169
	jumpn 011,%L1202
%L1220:
	move 3,014
	lsh 3,-017
	andi 3,037
	move 4,0777776(017)
	sub 4,(016)
	addi 4,1
	seto 2,
	came 3,4
	jrst %L1169
	move 011,0777775(017)
	movei 014,0
	caml 014,012
	jrst %L1222
%L1216:
	jumpe 010,%L1213
	move 7,0777764(017)
	skipn (7)
	jrst %L1213
	move 6,0777764(017)
	sos (6)
	hrrz 4,(011)
	cail 4,0
	cail 4,0101
	jrst %L1213
	move 3,(011)
	ldb 4,[POINT 4,3,17]
	caie 4,1
	jrst %L1213
	lsh 3,-027
	cail 3,0
	cail 3,020
	jrst %L1213
	caie 015,1
	jrst %L1212
	trnn 013,010
	jrst %L1212
	move 4,013
	ash 4,-4
	came 014,4
	jrst %L1212
	move 4,(011)
	and 4,[020000000]
	jumpn 4,%L1213
	jumpe 3,%L1212
%L1213:
	seto 2,
	jrst %L1169
%L1212:
	move 1,011
	pushj 17,dsh_record_words
	camle 1,010
	jrst %L1213
	sub 010,1
	add 011,1
	addi 014,1
	camge 014,012
	jrst %L1216
%L1222:
	skipe 010
	tdza 4,4
	movei 4,1
	move 2,4
	subi 2,1
%L1169:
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
	jumpe 1,%L1228
	jumpe 2,%L1228
	cail 2,0
	cail 2,01021
	trna
	jrst %L1227
%L1228:
	seto 1,
	jrst %L1226
%L1227:
	movei 4,0777776(017)
	movem 4,(017)
	movei 3,0
	movei 4,0777777(017)
	pushj 17,check
%L1226:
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
	jrst %L1239
%L1237:
	move 1,010
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,011
	pushj 17,ir60_run_records
	skipe 0136(011)
	jrst %L1231
	move 1,010
	movei 2,1
	pushj 17,pf62_child
	move 010,1
	move 4,(1)
	andi 4,037
	cain 4,2
	jrst %L1237
%L1239:
	ldb 4,[POINT 5,(010),20]
	movem 4,dsh_nodes_active
	move 1,011
	move 2,010
	pushj 17,dsh_exec_node
	setzm dsh_nodes_active
%L1231:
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
	jumpe 3,%L1251
%L1249:
	jumpe 013,%L1244
	move 1,012
	move 2,011
	move 3,010
	pushj 17,dsys_write_words
	jrst %L1245
%L1244:
	move 1,012
	move 2,011
	move 3,010
	pushj 17,dsys_read_words
%L1245:
	jumple 1,%L1247
	move 3,1
	tlc 3,0400000
	move 4,010
	tlc 4,0400000
	camg 3,4
	jrst %L1246
%L1247:
	seto 1,
	jrst %L1240
%L1246:
	add 011,1
	sub 010,1
	jumpn 010,%L1249
%L1251:
	movei 1,0
%L1240:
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
	jumpn 1,%L1254
	movei 4,0777777(017)
	skipn 010,(4)
	jrst %L1254
	cail 010,0
	cail 010,01021
	trna
	jrst %L1253
%L1254:
	movei 1,2
	jrst %L1252
%L1253:
	move 1,010
	pushj 17,dsh_heap_alloc
	move 011,1
	movei 1,2
	jumpe 011,%L1252
	movei 1,0
	move 2,011
	move 3,010
	movei 4,0
	pushj 17,ir59_transfer
	jumpn 1,%L1258
	movei 2,(017)
	movei 3,1
	pushj 17,dsys_read_words
	jumpn 1,%L1258
	move 1,011
	move 2,010
	pushj 17,pf62_validate
	jumpn 1,%L1258
	add 010,011
	subi 010,1
	move 1,012
	move 2,010
	pushj 17,ir60_run_records
	move 013,1
%L1258:
	move 1,011
	pushj 17,dsh_heap_free
	move 1,013
%L1252:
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
	jrst %L1267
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
	jumpe 011,%L1272
	move 1,013
	pushj 17,dsys_close
	move 4,011
	jrst %L1267
%L1272:
	move 1,013
	movei 2,0777777(017)
	movei 3,1
	movei 4,1
	pushj 17,ir59_transfer
	move 011,1
	jumpn 1,%L1275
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
%L1275:
	move 1,013
	pushj 17,dsys_close
	jumpe 011,%L1280
	move 1,014
	move 2,(015)
	move 3,2
	movei 4,1
	pushj 17,dsh_cancel_group
	movei 4,2
	jrst %L1267
%L1280:
	movem 016,(017)
	move 1,014
	move 2,(015)
	move 3,2
	movei 4,1
	pushj 17,dsh_publish_background
	move 4,1
%L1267:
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
	jumpn 1,%L1285
	movei 010,0777765(017)
	skipe 2,(010)
	jrst %L1284
%L1285:
	movei 1,0176
	jrst %L1283
%L1284:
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
	jrst %L1339
%L1313:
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
	jrst %L1302
	pushj 17,dsys_pipe
	camn 1,[-1]
	jrst %L1341
	hlrz 016,1
	hrrz 014,1
%L1302:
	move 3,0777770(017)
	caige 3,0
	movei 3,0
	move 6,014
	jumpge 014,%L1305
	movei 6,1
%L1305:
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
	jumpn 1,%L1304
	skipge (010)
	jrst %L1341
	skipge 0777770(017)
	jrst %L1309
	move 1,0777770(017)
	pushj 17,dsys_close
%L1309:
	jumpl 014,%L1310
	move 1,014
	pushj 17,dsys_close
%L1310:
	movem 016,0777770(017)
	jumpn 013,%L1311
	move 015,(010)
	skipe 0777767(017)
	jrst %L1311
	skipn 0135(011)
	jrst %L1311
	skipn 0134(011)
	jrst %L1311
	move 1,011
	move 2,015
	movei 3,7
	pushj 17,dsh_tty_give
%L1311:
	movei 4,0777766(017)
	move 4,(4)
	movem 4,0777771(017)
	move 013,0777773(017)
	move 6,0777774(017)
	camge 013,(6)
	jrst %L1313
%L1339:
	skipn 0777767(017)
	jrst %L1314
	move 7,0777772(017)
	movem 7,(017)
	move 1,011
	move 2,015
	move 3,0777771(017)
	movei 4,0777765(017)
	move 4,(4)
	pushj 17,dsh_publish_background
	jrst %L1283
%L1314:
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
	jrst %L1317
	movei 013,0
	move 4,011
	addi 4,0110
%L1331:
	move 010,(4)
	addi 4,1
	jumpe 010,%L1320
	move 7,(010)
	came 7,015
	jrst %L1320
	move 1,010
	addi 1,4
	move 2,0777772(017)
	pushj 17,dsh_s6_copy
	skipn 0135(011)
	jrst %L1317
	skipn 0134(011)
	jrst %L1317
	pushj 17,dsh_tty_mode
	move 2,1
	cain 1,017
	jrst %L1317
	move 1,010
	pushj 17,dsh_job_set_tty
	jrst %L1317
%L1320:
	addi 013,1
	caig 013,3
	jrst %L1331
%L1317:
	skipn 0135(011)
	jrst %L1337
	jrst %L1343
%L1341:
	movei 012,2
%L1304:
	skipge 0777770(017)
	jrst %L1333
	move 1,0777770(017)
	pushj 17,dsys_close
%L1333:
	jumpl 016,%L1334
	move 1,016
	pushj 17,dsys_close
%L1334:
	jumpl 014,%L1335
	move 1,014
	pushj 17,dsys_close
%L1335:
	jumpe 015,%L1336
	move 1,011
	move 2,015
	move 3,0777771(017)
	move 4,013
	pushj 17,dsh_cancel_group
%L1336:
	skipe 0777767(017)
	jrst %L1337
	skipn 0135(011)
	jrst %L1337
	skipn 0134(011)
	jrst %L1337
%L1343:
	move 1,011
	pushj 17,dsh_tty_take
%L1337:
	move 1,012
%L1283:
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
%L1345:
	move 1,011
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,010
	pushj 17,dsh_exec_node
	jumpn 013,%L1353
	jumpn 1,%L1344
	jrst %L1348
%L1353:
	jumpe 1,%L1344
%L1348:
	move 1,011
	movei 2,1
	pushj 17,pf62_child
	move 2,1
	move 1,010
	pushj 17,dsh_exec_node
	move 012,1
	skipe 0136(010)
	jrst %L1344
	skipn 0140(010)
	jrst %L1345
%L1344:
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
	jrst %L1354
%L1378:
	movei 013,0777751(017)
	move 1,012
	move 2,010
	move 3,013
	movei 4,0
	pushj 17,dsh_expand_record
	jumpn 1,%L1362
	move 1,012
	move 2,015
	move 3,013
	movei 4,0
	pushj 17,dsh_var_set
	jumpe 1,%L1361
%L1362:
	movei 1,2
	jrst %L1354
%L1361:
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
	jrst %L1354
	skipe 0140(012)
	jrst %L1354
	addi 014,1
	ldb 4,[POINT 5,(011),15]
	move 3,014
	tlc 3,0400000
	tlc 4,0400000
	camge 3,4
	jrst %L1378
%L1354:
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
	jrst %L1419
	move 1,2
	movei 2,0
	pushj 17,ir58_arg
	move 2,1
	movei 016,0777746(017)
	move 1,014
	move 3,016
	movei 4,0
	pushj 17,dsh_expand_record
	jumpe 1,%L1382
%L1419:
	seto 1,
	jrst %L1381
%L1420:
	move 1,010
	movei 2,0
	pushj 17,pf62_child
	movem 1,(015)
	jrst %L1421
%L1382:
	move 1,010
	movei 2,0
	pushj 17,pf62_child
	move 010,1
	jumpe 1,%L1415
%L1413:
	move 4,(010)
	andi 4,037
	caie 4,017
	jrst %L1419
	ldb 4,[POINT 10,(010),30]
	aos 011,010
	sub 011,4
	subi 010,1
	movei 012,0
	ldb 4,[POINT 5,(010),15]
	caml 012,4
	jrst %L1417
%L1412:
	movei 013,0777762(017)
	move 1,014
	move 2,011
	move 3,013
	movei 4,0777776(017)
	pushj 17,dsh_expand_record
	jumpn 1,%L1419
	move 6,0777762(017)
	movem 6,(017)
	move 1,016
	move 2,013
	movei 3,0777776(017)
	movei 4,0
	pushj 17,dsh_wild_match
	jumpn 1,%L1420
	move 1,011
	pushj 17,dsh_record_words
	add 011,1
	addi 012,1
	ldb 4,[POINT 5,(010),15]
	camge 012,4
	jrst %L1412
%L1417:
	move 1,010
	movei 2,1
	pushj 17,pf62_child
	move 010,1
	jumpn 1,%L1413
%L1415:
	setzm (015)
%L1421:
	movei 1,0
%L1381:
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
%L1423:
	movei 3,2
	skipn 2,0777774(017)
	jrst %L1429
	move 010,(2)
	andi 010,037
	jumpl 010,%L1462
	caile 010,020
	jrst %L1462
	jrst @%L1463(010)
%L1463:
	.word	.1428
	.word	.1430
	.word	.1434
	.word	.1434
	.word	.1434
	.word	.1453
	.word	.1443
	.word	.1434
	.word	.1444
	.word	.1446
	.word	.1446
	.word	.1454
	.word	.1461
	.word	.1460
	.word	.1447
	.word	.1462
	.word	.1452
%L1428:
	movei 3,0
	jrst %L1429
%L1430:
	setzm (017)
	setzm 0777777(017)
	setzm 0777776(017)
	setzm 0777775(017)
	move 1,011
	movei 3,0
	movei 4,1
	pushj 17,dsh_exec_simple_node
	jrst %L1464
%L1434:
	move 1,0777774(017)
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,011
	pushj 17,dsh_exec_node
	move 3,1
	skipe 0136(011)
	jrst %L1429
	skipe 0140(011)
	jrst %L1429
	cain 010,3
	jumpn 1,%L1429
	cain 010,4
	jumpe 3,%L1429
	caie 010,7
	jrst %L1440
	jumpe 3,%L1440
	move 1,0777774(017)
	movei 2,2
	pushj 17,pf62_child
	movem 1,0777774(017)
	movei 3,0
	jumpe 1,%L1429
	jrst %L1423
%L1440:
	move 1,0777774(017)
	movei 2,1
	pushj 17,pf62_child
	movem 1,0777774(017)
	jrst %L1423
%L1443:
	move 1,0777774(017)
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,011
	pushj 17,dsh_exec_node
	skipe 1
	tdza 3,3
	movei 3,1
	jrst %L1429
%L1444:
	move 1,011
	move 2,0777774(017)
	pushj 17,dsh_exec_for
	jrst %L1464
%L1446:
	movei 6,012
	came 010,6
	tdza 3,3
	movei 3,1
	move 1,011
	move 2,0777774(017)
	pushj 17,dsh_exec_loop
	jrst %L1464
%L1447:
	move 1,011
	move 2,0777774(017)
	movei 3,0777774(017)
	pushj 17,dsh_case_select
	movei 3,2
	jumpn 1,%L1429
	movei 3,0
	movei 4,0777774(017)
	skipn (4)
	jrst %L1429
	jrst %L1423
%L1452:
	movei 010,0777774(017)
	move 1,(010)
	movei 2,0
	pushj 17,pf62_child
	movem 1,(010)
	jrst %L1423
%L1453:
	move 1,011
	movei 4,0777774(017)
	move 2,(4)
	movei 3,0
	jrst %L1465
%L1454:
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
	jrst %L1456
	caie 4,1
	jrst %L1455
%L1456:
	move 1,011
	move 2,3
	movei 3,1
%L1465:
	pushj 17,dsh_exec_pipeline
	jrst %L1464
%L1455:
	caie 4,020
	jrst %L1461
	move 1,011
	pushj 17,dsh_exec_background_group
	jrst %L1464
%L1460:
	move 1,011
	movei 4,0777774(017)
	move 2,(4)
	pushj 17,dsh_define_function
%L1464:
	move 3,1
	jrst %L1429
%L1461:
	movei 3,0176
	jrst %L1429
%L1462:
	movei 3,2
%L1429:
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
	jrst %L1478
%L1476:
	move 1,011
	pushj 17,dsh_record_kw
	move 012,1
	move 1,011
	pushj 17,dsh_record_words
	add 011,1
	cail 012,1
	cail 012,010
	jrst %L1472
	aoja 010,%L1469
%L1472:
	cail 012,010
	cail 012,014
	jrst %L1469
	hrroi 1,0777772
	sojl 010,%L1466	; decrement_and_branch_until_zero
%L1469:
	addi 013,1
	camge 013,014
	jrst %L1476
%L1478:
	movem 010,3(015)
	movei 1,0
%L1466:
	movei 0,010
	hrli 0,0777773(017)
	blt 0,015
	sub 017,[6,,6]
	popj 17,

	.globl	dsh_script_init
dsh_script_init:
	push 017,010
	move 010,1
	jumpe 1,%L1479
	move 1,(1)
	pushj 17,dsh_heap_free
	setzm (010)
	setzm 1(010)
	setzm 2(010)
	setzm 3(010)
%L1479:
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
	jrst %L1484
	hrroi 1,0777773
	caile 013,037
	jrst %L1483
	addi 013,1
%L1484:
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
	jumpn 1,%L1489
	movei 6,0777771(017)
	movem 6,0777776(017)
	skipe (6)
	jrst %L1488
%L1489:
	move 1,012
	jrst %L1483
%L1488:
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
	jumpn 1,%L1491
	move 1,015
	pushj 17,dsh_heap_alloc
	move 010,1
	hrroi 1,0777773
	jumpe 010,%L1483
	caml 012,011
	jrst %L1491
	move 2,010
	move 3,016
	move 4,011
%L1499:
	move 6,(3)
	movem 6,(2)
	addi 3,1
	addi 2,1
	sojn 4,%L1499	; decrement_and_branch_until_zero
%L1491:
	jumpe 013,%L1500
	move 4,010
	add 4,011
	movsi 6,2
	movem 6,(4)
	addi 011,1
%L1500:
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
	jumpn 1,%L1506
	movei 4,0777773(017)
	move 4,(4)
	move 6,0777776(017)
	came 4,(6)
	jrst %L1506
	move 011,(011)
	move 6,0777775(017)
	camn 011,(6)
	jrst %L1505
%L1506:
	camn 010,016
	jrst %L1507
	move 1,010
	pushj 17,dsh_heap_free
	jrst %L1508
%L1507:
	move 1,010
	move 2,1(014)
	pushj 17,dsh_heap_trim
%L1508:
	skipe 1,012
	jrst %L1483
	seto 1,
	jrst %L1483
%L1505:
	camn 010,016
	jrst %L1510
	move 1,016
	pushj 17,dsh_heap_free
%L1510:
	movem 010,(014)
	move 6,0777776(017)
	add 013,(6)
	movem 013,2(014)
	movem 015,1(014)
	movei 1,0
%L1483:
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
	movem 3,0777770(017)
	skipe 4,2(2)
	jrst %L1514
	move 1,2
	pushj 17,dsh_script_init
	move 6,0777770(017)
	setzb 1,(6)
	jrst %L1513
%L1514:
	move 014,dsh_nodes_active
	hrroi 1,0777773
	caile 014,017
	jrst %L1513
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
	jumpe 1,%L1518
	skipn 4,1(012)
	jrst %L1541
	move 3,010
	add 3,011
	add 3,4
	add 4,011
	move 2,011
%L1524:
	subi 3,1
	subi 4,1
	move 6,(4)
	movem 6,(3)
	came 4,2
	jrst %L1524
%L1541:
	move 015,011
	add 015,010
	setzm (012)
	jrst %L1526
%L1518:
	move 1,013
	pushj 17,dsh_heap_alloc
	move 011,1
	hrroi 1,0777773
	jumpe 011,%L1513
%L1526:
	movem 010,(017)
	movei 6,0777764(017)
	movem 6,0777771(017)
	movem 6,0777777(017)
	movei 016,0777765(017)
	movem 016,0777776(017)
	setzm 0777775(017)
	movei 010,0777766(017)
	movem 010,0777774(017)
	setzm 0777773(017)
	movei 6,dsh_transient_v43
	movem 6,0777772(017)
	move 1,015
	move 2,2(012)
	move 3,011
	move 4,013
	pushj 17,pf63_parse
	move 013,1
	move 1,012
	pushj 17,dsh_script_init
	jumpn 013,%L1535
	move 1,011
	move 2,(010)
	pushj 17,dsh_heap_trim
	move 6,014
	add 6,(016)
	movem 6,dsh_nodes_active
	move 010,dsh_script_workspace
	movem 012,dsh_script_workspace
	move 2,011
	move 6,0777771(017)
	add 2,(6)
	move 1,0777767(017)
	pushj 17,dsh_exec_node
	move 6,0777770(017)
	movem 1,(6)
	movem 010,dsh_script_workspace
	movem 014,dsh_nodes_active
%L1535:
	move 1,011
	pushj 17,dsh_heap_free
	move 1,013
%L1513:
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
	jumpe 1,%L1544
	jumpe 010,%L1544
	jumpe 3,%L1544
	jumpe 4,%L1544
	jumpn 015,%L1543
%L1544:
	seto 4,
	jrst %L1542
%L1543:
	setzm (015)
	move 6,0132(1)
	movem 6,(4)
	move 011,2(010)
	move 014,1(010)
	move 1,010
	pushj 17,dsh_script_append
	move 4,1
	jumpn 1,%L1542
	came 011,2(010)
	jrst %L1546
	skipe 4,3(010)
	movei 4,1
	movem 4,(015)
	jrst %L1552
%L1546:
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
	jumpn 1,%L1542
	skipn 3(010)
	jrst %L1551
	movei 6,1
	movem 6,(015)
%L1552:
	movei 4,0
	jrst %L1542
%L1551:
	move 1,013
	move 2,010
	move 3,012
	pushj 17,dsh_script_execute
	move 4,1
%L1542:
	move 1,4
	movei 0,010
	hrli 0,0777773(017)
	blt 0,015
	sub 017,[6,,6]
	popj 17,

	.globl	dsh_script_finish
dsh_script_finish:
	jumpe 1,%L1555
	jumpe 2,%L1555
	jumpn 3,%L1554
%L1555:
	seto 4,
	jrst %L1553
%L1554:
	hrroi 4,0777772
	skipn 3(2)
	jrst dsh_script_execute
%L1553:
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
	jumpn 1,%L1558
	move 1,012
	move 2,011
	movei 3,(017)
	pushj 17,dsh_script_execute
	move 010,1
%L1558:
	move 1,011
	pushj 17,dsh_script_init
	jumpn 010,%L1561
	movei 4,(017)
	move 1,(4)
	jrst %L1557
%L1561:
	movei 1,2
	move 2,[POINT 9,%LLC5,8]
	pushj 17,u_puts
	movei 1,2
	pushj 17,u_crlf
	movei 1,2
%L1557:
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
