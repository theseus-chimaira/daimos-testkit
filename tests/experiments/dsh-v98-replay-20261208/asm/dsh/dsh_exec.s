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
	add 017,[4,,4]
	movei 0,0777775(017)
	hrli 0,010
	blt 0,(017)
	move 010,1
	move 4,2
	tlc 4,0400000
	movei 6,2
	camg 4,[-0377777777777]
	jrst %L118
	move 013,0133(1)
	move 011,0131(1)
	move 012,0132(1)
	camg 4,[-0377777777776]
	jrst %L120
	setzm 0131(1)
	move 6,3
	addi 6,2
	movem 6,0132(1)
	subi 2,2
	movem 2,0133(1)
%L120:
	move 2,1(3)
	pushj 17,dsh_execute_counted_file
	movem 011,0131(010)
	movem 012,0132(010)
	movem 013,0133(010)
	move 6,1
%L118:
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
	.word	.157
	.word	.164
	.word	.167
	.word	.211
	.word	.220
	.word	.255
	.word	.264
	.word	.275
	.word	.377
	.word	.377
	.word	.157
	.word	.309
	.word	.312
	.word	.312
	.word	.312
	.word	.313
	.word	.370
%L157:
	camle 4,[-0377777777776]
	jrst %L327
	caie 012,012
	jrst %L158
	skipn 0144(013)
	jrst %L327
%L158:
	move 6,0134(013)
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
	caie 012,012
	jrst %L163
	movei 6,1
	movem 6,0142(013)
	movem 1,0143(013)
	jrst %L386
%L163:
	movei 6,1
	movem 6,0140(013)
	movem 1,0141(013)
	jrst %L374
%L164:
	caie 2,2
	jrst %L201
	move 1,1(014)
	pushj 17,dsys_chdir
	movei 6,0
	jumpe 1,%L151
	jrst %L201
%L167:
	cain 2,2
	jrst %L169
	caie 2,3
	jrst %L170
	movei 011,0777732(017)
	move 1,011
	move 2,3
	pushj 17,dsh_s6_from_counted
	jumpn 1,%L327
	movei 010,0777746(017)
	move 1,010
	move 2,2(014)
	pushj 17,dsh_s6_from_counted
	jumpn 1,%L327
	move 1,013
	move 2,011
	move 3,010
	jrst %L389
%L170:
	movei 6,2
	caie 2,1
	jrst %L151
	movei 011,0
%L210:
	movei 010,0777732(017)
	movei 012,0777746(017)
	move 1,013
	move 2,011
	move 3,010
	move 4,012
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
	move 2,012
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
	jrst %L327
	movei 010,0777732(017)
	move 1,010
	move 2,3
	pushj 17,dsh_s6_from_counted
	jumpn 1,%L327
	move 1,013
	move 2,010
	pushj 17,dsh_var_unset
	jrst %L388
%L220:
	movei 6,2
	caie 2,2
	jrst %L151
%L169:
	movei 014,0777762(017)
	move 1,014
	move 2,3
	pushj 17,dsh_s6_from_counted
	movei 6,2
	jumpn 1,%L151
	move 1,014
	pushj 17,dsh_find_equal
	move 3,1
	jumpl 1,%L229
	caie 012,2
	jrst %L230
	movei 6,2
	jumpe 1,%L151
%L230:
	movei 6,4
	came 012,6
	tdza 4,4
	movei 4,1
	move 1,013
	move 2,014
	pushj 17,dsh_assign_pair
	jrst %L386
%L229:
	movei 6,2
	cain 012,2
	jrst %L151
	move 1,013
	move 2,014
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
	move 1,013
	move 2,014
	move 3,011
	movei 4,1
	jrst %L387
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
	jrst %L327
	move 1,3
	movei 2,0777777(017)
	pushj 17,dsh_parse_octal
	jumpn 1,%L327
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
	move 1,0133(013)
	move 4,1
	tlc 4,0400000
	movei 6,1
	camle 3,4
	jrst %L151
	jumpe 2,%L374
	skipn 0131(013)
	jrst %L271
	move 010,2
	muli 010,014
	trne 010,1
	tloa 011,0400000
	tlz 011,0400000
	addm 011,0131(013)
	jrst %L273
%L271:
	move 7,(7)
	addm 7,0132(013)
%L273:
	movei 4,(017)
	sub 1,(4)
	movem 1,0133(013)
	jrst %L374
%L275:
	caie 2,2
	jrst %L327
	movei 011,0777732(017)
	move 1,011
	move 2,3
	pushj 17,dsh_s6_from_counted
	jumpn 1,%L327
	movei 1,030
	movei 2,0
	pushj 17,dsys_procctl
	jumpge 1,%L280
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
	jrst %L288
%L280:
	movei 010,0777746(017)
	move 1,010
	pushj 17,dsh_s6_clear
%L291:
	movei 1,0
	pushj 17,dsys_readchar
	move 2,1
	movei 6,1
	jumpl 1,%L151
	cain 1,015
	jrst %L288
	cain 1,012
	jrst %L288
	cail 1,0141
	cail 1,0173
	jrst %L297
	subi 2,040
%L297:
	cail 2,040
	cail 2,0140
	jrst %L291
	move 1,010
	pushj 17,dsh_s6_append
	movei 6,1
	jumpn 1,%L151
	jrst %L291
%L288:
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
	jrst %L151
%L309:
	move 1,013
	pushj 17,dsh_builtin_jobs
	jrst %L386
%L312:
	move 1,013
	move 4,012
	pushj 17,dsh_builtin_job_control
%L386:
	move 6,1
	jrst %L151
%L313:
	caie 2,1
	jrst %L314
	move 012,013
	addi 012,0100
	movei 011,7
%L325:
	move 010,(012)
	addi 012,1
	jumpe 010,%L317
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
%L317:
	movei 6,0
	sojl 011,%L151	; decrement_and_branch_until_zero
	jrst %L325
%L314:
	caie 2,2
	jrst %L327
	movei 010,0777762(017)
	move 1,010
	move 2,3
	pushj 17,dsh_s6_from_counted
	jumpn 1,%L327
	move 1,010
	pushj 17,dsh_find_equal
	move 3,1
	jumpg 1,%L326
%L327:
	movei 6,2
	jrst %L151
%L326:
	movei 012,0777732(017)
	movei 014,0777746(017)
	move 1,010
	move 2,3
	move 3,012
	move 4,014
	pushj 17,dsh_split_assignment
	movei 6,2
	jumpn 1,%L151
	move 1,013
	move 2,012
	pushj 17,dsh_alias_find
	move 011,1
	caie 1,010
	jrst %L349
	movei 011,0
	move 3,013
	addi 3,0100
%L355:
	move 4,(3)
	addi 3,1
	jumpe 4,%L351
	addi 011,1
	caig 011,7
	jrst %L355
%L351:
	movei 6,1
	cain 011,010
	jrst %L151
	move 010,013
	add 010,011
	movei 1,016
	pushj 17,dsh_heap_alloc
	movem 1,0100(010)
	movei 6,1
	jumpe 1,%L151
%L349:
	add 013,011
	move 010,0100(013)
	move 1,012
	move 2,010
	pushj 17,dsh_record_copy
	add 010,1
	move 1,014
	move 2,010
	pushj 17,dsh_record_copy
	jrst %L374
%L370:
	movei 6,2
	caie 2,2
	jrst %L151
	move 1,013
	move 2,3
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
	jrst %L151
%L377:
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
	jumpl 2,%L390
	jrst %L391
%L415:
	movei 010,1
	jrst %L395
%L416:
	movei 010,2
	jrst %L395
%L391:
	movei 013,0777753(017)
	move 1,013
	pushj 17,u_text_open_fd
	move 1,012
	pushj 17,dsh_script_init
	setzb 010,0777777(017)
%L394:
	move 1,013
	pushj 17,dsh_read_line
	camn 1,[-1]
	jrst %L395
	jumpl 1,%L415
	setzm 0777776(017)
	movei 4,0777776(017)
	movem 4,(017)
	move 1,011
	move 2,012
	movei 3,dsh_transient_v43
	movei 4,0777777(017)
	pushj 17,dsh_script_feed
	move 010,1
	jumpn 1,%L416
	movei 4,0777777(017)
	move 4,(4)
	movem 4,0134(011)
	skipn 0140(011)
	jrst %L394
%L395:
	jumpn 010,%L408
	skipe 0140(011)
	jrst %L408
	move 1,011
	move 2,012
	movei 3,0777777(017)
	pushj 17,dsh_script_finish
	jumpn 1,%L411
	movei 4,0777777(017)
	move 010,(4)
	jrst %L408
%L411:
	movei 010,2
%L408:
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
	jumpn 1,%L436
	move 1,010
	movei 2,dsh_transient_v43
	pop 017,010
	jrst dsh_execute_counted_file
%L436:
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
	jrst %L438
	camle 010,014
	jrst %L440
	add 012,(011)
	move 1,013
	move 2,012
	pushj 17,dsh_record_copy
%L440:
	movem 010,(011)
	movei 1,0
%L438:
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
	jrst %L443
	camle 010,2
	jrst %L445
	add 5,(011)
	move 2,5
	pushj 17,dsh_s6_pack
	seto 4,
	jumpn 1,%L443
%L445:
	movem 010,(011)
	movei 4,0
%L443:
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
	jrst %L452
	caile 3,0100
	jrst %L452
	caig 5,0146
	jumpn 4,%L451
%L452:
	seto 1,
	jrst %L448
%L451:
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
	jrst %L448
	camle 013,016
	jrst %L454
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
%L454:
	movem 013,(015)
	movei 1,0
%L448:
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
	jumpn 1,%L458
	movei 012,0
	caml 012,016
	jrst %L489
	move 010,0777766(017)
%L469:
	move 1,011
	move 2,013
	movei 3,(017)
	move 4,(010)
	addi 010,1
	pushj 17,dsh_append_record
	seto 4,
	jumpn 1,%L458
	addi 012,1
	camge 012,016
	jrst %L469
%L489:
	setzb 014,012
	move 010,015
%L481:
	move 4,(010)
	and 4,[0200000000000]
	jumpe 4,%L472
	move 1,011
	move 2,013
	movei 3,(017)
	move 4,010
	pushj 17,dsh_append_env_record
	seto 4,
	jumpn 1,%L458
	addi 014,1
%L472:
	addi 010,1
	addi 012,1
	caig 012,077
	jrst %L481
	movei 1,(017)
	move 2,(017)
	addi 2,3
	seto 4,
	caile 2,0300
	jrst %L458
	move 4,2
	camle 2,013
	jrst %L458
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
%L458:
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
	jumpl 1,%L494
	cail 1,0
	cail 1,061
	trna
	jrst %L499
	pushj 17,dsh_heap_alloc
	move 011,1
	movei 4,2
	jumpe 1,%L494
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
	jrst %L499
	move 1,011
	pushj 17,dsh_heap_free
	movei 4,2
	jrst %L494
%L499:
	move 1,011
	pushj 17,dsys_run
	move 010,1
	camn 011,[dsh_transient_v43]
	jrst %L503
	move 1,011
	pushj 17,dsh_heap_free
%L503:
	jumpge 010,%L507
	move 1,012
	movei 2,dsh_transient_v43
	movei 3,022
	pushj 17,dsh_s6_pack
	jumpn 1,%L508
	movei 1,dsh_transient_v43
	movei 2,0777764(017)
	pushj 17,dsys_stat
	movei 4,0176
	jumpe 1,%L494
%L508:
	movei 4,0177
	jrst %L494
%L507:
	skipn 0777747(017)
	jrst %L516
	move 6,0777747(017)
	movem 010,(6)
%L516:
	movei 4,0
%L494:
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
	jumpn 1,%L517
	skipn (010)
	jrst %L519
	move 2,(010)
	subi 2,1
	move 1,010
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L519
	move 1,010
	movei 2,057
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L517
%L519:
	move 1,010
	move 2,0777776(017)
	pushj 17,dsh_s6_append_s6
	move 4,1
%L517:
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
	jrst %L537
%L535:
	camn 010,(011)
	jrst %L529
	move 1,011
	move 2,010
	pushj 17,dsh_s6_get
	caie 1,072
	jrst %L527
%L529:
	movei 013,0777760(017)
	move 6,0777747(017)
	movem 6,(017)
	move 1,013
	move 2,011
	move 3,012
	move 4,010
	pushj 17,dsh_make_path
	movei 4,2
	jumpn 1,%L524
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
	jrst %L524
	move 012,010
	addi 012,1
%L527:
	addi 010,1
	camg 010,(011)
	jrst %L535
%L537:
	movei 4,0177
%L524:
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
	jrst %L548
%L544:
	move 1,011
	move 2,010
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L549
	addi 010,1
	camge 010,(011)
	jrst %L544
%L548:
	move 1,012
	pushj 17,dsh_path_value
	move 2,1
	movei 1,0177
	jumpe 2,%L538
	jrst %L546
%L549:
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
%L546:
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

dsh_tty_give:
	push 017,010
	push 017,011
	move 010,1
	move 011,2
	movei 1,027
	move 2,3
	pushj 17,dsys_procctl
	skipn 0136(010)
	jrst %L550
	movei 1,014
	move 2,011
	pop 017,011
	pop 017,010
	jrst dsys_procctl
%L550:
	pop 017,011
	pop 017,010
	popj 17,

dsh_tty_take:
	push 017,010
	move 010,1
	skipn 0136(1)
	jrst %L553
	movei 1,014
	move 2,0135(010)
	pushj 17,dsys_procctl
%L553:
	skipn 0137(010)
	jrst %L552
	movei 1,027
	movei 2,0
	pop 017,010
	jrst dsys_procctl
%L552:
	pop 017,010
	popj 17,

dsh_tty_mode:
	movei 1,026
	movei 2,0
	pushj 17,dsys_procctl
	move 4,1
	andi 4,7
	jumpge 1,%L557
	movei 4,017
%L557:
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
	jumpn 1,%L558
	skipn 0137(012)
	jrst %L561
	move 1,012
	move 2,(011)
	movei 3,7
	pushj 17,dsh_tty_give
%L561:
	move 1,(011)
	movei 2,0777773(017)
	movei 3,0
	pushj 17,dsys_wait
	move 010,1
	movei 013,017
	came 1,(011)
	jrst %L563
	skipn 0136(012)
	jrst %L563
	pushj 17,dsh_tty_mode
	move 013,1
%L563:
	skipn 0137(012)
	jrst %L564
	move 1,012
	pushj 17,dsh_tty_take
%L564:
	movei 1,2
	came 010,(011)
	jrst %L558
	movei 1,0777773(017)
	ldb 011,[POINT 2,(1),17]
	caie 011,1
	jrst %L566
	hrrz 1,(1)
	jrst %L558
%L566:
	caie 011,2
	jrst %L567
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
	jrst %L558
%L567:
	movei 1,2
%L558:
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
	jrst %L580
%L579:
	caml 010,0777767(017)
	jrst %L573
	move 1,(017)
	move 2,010
	pushj 17,dsh_s6_get
	move 011,1
	caie 1,052
	jrst %L574
	move 1,014
	move 2,010
	pushj 17,dsh_mask_test
	jumpn 1,%L574
	move 016,010
	addi 010,1
	move 015,012
	jrst %L570
%L574:
	caie 011,077
	jrst %L577
	move 1,014
	move 2,010
	pushj 17,dsh_mask_test
	jumpe 1,%L576
%L577:
	move 1,013
	move 2,012
	pushj 17,dsh_s6_get
	came 011,1
	jrst %L573
%L576:
	addi 010,1
	aoja 012,%L570
%L573:
	movei 1,0
	jumpl 016,%L569
	move 010,016
	addi 010,1
	aos 012,015
%L570:
	camge 012,(013)
	jrst %L579
	jrst %L580
%L584:
	addi 010,1
%L580:
	caml 010,0777767(017)
	jrst %L581
	move 1,(017)
	move 2,010
	pushj 17,dsh_s6_get
	caie 1,052
	jrst %L581
	move 1,014
	move 2,010
	pushj 17,dsh_mask_test
	jumpe 1,%L584
%L581:
	came 010,0777767(017)
	tdza 1,1
	movei 1,1
%L569:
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
	add 017,[023,,023]
	movem 016,0777756(017)
	movei 0,0777757(017)
	hrli 0,010
	blt 0,0777764(017)
	move 012,1
	move 013,2
	move 014,3
	movei 3,0
	skipn 3(2)
	jrst %L590
	move 011,4(2)
	move 6,(011)
	caie 6,5
	jrst %L593
	move 4,1(011)
	lsh 4,-6
	camn 4,[04154514163]
	jrst %L590
%L593:
	move 1,012
	move 2,011
	pushj 17,dsh_alias_find
	move 010,1
	movei 3,0
	cain 1,010
	jrst %L590
	add 012,1
	move 1,0100(012)
	pushj 17,dsh_alias_value
	move 011,1
	move 1,013
	movei 2,0
	pushj 17,dsh_argv_erase
	skipg 3(013)
	jrst %L638
	move 3,014
	move 010,3(013)
%L606:
	move 4,3(3)
	move 6,2(3)
	movem 6,(3)
	movem 4,1(3)
	addi 3,2
	sojn 010,%L606	; decrement_and_branch_until_zero
%L638:
	setzb 015,010
	caml 010,(011)
	jrst %L640
	move 012,014
%L634:
	movei 016,0777765(017)
	move 1,016
	pushj 17,dsh_s6_clear
	caml 015,(011)
	jrst %L613
%L619:
	move 2,015
	addi 015,1
	move 1,011
	pushj 17,dsh_record_get
	move 2,1
	cain 1,040
	jrst %L613
	move 1,016
	pushj 17,dsh_s6_append
	seto 3,
	jumpn 1,%L590
	camge 015,(011)
	jrst %L619
%L613:
	skipn 0777765(017)
	jrst %L607
	move 1,013
	move 2,010
	movei 3,0777765(017)
	pushj 17,dsh_argv_insert
	seto 3,
	jumpn 1,%L590
	move 2,3(013)
	subi 2,1
	camg 2,010
	jrst %L643
	move 1,2
	lsh 1,1
	add 1,014
%L631:
	move 4,2
	lsh 4,1
	subi 014,2
	add 4,014
	addi 014,2
	move 3,1(4)
	move 4,(4)
	movem 4,(1)
	movem 3,1(1)
	subi 1,2
	subi 2,1
	camle 2,010
	jrst %L631
%L643:
	move 1,012
	addi 012,2
	addi 010,1
	pushj 17,dsh_mask_clear
%L607:
	camge 015,(011)
	jrst %L634
%L640:
	skipe 3,010
	movei 3,1
	subi 3,1
%L590:
	move 1,3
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
	jrst %L655
%L653:
	move 1,010
	move 2,011
	pushj 17,dsh_record_get
	cain 1,052
	jrst %L652
	caie 1,077
	jrst %L649
%L652:
	move 1,012
	move 2,011
	pushj 17,dsh_mask_test
	movei 4,1
	jumpe 1,%L646
%L649:
	addi 011,1
	hrrz 4,(010)
	move 3,011
	tlc 3,0400000
	tlc 4,0400000
	camge 3,4
	jrst %L653
%L655:
	movei 4,0
%L646:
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
	jrst %L657
	movei 4,(010)
	hrl 4,2
	blt 4,013(010)
%L657:
	skipn 4,(1)
	jrst %L659
	caie 4,1
	jrst %L660
	movei 2,0
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L659
%L660:
	move 1,010
	movei 2,057
	pushj 17,dsh_s6_append
	jumpn 1,%L661
%L659:
	move 1,010
	move 2,011
	pop 017,011
	pop 017,010
	jrst dsh_s6_append_s6
%L661:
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
%L665:
	jrst %L666
%L670:
	addi 011,1
%L666:
	caml 011,(012)
	jrst %L733
	move 1,012
	move 2,011
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L670
	camge 011,(012)
	jrst %L671
%L733:
	skipn 0777660(017)
	jrst %L672
	movei 010,0777752(017)
	move 1,014
	move 2,010
	movei 3,022
	pushj 17,dsh_s6_pack
	jumpn 1,%L739
	move 1,010
	movei 2,0777743(017)
	pushj 17,dsys_stat
	jumpn 1,%L739
%L672:
	move 1,0777657(017)
	move 6,0777656(017)
	move 2,(6)
	move 3,014
	pushj 17,dsh_argv_insert
	seto 4,
	jumpn 1,%L662
	move 6,0777656(017)
	aos (6)
	jrst %L739
%L671:
	move 016,011
	movei 010,0
	caml 011,(012)
	jrst %L680
%L685:
	move 1,012
	move 2,011
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L680
	cain 1,052
	jrst %L684
	caie 1,077
	jrst %L683
%L684:
	move 1,0777774(017)
	move 2,011
	pushj 17,dsh_mask_test
	jumpn 1,%L683
	movei 010,1
%L683:
	addi 011,1
	camge 011,(012)
	jrst %L685
%L680:
	jumpn 010,%L686
	skipn 4,0777721(017)
	jrst %L687
	caie 4,1
	jrst %L688
	movei 1,0777721(017)
	movei 2,0
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L687
%L688:
	movei 1,0777721(017)
	movei 2,057
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L662
%L687:
	move 010,016
	caml 016,011
	jrst %L666
%L698:
	move 1,012
	move 2,010
	pushj 17,dsh_s6_get
	move 2,1
	movei 1,0777721(017)
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L662
	addi 010,1
	camge 010,011
	jrst %L698
	jrst %L666
%L686:
	skipe (014)
	jrst %L699
	movei 6,1
	movem 6,0777752(017)
	movsi 6,0160000
	movem 6,0777753(017)
	jrst %L700
%L699:
	move 1,014
	movei 2,0777752(017)
	movei 3,022
	pushj 17,dsh_s6_pack
	movei 4,0
	jumpn 1,%L662
%L700:
	movei 6,0777752(017)
	movem 6,0777775(017)
	move 1,6
	movei 2,0
	pushj 17,dsys_open
	move 013,1
	movei 4,0
	jumpl 1,%L662
%L705:
	move 1,013
	movei 2,0777735(017)
	pushj 17,dsys_dirread
	jumple 1,%L706
	move 4,0777735(017)
	cail 4,0
	cail 4,031
	jrst %L705
	movem 4,0777752(017)
	movei 010,0
%L715:
	movei 3,0777671(017)
	add 3,010
	move 4,045(3)
	movem 4,062(3)
	addi 010,1
	caig 010,3
	jrst %L715
	movei 010,0777705(017)
	move 1,010
	move 2,0777775(017)
	pushj 17,dsh_s6_from_counted
	jumpn 1,%L705
	movem 011,(017)
	move 1,010
	move 2,012
	move 3,0777774(017)
	move 4,016
	pushj 17,dsh_wild_match
	jumpe 1,%L705
	movei 015,0777671(017)
	move 1,015
	move 2,014
	move 3,010
	pushj 17,dsh_path_join
	jumpn 1,%L724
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
	jumpe 1,%L705
%L724:
	move 1,013
	pushj 17,dsys_close
	seto 4,
	jrst %L662
%L706:
	move 1,013
	pushj 17,dsys_close
%L739:
	movei 4,0
%L662:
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
	jrst %L779
	move 012,2
	move 015,2
%L777:
	move 4,011
	add 4,0777772(017)
	move 1,4(4)
	move 2,012
	pushj 17,dsh_has_wild
	jumpn 1,%L745
	aos 0777772(017)
	jrst %L743
%L745:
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
	jrst %L756
	move 1,016
	movei 2,0
	pushj 17,dsh_s6_get
	caie 1,057
	jrst %L756
	move 1,013
	movei 2,057
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L740
	movei 6,1
	movem 6,0777775(017)
%L756:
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
	jumpn 1,%L740
	move 2,(010)
	came 2,014
	jrst %L743
	move 1,011
	move 3,016
	pushj 17,dsh_argv_insert
	seto 4,
	jumpn 1,%L740
	aos (010)
%L743:
	addi 015,2
	addi 012,2
	aos 6,0777773(017)
	camge 6,0777774(017)
	jrst %L777
%L779:
	movei 4,0
%L740:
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
	jumpl 1,%L781
	movei 2,0
	pushj 17,dsys_dup2
	move 1,011
	pushj 17,dsys_close
%L781:
	jumpl 010,%L780
	move 1,010
	movei 2,1
	pushj 17,dsys_dup2
	move 1,010
	pop 017,011
	pop 017,010
	jrst dsys_close
%L780:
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
	jumpe 1,%L784
	movei 1,0
	pushj 17,dsys_dup
	movem 1,(011)
	jumpl 1,%L787
	move 1,012
	movei 2,0
	pushj 17,dsys_dup2
	jumpl 1,%L787
%L784:
	cain 013,1
	jrst %L788
	movei 1,1
	pushj 17,dsys_dup
	movem 1,(010)
	jumpl 1,%L787
	move 1,013
	movei 2,1
	pushj 17,dsys_dup2
	jumpl 1,%L787
%L788:
	movei 1,0
	jrst %L783
%L787:
	move 1,(011)
	move 2,(010)
	pushj 17,dsh_builtin_fds_restore
	setom (010)
	setom (011)
	seto 1,
%L783:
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
	jrst %L793
	move 1,2
	movei 2,dsh_transient_v43
	pushj 17,dsh_plain_record
	movei 1,dsh_transient_v43
	movei 2,0
	pushj 17,dsys_open
	move 011,1
	seto 1,
	jumpl 011,%L792
	move 1,010
	pushj 17,dsh_record_words
	add 010,1
%L793:
	trnn 013,2
	jrst %L802
	move 1,010
	movei 2,dsh_transient_v43
	pushj 17,dsh_plain_record
	movei 2,015
	trnn 013,4
	movei 2,031
	movei 1,dsh_transient_v43
	pushj 17,dsys_open
	move 012,1
	jumpge 1,%L802
	camn 011,014
	jrst %L812
	move 1,011
	pushj 17,dsys_close
%L812:
	seto 1,
	jrst %L792
%L802:
	movem 011,@0777772(017)
	movem 012,@0777771(017)
	movei 1,0
%L792:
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
	jrst %L814
	came 4,2
	pushj 17,dsys_close
%L814:
	trnn 010,2
	jrst %L813
	camn 012,011
	jrst %L813
	move 1,012
	pushj 17,dsys_close
%L813:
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
	jumpe 2,%L822
	movei 6,capture%4
	movem 6,0777772(017)
	movem 2,0777773(017)
	movei 6,3
	jrst %L823
%L822:
	movei 6,2
%L823:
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
	jrst %L862
	move 4,(2)
	lsh 4,-027
	jumpn 4,%L862
	movei 011,0777762(017)
	move 2,011
	pushj 17,dsh_plain_record
	pushj 17,dsys_pipe
	movei 3,2
	camn 1,[-1]
	jrst %L825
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
	jumpe 011,%L833
	move 1,012
	pushj 17,dsys_close
	move 3,011
	jrst %L825
%L833:
	move 1,013
	pushj 17,dsh_s6_clear
	setzb 010,011
	movei 014,0777737(017)
	move 1,014
	move 2,012
	pushj 17,u_text_open_fd
	jrst %L836
%L855:
	jumpn 010,%L836
	jumpe 011,%L845
%L849:
	move 1,013
	movei 2,040
	pushj 17,dsh_s6_append
	jumpe 1,%L848
	movei 010,1
%L848:
	soje 011,%L845	; decrement_and_branch_until_zero
	jumpe 010,%L849
	jrst %L850
%L845:
	jumpn 010,%L850
	move 1,013
	move 2,012
	pushj 17,dsh_s6_append_record
	jumpe 1,%L850
	movei 010,1
%L850:
	addi 011,1
%L836:
	movei 012,0777762(017)
	move 1,014
	move 2,012
	movei 3,014
	pushj 17,u_text_gets6
	jumpge 1,%L855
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
	jrst %L862
	jumpn 010,%L862
	movei 3,0777777(017)
	ldb 4,[POINT 2,(3),17]
	caie 4,1
	jrst %L862
	hrrz 4,(3)
	movei 3,0
	jumpe 4,%L825
%L862:
	movei 3,2
%L825:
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
	jrst %L864
	movei 011,0
	caml 011,013
	jrst %L904
%L895:
	trnn 012,010
	jrst %L871
	move 4,012
	lsh 4,-010
	andi 4,037
	came 011,4
	jrst %L871
	move 1,015
	move 2,010
	movei 3,0777765(017)
	pushj 17,dsh_capture_subst
	jumpn 1,%L906
	movei 1,0777705(017)
	move 4,011
	lsh 4,1
	add 1,4
	pushj 17,dsh_mask_clear
	jrst %L879
%L871:
	movei 4,0777705(017)
	move 3,011
	lsh 3,1
	add 4,3
	move 1,015
	move 2,010
	movei 3,0777765(017)
	pushj 17,dsh_expand_record
	jumpn 1,%L906
%L879:
	move 1,010
	pushj 17,dsh_record_words
	add 010,1
	move 1,014
	move 2,3(014)
	movei 3,0777765(017)
	pushj 17,dsh_argv_insert
	seto 4,
	jumpn 1,%L864
	addi 011,1
	camge 011,013
	jrst %L895
%L904:
	movem 010,(016)
	movei 010,0777705(017)
	move 1,015
	move 2,014
	move 3,010
	pushj 17,dsh_alias_expand
	seto 4,
	jumpn 1,%L864
	jrst %L896
%L906:
	seto 4,
	jrst %L864
%L896:
	move 1,014
	move 2,010
	pushj 17,dsh_glob_argv
	move 4,1
%L864:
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
	jumpn 4,%L909
	movei 1,0176
	jumpn 010,%L926
	movei 1,0
	jrst %L926
%L909:
	movei 014,0777752(017)
	move 1,014
	move 6,0777741(017)
	move 2,(6)
	pushj 17,dsh_s6_from_counted
	movei 4,2
	jumpn 1,%L908
	move 1,014
	pushj 17,dsh_builtin_id
	move 011,1
	came 1,[-1]
	jrst %L917
	move 1,014
	pushj 17,dsh_find_function
	move 2,1
	jumpe 1,%L920
	movei 4,0176
	jumpn 010,%L908
	move 1,013
	move 3,012
	move 4,0777741(017)
	pushj 17,dsh_exec_function
	jrst %L926
%L920:
	caie 012,1
	jrst %L917
	move 1,014
	pushj 17,dsh_find_equal
	move 3,1
	jumple 1,%L917
	jumpn 010,%L925
	move 1,013
	move 2,014
	movei 4,0
	pushj 17,dsh_assign_pair
	jrst %L926
%L925:
	movei 1,0176
%L926:
	move 4,1
	jrst %L908
%L917:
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
	jumpn 1,%L908
	jumpe 010,%L932
	movei 010,0176
	came 011,[-1]
	jrst %L937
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
	jrst %L956
%L932:
	move 1,(015)
	move 2,(016)
	movei 3,0777770(017)
	movei 4,0777771(017)
	pushj 17,dsh_builtin_fds
	movei 010,2
	jumpn 1,%L941
	seto 010,
	camn 011,[-1]
	jrst %L943
	cail 011,010
	cail 011,012
	jrst %L944
	move 1,013
	move 2,012
	move 3,0777741(017)
	pushj 17,dsh_builtin_source
	jrst %L955
%L944:
	move 1,013
	move 2,012
	move 3,0777741(017)
	move 4,011
	pushj 17,dsh_builtin_counted
%L955:
	move 010,1
%L943:
	movei 4,0777770(017)
	move 1,(4)
	movei 4,0777771(017)
	move 2,(4)
	pushj 17,dsh_builtin_fds_restore
%L941:
	jumpge 010,%L937
	move 015,(015)
	movem 015,(017)
	move 016,(016)
	movem 016,0777777(017)
	move 1,013
	move 2,012
	move 3,0777741(017)
	move 4,014
	pushj 17,dsh_run_external
%L956:
	move 010,1
%L937:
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
	jrst %L949
	movei 1,2
	move 2,[POINT 9,%LLC0,8]
	pushj 17,u_puts
	movei 1,2
	movei 2,0777752(017)
	pushj 17,dsh_s6_put
	movei 1,2
	pushj 17,u_crlf
%L949:
	move 4,010
%L908:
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
	jumpn 1,%L962
	move 4,011
	addi 4,034
	move 1,0777705(017)
	camn 1,4
	jrst %L963
	move 2,0777706(017)
	pushj 17,dsh_heap_trim
%L963:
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
%L962:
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
%L994:
	move 010,(4)
	addi 4,1
	jumpe 010,%L990
	move 6,(010)
	came 6,015
	jrst %L988
	jrst %L987
%L990:
	jumpge 3,%L988
	move 3,013
%L988:
	addi 013,1
	caig 013,3
	jrst %L994
%L987:
	caie 013,4
	jrst %L995
	seto 1,
	jumpl 3,%L985
	move 013,3
	movei 1,020
	pushj 17,dsh_heap_alloc
	move 010,1
	seto 1,
	jumpe 010,%L985
	move 4,012
	add 4,013
	movem 010,0110(4)
	aos 0145(012)
	hrrz 011,0145(012)
	jumpn 014,%L1001
	move 1,010
	addi 1,4
	pushj 17,dsh_s6_clear
	jrst %L1001
%L995:
	move 1,010
	pushj 17,dsh_job_serial
	move 011,1
%L1001:
	jumpn 011,%L1003
	aos 0145(012)
	hrrz 011,0145(012)
%L1003:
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
	jumpe 014,%L1004
	move 1,010
	addi 1,4
	move 2,014
	pushj 17,dsh_s6_copy
%L1004:
	move 1,013
%L985:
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
	jumpe 4,%L1019
%L1017:
	move 1,012
	iori 1,0400
	movei 2,0777774(017)
	movei 3,0
	pushj 17,dsys_wait
	movei 4,2
	jumpl 1,%L1007
	movei 3,0777774(017)
	ldb 4,[POINT 2,(3),17]
	caie 4,1
	jrst %L1013
	subi 010,1
	came 1,013
	jrst %L1008
	hrrz 011,(3)
	jrst %L1008
%L1013:
	caie 4,2
	jrst %L1008
	skipn 0777764(017)
	jrst %L1016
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
	jumpl 1,%L1007
%L1016:
	movei 4,1
	jrst %L1007
%L1008:
	jumpn 010,%L1017
%L1019:
	move 4,011
%L1007:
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
	jrst %L1020
	setzm 0777776(017)
	caie 2,2
	jrst %L1022
	move 1,3
	movei 2,0
	pushj 17,dsh_record_get
	caie 1,045
	jrst %L1023
	move 1,010
	movei 2,1
	movei 3,0777776(017)
	pushj 17,dsh_parse_uint
	jumpn 1,%L1025
	movei 3,0777776(017)
	skipn 4,(3)
	jrst %L1025
	cail 4,0
	cail 4,5
	trna
	jrst %L1024
%L1025:
	hrroi 4,0777776
	jrst %L1020
%L1024:
	move 011,(3)
	subi 011,1
	move 015,4
	jrst %L1022
%L1023:
	move 1,010
	movei 2,0
	movei 3,0777776(017)
	pushj 17,dsh_parse_uint
	hrroi 4,0777776
	jumpn 1,%L1020
	jrst %L1028
%L1047:
	move 4,010
	jrst %L1020
%L1028:
	movei 6,1
	movem 6,(017)
%L1022:
	seto 013,
	movei 016,0
	move 010,011
	caml 011,015
	jrst %L1046
	add 012,011
	addi 012,0110
%L1044:
	move 011,(012)
	addi 012,1
	jumpe 011,%L1032
	skipn (017)
	jrst %L1034
	movei 4,0777776(017)
	move 6,(011)
	came 6,(4)
	jrst %L1032
%L1034:
	move 1,011
	pushj 17,dsh_job_state
	skipe 0777765(017)
	jrst %L1039
	cain 1,2
	jrst %L1032
%L1039:
	skipn 0777777(017)
	jrst %L1037
	caie 1,1
	jrst %L1032
%L1037:
	cain 014,2
	jrst %L1047
	move 1,011
	pushj 17,dsh_job_serial
	jumpl 013,%L1043
	camg 1,016
	jrst %L1032
%L1043:
	move 013,010
	move 016,1
%L1032:
	addi 010,1
	camge 010,015
	jrst %L1044
%L1046:
	move 4,013
%L1020:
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
	jrst %L1048
%L1050:
	move 1,(010)
	iori 1,0400
	movei 2,(017)
	movei 3,1
	pushj 17,dsys_wait
	jumple 1,%L1048
	movei 3,(017)
	ldb 4,[POINT 2,(3),17]
	caie 4,1
	jrst %L1056
	skipe 2(010)
	sos 2(010)
	came 1,1(010)
	jrst %L1058
	hrrz 2,(3)
	move 1,010
	pushj 17,dsh_job_set_status
%L1058:
	skipe 2(010)
	jrst %L1050
	move 1,010
	movei 2,2
	pushj 17,dsh_job_set_state
	jrst %L1048
%L1056:
	caie 4,2
	jrst %L1061
	move 1,010
	movei 2,1
	jrst %L1064
%L1061:
	caie 4,3
	jrst %L1050
	move 1,010
	movei 2,0
%L1064:
	pushj 17,dsh_job_set_state
	jrst %L1050
%L1048:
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
	jrst %L1065
	movei 011,0
%L1071:
	move 1,014
	move 2,011
	pushj 17,dsh_job_poll_one
	addi 011,1
	caig 011,3
	jrst %L1071
	movei 011,0
	move 013,014
	addi 013,0110
%L1116:
	move 010,(013)
	addi 013,1
	jumpe 010,%L1074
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
	jrst %L1095
	move 2,[POINT 9,%LLC1,8]
	caie 012,2
	move 2,[POINT 9,%LLC2,8]
%L1095:
	movei 1,1
	pushj 17,u_puts
	caie 012,2
	jrst %L1107
	movei 1,1
	movei 2,040
	pushj 17,u_putc
	move 1,010
	pushj 17,dsh_job_status
	move 2,1
	movei 1,1
	pushj 17,u_put_uint
%L1107:
	skipn 4(010)
	jrst %L1110
	movei 1,1
	movei 2,040
	pushj 17,u_putc
	addi 010,4
	movei 1,1
	move 2,010
	pushj 17,dsh_s6_put
%L1110:
	movei 1,1
	pushj 17,u_crlf
	caie 012,2
	jrst %L1074
	move 1,014
	move 2,011
	pushj 17,dsh_job_release
%L1074:
	addi 011,1
	caig 011,3
	jrst %L1116
	movei 1,0
%L1065:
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
	jrst %L1121
	pushj 17,dsh_job_poll_one
	move 1,010
	pushj 17,dsh_job_state
	caie 1,2
	jrst %L1123
	move 1,010
	pushj 17,dsh_job_status
	move 013,1
	jrst %L1146
%L1123:
	jumpe 012,%L1128
	skipn 0136(011)
	jrst %L1128
	move 1,010
	pushj 17,dsh_job_tty_mode
	move 3,1
	cain 1,017
	movei 3,7
	move 1,011
	move 2,(010)
	pushj 17,dsh_tty_give
%L1128:
	move 1,010
	pushj 17,dsh_job_state
	caie 1,1
	jrst %L1132
	movei 3,1
	jumpe 012,%L1121
%L1132:
	move 1,010
	pushj 17,dsh_job_state
	caie 1,1
	jrst %L1135
	move 2,(010)
	andi 2,0377
	iori 2,02000
	movei 1,7
	pushj 17,dsys_procctl
	jumpge 1,%L1138
	jumpe 012,%L1139
	skipn 0136(011)
	jrst %L1139
	move 1,011
	pushj 17,dsh_tty_take
%L1139:
	movei 3,1
	jrst %L1121
%L1138:
	move 1,010
	movei 2,0
	pushj 17,dsh_job_set_state
%L1135:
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
	jumpe 012,%L1141
	skipn 0136(011)
	jrst %L1141
	pushj 17,dsh_tty_mode
	move 012,1
	cain 1,017
	jrst %L1142
	move 1,010
	pushj 17,dsh_job_state
	caie 1,1
	jrst %L1142
	move 1,010
	move 2,012
	pushj 17,dsh_job_set_tty
%L1142:
	move 1,011
	pushj 17,dsh_tty_take
%L1141:
	caie 013,1
	jrst %L1146
	move 1,010
	pushj 17,dsh_job_state
	cain 1,1
	jrst %L1145
%L1146:
	move 1,011
	move 2,014
	pushj 17,dsh_job_release
%L1145:
	move 3,013
%L1121:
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
	jrst %L1149
	caie 010,014
	jrst %L1151
	caie 2,1
	jrst %L1151
	setzb 1,012
	move 010,011
	addi 010,0110
%L1157:
	move 4,(010)
	addi 010,1
	jumpe 4,%L1154
	move 1,011
	move 2,012
	movei 3,0
	pushj 17,dsh_wait_job_slot
%L1154:
	addi 012,1
	move 4,1
	cail 012,0
	cail 012,4
	jrst %L1149
	jrst %L1157
%L1151:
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
	jrst %L1149
	movei 4,1
	jumpl 1,%L1149
	cain 010,016
	jrst %L1160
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
%L1160:
	add 011,1
	move 010,0110(011)
	move 2,(010)
	andi 2,0377
	iori 2,02000
	movei 1,7
	pushj 17,dsys_procctl
	movei 4,1
	jumpl 1,%L1149
	move 1,010
	movei 2,0
	pushj 17,dsh_job_set_state
	movei 4,0
%L1149:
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
	jrst %L1165
	movei 2,0
	pushj 17,pf62_child
	move 2,011
	move 3,010
	pushj 17,dsh_pipeline_collect
	jumpn 1,%L1170
	move 1,012
	movei 2,1
	pushj 17,pf62_child
	move 2,011
	move 3,010
	pushj 17,dsh_pipeline_collect
	movei 4,0
	jumpe 1,%L1164
	jrst %L1170
%L1165:
	caie 4,1
	jrst %L1170
	move 4,(3)
	cail 4,0
	cail 4,010
	trna
	jrst %L1169
%L1170:
	seto 4,
	jrst %L1164
%L1169:
	add 011,4
	movem 1,(011)
	aos (3)
	movei 4,0
%L1164:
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
	jrst %L1172
	move 6,(010)
	caile 6,077
	jrst %L1172
%L1188:
	jumpe 012,%L1178
	move 1,010
	movei 2,040
	pushj 17,dsh_s6_append
	jumpn 1,%L1172
	move 1,010
	movei 2,041
	pushj 17,dsh_s6_append
	jumpn 1,%L1172
	move 1,010
	movei 2,040
	pushj 17,dsh_s6_append
	jumpn 1,%L1172
%L1178:
	move 2,(011)
	addi 011,1
	ldb 4,[POINT 10,(2),30]
	addi 2,1
	sub 2,4
	move 1,010
	pushj 17,dsh_s6_append_record
	jumpn 1,%L1172
	addi 012,1
	caml 012,013
	jrst %L1172
	move 6,(010)
	caig 6,077
	jrst %L1188
%L1172:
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
	jumpge 1,%L1192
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
	jrst %L1191
%L1192:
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
%L1191:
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
	jrst %L1198
	caie 3,017
	jrst %L1197
%L1198:
	lsh 4,-031
	trnn 4,1
	subi 1,1
%L1197:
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
	jrst %L1199
	subi 011,1
	sos 4,1
	tlc 4,0400000
	camg 4,010
	jrst %L1207
%L1205:
	ldb 4,[POINT 10,(011),30]
	sub 011,4
	sos 4,1
	tlc 4,0400000
	camle 4,010
	jrst %L1205
%L1207:
	move 3,011
%L1199:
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
	jumpe 2,%L1252
	skipn (4)
	jrst %L1252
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
	jrst %L1252
	skipn 1,shape(015)
	jrst %L1252
	move 4,014
	lsh 4,-042
	jumpn 4,%L1252
	move 4,014
	lsh 4,-5
	andi 4,01777
	came 4,2
	jrst %L1252
	caile 012,030
	jrst %L1252
	movei 7,017
	came 015,7
	tdza 3,3
	movei 3,1
	skipe 4,6
	movei 4,1
	came 3,4
	jrst %L1252
	trnn 1,4
	jrst %L1214
	jumpn 012,%L1215
	jrst %L1252
%L1214:
	jumpn 012,%L1252
%L1215:
	trnn 1,010
	jrst %L1212
	caie 012,1
	jrst %L1252
%L1212:
	caie 015,1
	jrst %L1216
	move 4,013
	andi 4,6
	cain 4,4
	jrst %L1252
	trnn 013,010
	jrst %L1219
	move 4,013
	ash 4,-4
	caml 4,012
	jrst %L1252
	jrst %L1217
%L1219:
	move 4,013
	ash 4,-4
	jumpn 4,%L1252
%L1217:
	move 4,013
	andi 4,1
	add 012,4
	move 4,013
	lsh 4,-1
	andi 4,1
	add 012,4
	jrst %L1221
%L1216:
	cain 015,7
	jrst %L1225
	caie 015,017
	jrst %L1223
%L1225:
	cail 013,0
	cail 013,2
	jrst %L1252
	jrst %L1221
%L1223:
	jumpn 013,%L1252
%L1221:
	move 010,2
	subi 010,1
	move 1,014
	pushj 17,children
	move 011,1
	jumpe 1,%L1259
%L1241:
	subi 011,1
	jumpe 010,%L1252
	move 4,0777777(017)
	add 4,010
	ldb 2,[POINT 10,(4),30]
	jumpe 2,%L1252
	camle 2,010
	jrst %L1252
	sub 010,2
	move 1,0777775(017)
	add 1,010
	movei 3,0
	cain 015,016
	jrst %L1240
	caie 015,017
	jrst %L1239
	cain 011,1
%L1240:
	movei 3,1
%L1239:
	move 6,0777764(017)
	movem 6,(017)
	move 4,016
	pushj 17,check
	seto 2,
	jumpn 1,%L1208
	jumpn 011,%L1241
%L1259:
	move 3,014
	lsh 3,-017
	andi 3,037
	move 4,0777776(017)
	sub 4,(016)
	addi 4,1
	seto 2,
	came 3,4
	jrst %L1208
	move 011,0777775(017)
	movei 014,0
	caml 014,012
	jrst %L1261
%L1255:
	jumpe 010,%L1252
	move 7,0777764(017)
	skipn (7)
	jrst %L1252
	move 6,0777764(017)
	sos (6)
	hrrz 4,(011)
	cail 4,0
	cail 4,0101
	jrst %L1252
	move 3,(011)
	ldb 4,[POINT 4,3,17]
	caie 4,1
	jrst %L1252
	lsh 3,-027
	cail 3,0
	cail 3,020
	jrst %L1252
	caie 015,1
	jrst %L1251
	trnn 013,010
	jrst %L1251
	move 4,013
	ash 4,-4
	came 014,4
	jrst %L1251
	move 4,(011)
	and 4,[020000000]
	jumpn 4,%L1252
	jumpe 3,%L1251
%L1252:
	seto 2,
	jrst %L1208
%L1251:
	move 1,011
	pushj 17,dsh_record_words
	camle 1,010
	jrst %L1252
	sub 010,1
	add 011,1
	addi 014,1
	camge 014,012
	jrst %L1255
%L1261:
	skipe 010
	tdza 4,4
	movei 4,1
	move 2,4
	subi 2,1
%L1208:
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
	jumpe 1,%L1267
	jumpe 2,%L1267
	cail 2,0
	cail 2,01021
	trna
	jrst %L1266
%L1267:
	seto 1,
	jrst %L1265
%L1266:
	movei 4,0777776(017)
	movem 4,(017)
	movei 3,0
	movei 4,0777777(017)
	pushj 17,check
%L1265:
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
	jrst %L1278
%L1276:
	move 1,010
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,011
	pushj 17,ir60_run_records
	skipe 0140(011)
	jrst %L1270
	move 1,010
	movei 2,1
	pushj 17,pf62_child
	move 010,1
	move 4,(1)
	andi 4,037
	cain 4,2
	jrst %L1276
%L1278:
	ldb 4,[POINT 5,(010),20]
	movem 4,dsh_nodes_active
	move 1,011
	move 2,010
	pushj 17,dsh_exec_node
	setzm dsh_nodes_active
%L1270:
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
	jumpe 3,%L1290
%L1288:
	jumpe 013,%L1283
	move 1,012
	move 2,011
	move 3,010
	pushj 17,dsys_write_words
	jrst %L1284
%L1283:
	move 1,012
	move 2,011
	move 3,010
	pushj 17,dsys_read_words
%L1284:
	jumple 1,%L1286
	move 3,1
	tlc 3,0400000
	move 4,010
	tlc 4,0400000
	camg 3,4
	jrst %L1285
%L1286:
	seto 1,
	jrst %L1279
%L1285:
	add 011,1
	sub 010,1
	jumpn 010,%L1288
%L1290:
	movei 1,0
%L1279:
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
	jumpn 1,%L1293
	movei 4,0777777(017)
	skipn 010,(4)
	jrst %L1293
	cail 010,0
	cail 010,01021
	trna
	jrst %L1292
%L1293:
	movei 1,2
	jrst %L1291
%L1292:
	move 1,010
	pushj 17,dsh_heap_alloc
	move 011,1
	movei 1,2
	jumpe 011,%L1291
	movei 1,0
	move 2,011
	move 3,010
	movei 4,0
	pushj 17,ir59_transfer
	jumpn 1,%L1297
	movei 2,(017)
	movei 3,1
	pushj 17,dsys_read_words
	jumpn 1,%L1297
	move 1,011
	move 2,010
	pushj 17,pf62_validate
	jumpn 1,%L1297
	add 010,011
	subi 010,1
	move 1,012
	move 2,010
	pushj 17,ir60_run_records
	move 013,1
%L1297:
	move 1,011
	pushj 17,dsh_heap_free
	move 1,013
%L1291:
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
	jrst %L1306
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
	jumpe 011,%L1311
	move 1,013
	pushj 17,dsys_close
	move 4,011
	jrst %L1306
%L1311:
	move 1,013
	movei 2,0777777(017)
	movei 3,1
	movei 4,1
	pushj 17,ir59_transfer
	move 011,1
	jumpn 1,%L1314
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
%L1314:
	move 1,013
	pushj 17,dsys_close
	jumpe 011,%L1319
	move 1,014
	move 2,(015)
	move 3,2
	movei 4,1
	pushj 17,dsh_cancel_group
	movei 4,2
	jrst %L1306
%L1319:
	movem 016,(017)
	move 1,014
	move 2,(015)
	move 3,2
	movei 4,1
	pushj 17,dsh_publish_background
	move 4,1
%L1306:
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
	jumpn 1,%L1324
	movei 010,0777765(017)
	skipe 2,(010)
	jrst %L1323
%L1324:
	movei 1,0176
	jrst %L1322
%L1323:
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
	jrst %L1378
%L1352:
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
	jrst %L1341
	pushj 17,dsys_pipe
	camn 1,[-1]
	jrst %L1380
	hlrz 016,1
	hrrz 014,1
%L1341:
	move 3,0777770(017)
	caige 3,0
	movei 3,0
	move 6,014
	jumpge 014,%L1344
	movei 6,1
%L1344:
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
	jumpn 1,%L1343
	skipge (010)
	jrst %L1380
	skipge 0777770(017)
	jrst %L1348
	move 1,0777770(017)
	pushj 17,dsys_close
%L1348:
	jumpl 014,%L1349
	move 1,014
	pushj 17,dsys_close
%L1349:
	movem 016,0777770(017)
	jumpn 013,%L1350
	move 015,(010)
	skipe 0777767(017)
	jrst %L1350
	skipn 0137(011)
	jrst %L1350
	skipn 0136(011)
	jrst %L1350
	move 1,011
	move 2,015
	movei 3,7
	pushj 17,dsh_tty_give
%L1350:
	movei 4,0777766(017)
	move 4,(4)
	movem 4,0777771(017)
	move 013,0777773(017)
	move 6,0777774(017)
	camge 013,(6)
	jrst %L1352
%L1378:
	skipn 0777767(017)
	jrst %L1353
	move 7,0777772(017)
	movem 7,(017)
	move 1,011
	move 2,015
	move 3,0777771(017)
	movei 4,0777765(017)
	move 4,(4)
	pushj 17,dsh_publish_background
	jrst %L1322
%L1353:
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
	jrst %L1356
	movei 013,0
	move 4,011
	addi 4,0110
%L1370:
	move 010,(4)
	addi 4,1
	jumpe 010,%L1359
	move 7,(010)
	came 7,015
	jrst %L1359
	move 1,010
	addi 1,4
	move 2,0777772(017)
	pushj 17,dsh_s6_copy
	skipn 0137(011)
	jrst %L1356
	skipn 0136(011)
	jrst %L1356
	pushj 17,dsh_tty_mode
	move 2,1
	cain 1,017
	jrst %L1356
	move 1,010
	pushj 17,dsh_job_set_tty
	jrst %L1356
%L1359:
	addi 013,1
	caig 013,3
	jrst %L1370
%L1356:
	skipn 0137(011)
	jrst %L1376
	jrst %L1382
%L1380:
	movei 012,2
%L1343:
	skipge 0777770(017)
	jrst %L1372
	move 1,0777770(017)
	pushj 17,dsys_close
%L1372:
	jumpl 016,%L1373
	move 1,016
	pushj 17,dsys_close
%L1373:
	jumpl 014,%L1374
	move 1,014
	pushj 17,dsys_close
%L1374:
	jumpe 015,%L1375
	move 1,011
	move 2,015
	move 3,0777771(017)
	move 4,013
	pushj 17,dsh_cancel_group
%L1375:
	skipe 0777767(017)
	jrst %L1376
	skipn 0137(011)
	jrst %L1376
	skipn 0136(011)
	jrst %L1376
%L1382:
	move 1,011
	pushj 17,dsh_tty_take
%L1376:
	move 1,012
%L1322:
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
%L1384:
	move 1,011
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,010
	pushj 17,dsh_exec_node
	jumpn 013,%L1392
	jumpn 1,%L1383
	jrst %L1387
%L1392:
	jumpe 1,%L1383
%L1387:
	move 1,011
	movei 2,1
	pushj 17,pf62_child
	move 2,1
	move 1,010
	pushj 17,dsh_exec_node
	move 012,1
	skipe 0140(010)
	jrst %L1383
	skipn 0142(010)
	jrst %L1384
%L1383:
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
	jrst %L1393
%L1417:
	movei 013,0777751(017)
	move 1,012
	move 2,010
	move 3,013
	movei 4,0
	pushj 17,dsh_expand_record
	jumpn 1,%L1401
	move 1,012
	move 2,015
	move 3,013
	movei 4,0
	pushj 17,dsh_var_set
	jumpe 1,%L1400
%L1401:
	movei 1,2
	jrst %L1393
%L1400:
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
	jrst %L1393
	skipe 0142(012)
	jrst %L1393
	addi 014,1
	ldb 4,[POINT 5,(011),15]
	move 3,014
	tlc 3,0400000
	tlc 4,0400000
	camge 3,4
	jrst %L1417
%L1393:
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
	jrst %L1458
	move 1,2
	movei 2,0
	pushj 17,ir58_arg
	move 2,1
	movei 016,0777746(017)
	move 1,014
	move 3,016
	movei 4,0
	pushj 17,dsh_expand_record
	jumpe 1,%L1421
%L1458:
	seto 1,
	jrst %L1420
%L1459:
	move 1,010
	movei 2,0
	pushj 17,pf62_child
	movem 1,(015)
	jrst %L1460
%L1421:
	move 1,010
	movei 2,0
	pushj 17,pf62_child
	move 010,1
	jumpe 1,%L1454
%L1452:
	move 4,(010)
	andi 4,037
	caie 4,017
	jrst %L1458
	ldb 4,[POINT 10,(010),30]
	aos 011,010
	sub 011,4
	subi 010,1
	movei 012,0
	ldb 4,[POINT 5,(010),15]
	caml 012,4
	jrst %L1456
%L1451:
	movei 013,0777762(017)
	move 1,014
	move 2,011
	move 3,013
	movei 4,0777776(017)
	pushj 17,dsh_expand_record
	jumpn 1,%L1458
	move 6,0777762(017)
	movem 6,(017)
	move 1,016
	move 2,013
	movei 3,0777776(017)
	movei 4,0
	pushj 17,dsh_wild_match
	jumpn 1,%L1459
	move 1,011
	pushj 17,dsh_record_words
	add 011,1
	addi 012,1
	ldb 4,[POINT 5,(010),15]
	camge 012,4
	jrst %L1451
%L1456:
	move 1,010
	movei 2,1
	pushj 17,pf62_child
	move 010,1
	jumpn 1,%L1452
%L1454:
	setzm (015)
%L1460:
	movei 1,0
%L1420:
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
%L1462:
	movei 2,2
	skipn 3,0777774(017)
	jrst %L1461
	move 010,(3)
	andi 010,037
	jumpl 010,%L1497
	caile 010,020
	jrst %L1497
	jrst @%L1498(010)
%L1498:
	.word	.1467
	.word	.1468
	.word	.1472
	.word	.1472
	.word	.1472
	.word	.1490
	.word	.1480
	.word	.1472
	.word	.1481
	.word	.1483
	.word	.1483
	.word	.1491
	.word	.1496
	.word	.1495
	.word	.1484
	.word	.1497
	.word	.1489
%L1467:
	movei 2,0
	jrst %L1461
%L1468:
	setzm (017)
	setzm 0777777(017)
	setzm 0777776(017)
	setzm 0777775(017)
	move 1,011
	move 2,0777774(017)
	movei 3,0
	movei 4,1
	pushj 17,dsh_exec_simple_node
	jrst %L1499
%L1472:
	move 1,0777774(017)
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,011
	pushj 17,dsh_exec_node
	skipe 0140(011)
	jrst %L1499
	skipe 0142(011)
	jrst %L1499
	caie 010,3
	jrst %L1475
	move 2,1
	jumpn 1,%L1461
%L1475:
	caie 010,4
	jrst %L1476
	movei 2,0
	jumpe 1,%L1461
%L1476:
	caie 010,7
	jrst %L1477
	jumpe 1,%L1477
	move 1,0777774(017)
	movei 2,2
	pushj 17,pf62_child
	movem 1,0777774(017)
	movei 2,0
	jumpe 1,%L1461
	jrst %L1462
%L1477:
	move 1,0777774(017)
	movei 2,1
	pushj 17,pf62_child
	movem 1,0777774(017)
	jrst %L1462
%L1480:
	move 1,0777774(017)
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,011
	pushj 17,dsh_exec_node
	skipe 1
	tdza 2,2
	movei 2,1
	jrst %L1461
%L1481:
	move 1,011
	move 2,0777774(017)
	pushj 17,dsh_exec_for
	jrst %L1499
%L1483:
	movei 6,012
	came 010,6
	tdza 3,3
	movei 3,1
	move 1,011
	move 2,0777774(017)
	pushj 17,dsh_exec_loop
	jrst %L1499
%L1484:
	move 1,011
	move 2,0777774(017)
	movei 3,0777774(017)
	pushj 17,dsh_case_select
	movei 2,2
	jumpn 1,%L1461
	movei 2,0
	movei 4,0777774(017)
	skipn (4)
	jrst %L1461
	jrst %L1462
%L1489:
	movei 010,0777774(017)
	move 1,(010)
	movei 2,0
	pushj 17,pf62_child
	movem 1,(010)
	jrst %L1462
%L1490:
	move 1,011
	movei 4,0777774(017)
	move 2,(4)
	movei 3,0
	jrst %L1500
%L1491:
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
	jrst %L1493
	caie 4,1
	jrst %L1492
%L1493:
	move 1,011
	move 2,3
	movei 3,1
%L1500:
	pushj 17,dsh_exec_pipeline
	jrst %L1499
%L1492:
	caie 4,020
	jrst %L1496
	move 1,011
	pushj 17,dsh_exec_background_group
	jrst %L1499
%L1495:
	move 1,011
	movei 4,0777774(017)
	move 2,(4)
	pushj 17,dsh_define_function
%L1499:
	move 2,1
	jrst %L1461
%L1496:
	movei 2,0176
	jrst %L1461
%L1497:
	movei 2,2
%L1461:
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
	jrst %L1514
%L1512:
	move 1,011
	pushj 17,dsh_record_kw
	move 012,1
	move 1,011
	pushj 17,dsh_record_words
	add 011,1
	cail 012,1
	cail 012,010
	jrst %L1508
	aoja 010,%L1505
%L1508:
	cail 012,010
	cail 012,014
	jrst %L1505
	hrroi 1,0777772
	sojl 010,%L1502	; decrement_and_branch_until_zero
%L1505:
	addi 013,1
	camge 013,014
	jrst %L1512
%L1514:
	movem 010,3(015)
	movei 1,0
%L1502:
	movei 0,010
	hrli 0,0777773(017)
	blt 0,015
	sub 017,[6,,6]
	popj 17,

	.globl	dsh_script_init
dsh_script_init:
	push 017,010
	move 010,1
	jumpe 1,%L1515
	move 1,(1)
	pushj 17,dsh_heap_free
	setzm (010)
	setzm 1(010)
	setzm 2(010)
	setzm 3(010)
%L1515:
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
	jrst %L1520
	hrroi 1,0777773
	caile 013,037
	jrst %L1519
	addi 013,1
%L1520:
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
	jumpn 1,%L1525
	movei 6,0777771(017)
	movem 6,0777776(017)
	skipe (6)
	jrst %L1524
%L1525:
	move 1,012
	jrst %L1519
%L1524:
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
	jumpn 1,%L1527
	move 1,015
	pushj 17,dsh_heap_alloc
	move 010,1
	hrroi 1,0777773
	jumpe 010,%L1519
	caml 012,011
	jrst %L1527
	move 2,010
	move 3,016
	move 4,011
%L1535:
	move 6,(3)
	movem 6,(2)
	addi 3,1
	addi 2,1
	sojn 4,%L1535	; decrement_and_branch_until_zero
%L1527:
	jumpe 013,%L1536
	move 4,010
	add 4,011
	movsi 6,2
	movem 6,(4)
	addi 011,1
%L1536:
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
	jumpn 1,%L1542
	movei 4,0777773(017)
	move 4,(4)
	move 6,0777776(017)
	came 4,(6)
	jrst %L1542
	move 011,(011)
	move 6,0777775(017)
	camn 011,(6)
	jrst %L1541
%L1542:
	camn 010,016
	jrst %L1543
	move 1,010
	pushj 17,dsh_heap_free
	jrst %L1544
%L1543:
	move 1,010
	move 2,1(014)
	pushj 17,dsh_heap_trim
%L1544:
	skipe 1,012
	jrst %L1519
	seto 1,
	jrst %L1519
%L1541:
	camn 010,016
	jrst %L1546
	move 1,016
	pushj 17,dsh_heap_free
%L1546:
	movem 010,(014)
	move 6,0777776(017)
	add 013,(6)
	movem 013,2(014)
	movem 015,1(014)
	movei 1,0
%L1519:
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
	jrst %L1550
	move 1,2
	pushj 17,dsh_script_init
	setzb 1,(016)
	jrst %L1549
%L1550:
	move 014,dsh_nodes_active
	hrroi 1,0777773
	caile 014,017
	jrst %L1549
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
	jumpe 1,%L1554
	skipn 4,1(012)
	jrst %L1577
	move 3,010
	add 3,011
	add 3,4
	add 4,011
	move 2,011
%L1560:
	subi 3,1
	subi 4,1
	move 6,(4)
	movem 6,(3)
	came 4,2
	jrst %L1560
%L1577:
	move 015,011
	add 015,010
	setzm (012)
	jrst %L1562
%L1554:
	move 1,013
	pushj 17,dsh_heap_alloc
	move 011,1
	hrroi 1,0777773
	jumpe 011,%L1549
%L1562:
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
	jumpn 013,%L1571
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
%L1571:
	move 1,011
	pushj 17,dsh_heap_free
	move 1,013
%L1549:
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
	jumpe 1,%L1580
	jumpe 010,%L1580
	jumpe 3,%L1580
	jumpe 4,%L1580
	jumpn 015,%L1579
%L1580:
	seto 4,
	jrst %L1578
%L1579:
	setzm (015)
	move 6,0134(1)
	movem 6,(4)
	move 011,2(010)
	move 014,1(010)
	move 1,010
	pushj 17,dsh_script_append
	move 4,1
	jumpn 1,%L1578
	came 011,2(010)
	jrst %L1582
	skipe 4,3(010)
	movei 4,1
	movem 4,(015)
	jrst %L1588
%L1582:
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
	jumpn 1,%L1578
	skipn 3(010)
	jrst %L1587
	movei 6,1
	movem 6,(015)
%L1588:
	movei 4,0
	jrst %L1578
%L1587:
	move 1,013
	move 2,010
	move 3,012
	pushj 17,dsh_script_execute
	move 4,1
%L1578:
	move 1,4
	movei 0,010
	hrli 0,0777773(017)
	blt 0,015
	sub 017,[6,,6]
	popj 17,

	.globl	dsh_script_finish
dsh_script_finish:
	jumpe 1,%L1591
	jumpe 2,%L1591
	jumpn 3,%L1590
%L1591:
	seto 4,
	jrst %L1589
%L1590:
	hrroi 4,0777772
	skipn 3(2)
	jrst dsh_script_execute
%L1589:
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
	jumpn 1,%L1594
	move 1,012
	move 2,011
	movei 3,(017)
	pushj 17,dsh_script_execute
	move 010,1
%L1594:
	move 1,011
	pushj 17,dsh_script_init
	jumpn 010,%L1597
	movei 4,(017)
	move 1,(4)
	jrst %L1593
%L1597:
	movei 1,2
	move 2,[POINT 9,%LLC5,8]
	pushj 17,u_puts
	movei 1,2
	pushj 17,u_crlf
	movei 1,2
%L1593:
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
