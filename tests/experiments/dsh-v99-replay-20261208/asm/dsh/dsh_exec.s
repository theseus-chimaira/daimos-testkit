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
	jrst %L447
	caile 3,0100
	jrst %L447
	caig 5,0146
	jumpn 4,%L446
%L447:
	seto 1,
	jrst %L443
%L446:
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
	jrst %L443
	camle 013,016
	jrst %L449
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
%L449:
	movem 013,(015)
	movei 1,0
%L443:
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
	jrst %L455
	movei 3,(017)
	pushj 17,dsh_append_record
	jumpe 1,%L454
%L455:
	seto 4,
	jrst %L453
%L454:
	movei 012,0
	caml 012,015
	jrst %L486
	move 010,0777766(017)
%L466:
	move 1,011
	move 2,013
	movei 3,(017)
	move 4,(010)
	addi 010,1
	pushj 17,dsh_append_record
	seto 4,
	jumpn 1,%L453
	addi 012,1
	camge 012,015
	jrst %L466
%L486:
	setzb 014,012
	move 010,016
%L478:
	move 4,(010)
	and 4,[0200000000000]
	jumpe 4,%L469
	move 1,011
	move 2,013
	movei 3,(017)
	move 4,010
	pushj 17,dsh_append_env_record
	seto 4,
	jumpn 1,%L453
	addi 014,1
%L469:
	addi 010,1
	addi 012,1
	caig 012,077
	jrst %L478
	movei 1,(017)
	move 2,(017)
	addi 2,3
	seto 4,
	caile 2,0300
	jrst %L453
	move 4,2
	camle 2,013
	jrst %L453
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
%L453:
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
	jumpl 1,%L491
	cail 1,0
	cail 1,061
	trna
	jrst %L496
	pushj 17,dsh_heap_alloc
	move 011,1
	movei 4,2
	jumpe 1,%L491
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
	jrst %L496
	move 1,011
	pushj 17,dsh_heap_free
	movei 4,2
	jrst %L491
%L496:
	move 1,011
	pushj 17,dsys_run
	move 010,1
	camn 011,[dsh_transient_v43]
	jrst %L500
	move 1,011
	pushj 17,dsh_heap_free
%L500:
	jumpge 010,%L504
	move 1,012
	movei 2,dsh_transient_v43
	movei 3,022
	pushj 17,dsh_s6_pack
	jumpn 1,%L505
	movei 1,dsh_transient_v43
	movei 2,0777764(017)
	pushj 17,dsys_stat
	movei 4,0176
	jumpe 1,%L491
%L505:
	movei 4,0177
	jrst %L491
%L504:
	skipn 0777747(017)
	jrst %L513
	move 6,0777747(017)
	movem 010,(6)
%L513:
	movei 4,0
%L491:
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
	jumpn 1,%L514
	skipn (010)
	jrst %L516
	move 2,(010)
	subi 2,1
	move 1,010
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L516
	move 1,010
	movei 2,057
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L514
%L516:
	move 1,010
	move 2,0777776(017)
	pushj 17,dsh_s6_append_s6
	move 4,1
%L514:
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
	jrst %L534
%L532:
	camn 010,(011)
	jrst %L526
	move 1,011
	move 2,010
	pushj 17,dsh_s6_get
	caie 1,072
	jrst %L524
%L526:
	movei 013,0777760(017)
	move 6,0777747(017)
	movem 6,(017)
	move 1,013
	move 2,011
	move 3,012
	move 4,010
	pushj 17,dsh_make_path
	movei 4,2
	jumpn 1,%L521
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
	jrst %L521
	move 012,010
	addi 012,1
%L524:
	addi 010,1
	camg 010,(011)
	jrst %L532
%L534:
	movei 4,0177
%L521:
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
	jrst %L545
%L541:
	move 1,011
	move 2,010
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L546
	addi 010,1
	camge 010,(011)
	jrst %L541
%L545:
	move 1,012
	pushj 17,dsh_path_value
	move 2,1
	movei 1,0177
	jumpe 2,%L535
	jrst %L543
%L546:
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
	jrst %L535
%L543:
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
%L535:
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
	jrst %L547
	movei 1,014
	move 2,011
	pop 017,011
	pop 017,010
	jrst dsys_procctl
%L547:
	pop 017,011
	pop 017,010
	popj 17,

dsh_tty_take:
	push 017,010
	move 010,1
	skipn 0136(1)
	jrst %L550
	movei 1,014
	move 2,0135(010)
	pushj 17,dsys_procctl
%L550:
	skipn 0137(010)
	jrst %L549
	movei 1,027
	movei 2,0
	pop 017,010
	jrst dsys_procctl
%L549:
	pop 017,010
	popj 17,

dsh_tty_mode:
	movei 1,026
	movei 2,0
	pushj 17,dsys_procctl
	move 4,1
	andi 4,7
	jumpge 1,%L554
	movei 4,017
%L554:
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
	jumpn 1,%L555
	skipn 0137(012)
	jrst %L558
	move 1,012
	move 2,(011)
	movei 3,7
	pushj 17,dsh_tty_give
%L558:
	move 1,(011)
	movei 2,0777773(017)
	movei 3,0
	pushj 17,dsys_wait
	move 010,1
	movei 013,017
	came 1,(011)
	jrst %L560
	skipn 0136(012)
	jrst %L560
	pushj 17,dsh_tty_mode
	move 013,1
%L560:
	skipn 0137(012)
	jrst %L561
	move 1,012
	pushj 17,dsh_tty_take
%L561:
	movei 1,2
	came 010,(011)
	jrst %L555
	movei 1,0777773(017)
	ldb 011,[POINT 2,(1),17]
	caie 011,1
	jrst %L563
	hrrz 1,(1)
	jrst %L555
%L563:
	caie 011,2
	jrst %L564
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
	jrst %L555
%L564:
	movei 1,2
%L555:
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
	jrst %L577
%L576:
	caml 010,0777767(017)
	jrst %L570
	move 1,(017)
	move 2,010
	pushj 17,dsh_s6_get
	move 011,1
	caie 1,052
	jrst %L571
	move 1,014
	move 2,010
	pushj 17,dsh_mask_test
	jumpn 1,%L571
	move 016,010
	addi 010,1
	move 015,012
	jrst %L567
%L571:
	caie 011,077
	jrst %L574
	move 1,014
	move 2,010
	pushj 17,dsh_mask_test
	jumpe 1,%L573
%L574:
	move 1,013
	move 2,012
	pushj 17,dsh_s6_get
	came 011,1
	jrst %L570
%L573:
	addi 010,1
	aoja 012,%L567
%L570:
	movei 1,0
	jumpl 016,%L566
	move 010,016
	addi 010,1
	aos 012,015
%L567:
	camge 012,(013)
	jrst %L576
	jrst %L577
%L581:
	addi 010,1
%L577:
	caml 010,0777767(017)
	jrst %L578
	move 1,(017)
	move 2,010
	pushj 17,dsh_s6_get
	caie 1,052
	jrst %L578
	move 1,014
	move 2,010
	pushj 17,dsh_mask_test
	jumpe 1,%L581
%L578:
	came 010,0777767(017)
	tdza 1,1
	movei 1,1
%L566:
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
	jrst %L587
	move 011,4(2)
	move 6,(011)
	caie 6,5
	jrst %L590
	move 4,1(011)
	lsh 4,-6
	camn 4,[04154514163]
	jrst %L587
%L590:
	move 1,012
	move 2,011
	pushj 17,dsh_alias_find
	move 010,1
	movei 3,0
	cain 1,010
	jrst %L587
	add 012,1
	move 1,0100(012)
	pushj 17,dsh_alias_value
	move 011,1
	move 1,013
	movei 2,0
	pushj 17,dsh_argv_erase
	setzb 012,010
	caml 010,(011)
	jrst %L619
%L616:
	movei 014,0777765(017)
	move 1,014
	pushj 17,dsh_s6_clear
	caml 012,(011)
	jrst %L603
%L609:
	move 2,012
	addi 012,1
	move 1,011
	pushj 17,dsh_record_get
	move 2,1
	cain 1,040
	jrst %L603
	move 1,014
	pushj 17,dsh_s6_append
	seto 3,
	jumpn 1,%L587
	camge 012,(011)
	jrst %L609
%L603:
	skipn 0777765(017)
	jrst %L597
	move 1,013
	move 2,010
	movei 3,0777765(017)
	pushj 17,dsh_argv_insert
	seto 3,
	jumpn 1,%L587
	addi 010,1
%L597:
	camge 012,(011)
	jrst %L616
%L619:
	skipn 1,010
	seto 1,
	move 3,1
%L587:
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
	jrst %L632
%L630:
	move 1,010
	move 2,011
	pushj 17,dsh_record_get
	cain 1,052
	jrst %L629
	caie 1,077
	jrst %L626
%L629:
	move 1,012
	move 2,011
	pushj 17,dsh_mask_test
	movei 4,1
	jumpe 1,%L623
%L626:
	addi 011,1
	hrrz 4,(010)
	move 3,011
	tlc 3,0400000
	tlc 4,0400000
	camge 3,4
	jrst %L630
%L632:
	movei 4,0
%L623:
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
	jrst %L634
	movei 4,(010)
	hrl 4,2
	blt 4,013(010)
%L634:
	skipn 4,(1)
	jrst %L636
	caie 4,1
	jrst %L637
	movei 2,0
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L636
%L637:
	move 1,010
	movei 2,057
	pushj 17,dsh_s6_append
	jumpn 1,%L638
%L636:
	move 1,010
	move 2,011
	pop 017,011
	pop 017,010
	jrst dsh_s6_append_s6
%L638:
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
%L661:
	jrst %L662
%L666:
	addi 011,1
%L662:
	caml 011,(012)
	jrst %L711
	move 1,012
	move 2,011
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L666
	camge 011,(012)
	jrst %L667
%L711:
	skipn 0777751(017)
	jrst %L668
	move 1,013
	movei 2,dsh_transient_v43
	movei 3,022
	pushj 17,dsh_s6_pack
	jumpn 1,%L715
	movei 1,dsh_transient_v43
	movei 2,dsh_transient_v43+022
	pushj 17,dsys_stat
	jumpn 1,%L715
%L668:
	move 1,0777750(017)
	move 2,(016)
	move 3,013
	pushj 17,dsh_argv_insert
	seto 4,
	jumpn 1,%L639
	aos (016)
	jrst %L715
%L667:
	move 014,011
	movei 010,0
	caml 011,(012)
	jrst %L673
%L678:
	move 1,012
	move 2,011
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L673
	cain 1,052
	jrst %L677
	caie 1,077
	jrst %L676
%L677:
	move 1,015
	move 2,011
	pushj 17,dsh_mask_test
	jumpn 1,%L676
	movei 010,1
%L676:
	addi 011,1
	camge 011,(012)
	jrst %L678
%L673:
	jumpn 010,%L679
	skipn 4,0777762(017)
	jrst %L680
	caie 4,1
	jrst %L681
	movei 1,0777762(017)
	movei 2,0
	pushj 17,dsh_s6_get
	cain 1,057
	jrst %L680
%L681:
	movei 1,0777762(017)
	movei 2,057
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L639
%L680:
	move 010,014
	caml 014,011
	jrst %L662
%L691:
	move 1,012
	move 2,010
	pushj 17,dsh_s6_get
	move 2,1
	movei 1,0777762(017)
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L639
	addi 010,1
	camge 010,011
	jrst %L691
	jrst %L662
%L679:
	skipe (013)
	jrst %L692
	movei 6,1
	movem 6,dsh_transient_v43
	movsi 6,0160000
	movem 6,dsh_transient_v43+1
	jrst %L693
%L692:
	move 1,013
	movei 2,dsh_transient_v43
	movei 3,022
	pushj 17,dsh_s6_pack
	movei 4,0
	jumpn 1,%L639
%L693:
	movei 1,dsh_transient_v43
	movei 2,0
	pushj 17,dsys_open
	move 010,1
	movei 4,0
	jumpl 1,%L639
%L696:
	move 1,010
	movei 2,dsh_transient_v43
	pushj 17,dsys_dirread
	jumple 1,%L697
	skipl 6,dsh_transient_v43
	cail 6,031
	jrst %L696
	movei 1,dsh_transient_v43+022
	movei 2,dsh_transient_v43
	pushj 17,dsh_s6_from_counted
	jumpn 1,%L696
	movem 011,(017)
	movei 1,dsh_transient_v43+022
	move 2,012
	move 3,015
	move 4,014
	pushj 17,dsh_wild_match
	jumpe 1,%L696
	movei 1,dsh_transient_v43+036
	move 2,013
	movei 3,dsh_transient_v43+022
	pushj 17,dsh_path_join
	jumpn 1,%L706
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
	jumpe 1,%L696
%L706:
	move 1,010
	pushj 17,dsys_close
	seto 4,
	jrst %L639
%L697:
	move 1,010
	pushj 17,dsys_close
%L715:
	movei 4,0
%L639:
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
	jumpe 3,%L717
	addi 014,2
%L717:
	setzm 0777771(017)
	setzb 6,0777773(017)
	caml 6,0777774(017)
	jrst %L755
%L753:
	move 6,0777773(017)
	camge 6,0777772(017)
	jrst %L722
	move 011,014
	addi 014,2
	jrst %L723
%L722:
	movei 011,0
%L723:
	move 4,012
	add 4,0777771(017)
	move 1,4(4)
	move 2,011
	pushj 17,dsh_has_wild
	jumpn 1,%L724
	aos 0777771(017)
	jrst %L720
%L724:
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
	jrst %L733
	move 1,016
	movei 2,0
	pushj 17,dsh_s6_get
	caie 1,057
	jrst %L733
	move 1,013
	movei 2,057
	pushj 17,dsh_s6_append
	seto 4,
	jumpn 1,%L716
	movei 6,1
	movem 6,0777775(017)
%L733:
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
	jumpn 1,%L716
	move 2,(010)
	came 2,015
	jrst %L720
	move 1,012
	move 3,016
	pushj 17,dsh_argv_insert
	seto 4,
	jumpn 1,%L716
	aos (010)
%L720:
	aos 6,0777773(017)
	camge 6,0777774(017)
	jrst %L753
%L755:
	movei 4,0
%L716:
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
	jumpl 1,%L757
	movei 2,0
	pushj 17,dsys_dup2
	move 1,011
	pushj 17,dsys_close
%L757:
	jumpl 010,%L756
	move 1,010
	movei 2,1
	pushj 17,dsys_dup2
	move 1,010
	pop 017,011
	pop 017,010
	jrst dsys_close
%L756:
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
	jumpe 1,%L760
	movei 1,0
	pushj 17,dsys_dup
	movem 1,(011)
	jumpl 1,%L763
	move 1,012
	movei 2,0
	pushj 17,dsys_dup2
	jumpl 1,%L763
%L760:
	cain 013,1
	jrst %L764
	movei 1,1
	pushj 17,dsys_dup
	movem 1,(010)
	jumpl 1,%L763
	move 1,013
	movei 2,1
	pushj 17,dsys_dup2
	jumpl 1,%L763
%L764:
	movei 1,0
	jrst %L759
%L763:
	move 1,(011)
	move 2,(010)
	pushj 17,dsh_builtin_fds_restore
	setom (010)
	setom (011)
	seto 1,
%L759:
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
	jrst %L769
	move 1,2
	movei 2,dsh_transient_v43
	pushj 17,dsh_plain_record
	movei 1,dsh_transient_v43
	movei 2,0
	pushj 17,dsys_open
	move 011,1
	seto 1,
	jumpl 011,%L768
	move 1,010
	pushj 17,dsh_record_words
	add 010,1
%L769:
	trnn 013,2
	jrst %L778
	move 1,010
	movei 2,dsh_transient_v43
	pushj 17,dsh_plain_record
	movei 2,015
	trnn 013,4
	movei 2,031
	movei 1,dsh_transient_v43
	pushj 17,dsys_open
	move 012,1
	jumpge 1,%L778
	camn 011,014
	jrst %L788
	move 1,011
	pushj 17,dsys_close
%L788:
	seto 1,
	jrst %L768
%L778:
	movem 011,@0777772(017)
	movem 012,@0777771(017)
	movei 1,0
%L768:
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
	jrst %L790
	came 4,2
	pushj 17,dsys_close
%L790:
	trnn 010,2
	jrst %L789
	camn 012,011
	jrst %L789
	move 1,012
	pushj 17,dsys_close
%L789:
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
	jumpe 2,%L798
	movei 6,capture%4
	movem 6,0777772(017)
	movem 2,0777773(017)
	movei 6,3
	jrst %L799
%L798:
	movei 6,2
%L799:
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
	jrst %L838
	move 4,(2)
	lsh 4,-027
	jumpn 4,%L838
	movei 011,0777762(017)
	move 2,011
	pushj 17,dsh_plain_record
	pushj 17,dsys_pipe
	movei 3,2
	camn 1,[-1]
	jrst %L801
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
	jumpe 011,%L809
	move 1,012
	pushj 17,dsys_close
	move 3,011
	jrst %L801
%L809:
	move 1,013
	pushj 17,dsh_s6_clear
	setzb 010,011
	movei 014,0777737(017)
	move 1,014
	move 2,012
	pushj 17,u_text_open_fd
	jrst %L812
%L831:
	jumpn 010,%L812
	jumpe 011,%L821
%L825:
	move 1,013
	movei 2,040
	pushj 17,dsh_s6_append
	jumpe 1,%L824
	movei 010,1
%L824:
	soje 011,%L821	; decrement_and_branch_until_zero
	jumpe 010,%L825
	jrst %L826
%L821:
	jumpn 010,%L826
	move 1,013
	move 2,012
	pushj 17,dsh_s6_append_record
	jumpe 1,%L826
	movei 010,1
%L826:
	addi 011,1
%L812:
	movei 012,0777762(017)
	move 1,014
	move 2,012
	movei 3,014
	pushj 17,u_text_gets6
	jumpge 1,%L831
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
	jrst %L838
	jumpn 010,%L838
	movei 3,0777777(017)
	ldb 4,[POINT 2,(3),17]
	caie 4,1
	jrst %L838
	hrrz 4,(3)
	movei 3,0
	jumpe 4,%L801
%L838:
	movei 3,2
%L801:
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
	jrst %L840
	movei 011,0
	caml 011,013
	jrst %L878
%L871:
	trnn 012,010
	jrst %L847
	move 4,012
	lsh 4,-010
	andi 4,037
	came 011,4
	jrst %L847
	move 1,015
	move 2,010
	movei 3,0777765(017)
	pushj 17,dsh_capture_subst
	jumpn 1,%L880
	movei 1,0777705(017)
	move 4,011
	lsh 4,1
	add 1,4
	pushj 17,dsh_mask_clear
	jrst %L855
%L847:
	movei 4,0777705(017)
	move 3,011
	lsh 3,1
	add 4,3
	move 1,015
	move 2,010
	movei 3,0777765(017)
	pushj 17,dsh_expand_record
	jumpn 1,%L880
%L855:
	move 1,010
	pushj 17,dsh_record_words
	add 010,1
	move 1,014
	move 2,3(014)
	movei 3,0777765(017)
	pushj 17,dsh_argv_insert
	seto 4,
	jumpn 1,%L840
	addi 011,1
	camge 011,013
	jrst %L871
%L878:
	movem 010,(016)
	move 1,015
	move 2,014
	pushj 17,dsh_alias_expand
	move 011,1
	seto 4,
	jumpl 1,%L840
	jrst %L872
%L880:
	seto 4,
	jrst %L840
%L872:
	move 1,014
	movei 2,0777705(017)
	move 3,011
	pushj 17,dsh_glob_argv
	move 4,1
%L840:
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
	jumpn 4,%L883
	movei 1,0176
	jumpn 010,%L900
	movei 1,0
	jrst %L900
%L883:
	movei 014,0777752(017)
	move 1,014
	move 6,0777741(017)
	move 2,(6)
	pushj 17,dsh_s6_from_counted
	movei 4,2
	jumpn 1,%L882
	move 1,014
	pushj 17,dsh_builtin_id
	move 011,1
	came 1,[-1]
	jrst %L891
	move 1,014
	pushj 17,dsh_find_function
	move 2,1
	jumpe 1,%L894
	movei 4,0176
	jumpn 010,%L882
	move 1,013
	move 3,012
	move 4,0777741(017)
	pushj 17,dsh_exec_function
	jrst %L900
%L894:
	caie 012,1
	jrst %L891
	move 1,014
	pushj 17,dsh_find_equal
	move 3,1
	jumple 1,%L891
	jumpn 010,%L899
	move 1,013
	move 2,014
	movei 4,0
	pushj 17,dsh_assign_pair
	jrst %L900
%L899:
	movei 1,0176
%L900:
	move 4,1
	jrst %L882
%L891:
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
	jumpn 1,%L882
	jumpe 010,%L906
	movei 010,0176
	came 011,[-1]
	jrst %L911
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
	jrst %L930
%L906:
	move 1,(015)
	move 2,(016)
	movei 3,0777770(017)
	movei 4,0777771(017)
	pushj 17,dsh_builtin_fds
	movei 010,2
	jumpn 1,%L915
	seto 010,
	camn 011,[-1]
	jrst %L917
	cail 011,010
	cail 011,012
	jrst %L918
	move 1,013
	move 2,012
	move 3,0777741(017)
	pushj 17,dsh_builtin_source
	jrst %L929
%L918:
	move 1,013
	move 2,012
	move 3,0777741(017)
	move 4,011
	pushj 17,dsh_builtin_counted
%L929:
	move 010,1
%L917:
	movei 4,0777770(017)
	move 1,(4)
	movei 4,0777771(017)
	move 2,(4)
	pushj 17,dsh_builtin_fds_restore
%L915:
	jumpge 010,%L911
	move 015,(015)
	movem 015,(017)
	move 016,(016)
	movem 016,0777777(017)
	move 1,013
	move 2,012
	move 3,0777741(017)
	move 4,014
	pushj 17,dsh_run_external
%L930:
	move 010,1
%L911:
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
	jrst %L923
	movei 1,2
	move 2,[POINT 9,%LLC0,8]
	pushj 17,u_puts
	movei 1,2
	movei 2,0777752(017)
	pushj 17,dsh_s6_put
	movei 1,2
	pushj 17,u_crlf
%L923:
	move 4,010
%L882:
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
	jumpn 1,%L936
	move 4,011
	addi 4,034
	move 1,0777705(017)
	camn 1,4
	jrst %L937
	move 2,0777706(017)
	pushj 17,dsh_heap_trim
%L937:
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
%L936:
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
%L968:
	move 010,(4)
	addi 4,1
	jumpe 010,%L964
	move 6,(010)
	came 6,015
	jrst %L962
	jrst %L961
%L964:
	jumpge 3,%L962
	move 3,013
%L962:
	addi 013,1
	caig 013,3
	jrst %L968
%L961:
	caie 013,4
	jrst %L969
	seto 1,
	jumpl 3,%L959
	move 013,3
	movei 1,020
	pushj 17,dsh_heap_alloc
	move 010,1
	seto 1,
	jumpe 010,%L959
	move 4,012
	add 4,013
	movem 010,0110(4)
	aos 0145(012)
	hrrz 011,0145(012)
	jumpn 014,%L975
	move 1,010
	addi 1,4
	pushj 17,dsh_s6_clear
	jrst %L975
%L969:
	move 1,010
	pushj 17,dsh_job_serial
	move 011,1
%L975:
	jumpn 011,%L977
	aos 0145(012)
	hrrz 011,0145(012)
%L977:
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
	jumpe 014,%L978
	move 1,010
	addi 1,4
	move 2,014
	pushj 17,dsh_s6_copy
%L978:
	move 1,013
%L959:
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
	jumpe 4,%L993
%L991:
	move 1,012
	iori 1,0400
	movei 2,0777774(017)
	movei 3,0
	pushj 17,dsys_wait
	movei 4,2
	jumpl 1,%L981
	movei 3,0777774(017)
	ldb 4,[POINT 2,(3),17]
	caie 4,1
	jrst %L987
	subi 010,1
	came 1,013
	jrst %L982
	hrrz 011,(3)
	jrst %L982
%L987:
	caie 4,2
	jrst %L982
	skipn 0777764(017)
	jrst %L990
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
	jumpl 1,%L981
%L990:
	movei 4,1
	jrst %L981
%L982:
	jumpn 010,%L991
%L993:
	move 4,011
%L981:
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
	jrst %L994
	setzm 0777776(017)
	caie 2,2
	jrst %L996
	move 1,3
	movei 2,0
	pushj 17,dsh_record_get
	caie 1,045
	jrst %L997
	move 1,010
	movei 2,1
	movei 3,0777776(017)
	pushj 17,dsh_parse_uint
	jumpn 1,%L999
	movei 3,0777776(017)
	skipn 4,(3)
	jrst %L999
	cail 4,0
	cail 4,5
	trna
	jrst %L998
%L999:
	hrroi 4,0777776
	jrst %L994
%L998:
	move 011,(3)
	subi 011,1
	move 015,4
	jrst %L996
%L997:
	move 1,010
	movei 2,0
	movei 3,0777776(017)
	pushj 17,dsh_parse_uint
	hrroi 4,0777776
	jumpn 1,%L994
	jrst %L1002
%L1021:
	move 4,010
	jrst %L994
%L1002:
	movei 6,1
	movem 6,(017)
%L996:
	seto 013,
	movei 016,0
	move 010,011
	caml 011,015
	jrst %L1020
	add 012,011
	addi 012,0110
%L1018:
	move 011,(012)
	addi 012,1
	jumpe 011,%L1006
	skipn (017)
	jrst %L1008
	movei 4,0777776(017)
	move 6,(011)
	came 6,(4)
	jrst %L1006
%L1008:
	move 1,011
	pushj 17,dsh_job_state
	skipe 0777765(017)
	jrst %L1013
	cain 1,2
	jrst %L1006
%L1013:
	skipn 0777777(017)
	jrst %L1011
	caie 1,1
	jrst %L1006
%L1011:
	cain 014,2
	jrst %L1021
	move 1,011
	pushj 17,dsh_job_serial
	jumpl 013,%L1017
	camg 1,016
	jrst %L1006
%L1017:
	move 013,010
	move 016,1
%L1006:
	addi 010,1
	camge 010,015
	jrst %L1018
%L1020:
	move 4,013
%L994:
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
	jrst %L1022
%L1024:
	move 1,(010)
	iori 1,0400
	movei 2,(017)
	movei 3,1
	pushj 17,dsys_wait
	jumple 1,%L1022
	movei 3,(017)
	ldb 4,[POINT 2,(3),17]
	caie 4,1
	jrst %L1030
	skipe 2(010)
	sos 2(010)
	came 1,1(010)
	jrst %L1032
	hrrz 2,(3)
	move 1,010
	pushj 17,dsh_job_set_status
%L1032:
	skipe 2(010)
	jrst %L1024
	move 1,010
	movei 2,2
	pushj 17,dsh_job_set_state
	jrst %L1022
%L1030:
	caie 4,2
	jrst %L1035
	move 1,010
	movei 2,1
	jrst %L1038
%L1035:
	caie 4,3
	jrst %L1024
	move 1,010
	movei 2,0
%L1038:
	pushj 17,dsh_job_set_state
	jrst %L1024
%L1022:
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
	jrst %L1039
	movei 011,0
%L1045:
	move 1,014
	move 2,011
	pushj 17,dsh_job_poll_one
	addi 011,1
	caig 011,3
	jrst %L1045
	movei 011,0
	move 013,014
	addi 013,0110
%L1090:
	move 010,(013)
	addi 013,1
	jumpe 010,%L1048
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
	jrst %L1069
	move 2,[POINT 9,%LLC1,8]
	caie 012,2
	move 2,[POINT 9,%LLC2,8]
%L1069:
	movei 1,1
	pushj 17,u_puts
	caie 012,2
	jrst %L1081
	movei 1,1
	movei 2,040
	pushj 17,u_putc
	move 1,010
	pushj 17,dsh_job_status
	move 2,1
	movei 1,1
	pushj 17,u_put_uint
%L1081:
	skipn 4(010)
	jrst %L1084
	movei 1,1
	movei 2,040
	pushj 17,u_putc
	addi 010,4
	movei 1,1
	move 2,010
	pushj 17,dsh_s6_put
%L1084:
	movei 1,1
	pushj 17,u_crlf
	caie 012,2
	jrst %L1048
	move 1,014
	move 2,011
	pushj 17,dsh_job_release
%L1048:
	addi 011,1
	caig 011,3
	jrst %L1090
	movei 1,0
%L1039:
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
	jrst %L1095
	pushj 17,dsh_job_poll_one
	move 1,010
	pushj 17,dsh_job_state
	caie 1,2
	jrst %L1097
	move 1,010
	pushj 17,dsh_job_status
	move 013,1
	jrst %L1120
%L1097:
	jumpe 012,%L1102
	skipn 0136(011)
	jrst %L1102
	move 1,010
	pushj 17,dsh_job_tty_mode
	move 3,1
	cain 1,017
	movei 3,7
	move 1,011
	move 2,(010)
	pushj 17,dsh_tty_give
%L1102:
	move 1,010
	pushj 17,dsh_job_state
	caie 1,1
	jrst %L1106
	movei 3,1
	jumpe 012,%L1095
%L1106:
	move 1,010
	pushj 17,dsh_job_state
	caie 1,1
	jrst %L1109
	move 2,(010)
	andi 2,0377
	iori 2,02000
	movei 1,7
	pushj 17,dsys_procctl
	jumpge 1,%L1112
	jumpe 012,%L1113
	skipn 0136(011)
	jrst %L1113
	move 1,011
	pushj 17,dsh_tty_take
%L1113:
	movei 3,1
	jrst %L1095
%L1112:
	move 1,010
	movei 2,0
	pushj 17,dsh_job_set_state
%L1109:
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
	jumpe 012,%L1115
	skipn 0136(011)
	jrst %L1115
	pushj 17,dsh_tty_mode
	move 012,1
	cain 1,017
	jrst %L1116
	move 1,010
	pushj 17,dsh_job_state
	caie 1,1
	jrst %L1116
	move 1,010
	move 2,012
	pushj 17,dsh_job_set_tty
%L1116:
	move 1,011
	pushj 17,dsh_tty_take
%L1115:
	caie 013,1
	jrst %L1120
	move 1,010
	pushj 17,dsh_job_state
	cain 1,1
	jrst %L1119
%L1120:
	move 1,011
	move 2,014
	pushj 17,dsh_job_release
%L1119:
	move 3,013
%L1095:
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
	jrst %L1123
	caie 010,014
	jrst %L1125
	caie 2,1
	jrst %L1125
	setzb 1,012
	move 010,011
	addi 010,0110
%L1131:
	move 4,(010)
	addi 010,1
	jumpe 4,%L1128
	move 1,011
	move 2,012
	movei 3,0
	pushj 17,dsh_wait_job_slot
%L1128:
	addi 012,1
	move 4,1
	cail 012,0
	cail 012,4
	jrst %L1123
	jrst %L1131
%L1125:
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
	jrst %L1123
	movei 4,1
	jumpl 1,%L1123
	cain 010,016
	jrst %L1134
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
%L1134:
	add 011,1
	move 010,0110(011)
	move 2,(010)
	andi 2,0377
	iori 2,02000
	movei 1,7
	pushj 17,dsys_procctl
	movei 4,1
	jumpl 1,%L1123
	move 1,010
	movei 2,0
	pushj 17,dsh_job_set_state
	movei 4,0
%L1123:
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
	jrst %L1139
	movei 2,0
	pushj 17,pf62_child
	move 2,011
	move 3,010
	pushj 17,dsh_pipeline_collect
	jumpn 1,%L1144
	move 1,012
	movei 2,1
	pushj 17,pf62_child
	move 2,011
	move 3,010
	pushj 17,dsh_pipeline_collect
	movei 4,0
	jumpe 1,%L1138
	jrst %L1144
%L1139:
	caie 4,1
	jrst %L1144
	move 4,(3)
	cail 4,0
	cail 4,010
	trna
	jrst %L1143
%L1144:
	seto 4,
	jrst %L1138
%L1143:
	add 011,4
	movem 1,(011)
	aos (3)
	movei 4,0
%L1138:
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
	jrst %L1146
	move 6,(010)
	caile 6,077
	jrst %L1146
%L1162:
	jumpe 012,%L1152
	move 1,010
	movei 2,040
	pushj 17,dsh_s6_append
	jumpn 1,%L1146
	move 1,010
	movei 2,041
	pushj 17,dsh_s6_append
	jumpn 1,%L1146
	move 1,010
	movei 2,040
	pushj 17,dsh_s6_append
	jumpn 1,%L1146
%L1152:
	move 2,(011)
	addi 011,1
	ldb 4,[POINT 10,(2),30]
	addi 2,1
	sub 2,4
	move 1,010
	pushj 17,dsh_s6_append_record
	jumpn 1,%L1146
	addi 012,1
	caml 012,013
	jrst %L1146
	move 6,(010)
	caig 6,077
	jrst %L1162
%L1146:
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
	jumpge 1,%L1166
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
	jrst %L1165
%L1166:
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
%L1165:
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
	jrst %L1172
	caie 3,017
	jrst %L1171
%L1172:
	lsh 4,-031
	trnn 4,1
	subi 1,1
%L1171:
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
	jrst %L1173
	subi 011,1
	sos 4,1
	tlc 4,0400000
	camg 4,010
	jrst %L1181
%L1179:
	ldb 4,[POINT 10,(011),30]
	sub 011,4
	sos 4,1
	tlc 4,0400000
	camle 4,010
	jrst %L1179
%L1181:
	move 3,011
%L1173:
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
	jumpe 2,%L1226
	skipn (4)
	jrst %L1226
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
	jrst %L1226
	skipn 1,shape(015)
	jrst %L1226
	move 4,014
	lsh 4,-042
	jumpn 4,%L1226
	move 4,014
	lsh 4,-5
	andi 4,01777
	came 4,2
	jrst %L1226
	caile 012,030
	jrst %L1226
	movei 7,017
	came 015,7
	tdza 3,3
	movei 3,1
	skipe 4,6
	movei 4,1
	came 3,4
	jrst %L1226
	trnn 1,4
	jrst %L1188
	jumpn 012,%L1189
	jrst %L1226
%L1188:
	jumpn 012,%L1226
%L1189:
	trnn 1,010
	jrst %L1186
	caie 012,1
	jrst %L1226
%L1186:
	caie 015,1
	jrst %L1190
	move 4,013
	andi 4,6
	cain 4,4
	jrst %L1226
	trnn 013,010
	jrst %L1193
	move 4,013
	ash 4,-4
	caml 4,012
	jrst %L1226
	jrst %L1191
%L1193:
	move 4,013
	ash 4,-4
	jumpn 4,%L1226
%L1191:
	move 4,013
	andi 4,1
	add 012,4
	move 4,013
	lsh 4,-1
	andi 4,1
	add 012,4
	jrst %L1195
%L1190:
	cain 015,7
	jrst %L1199
	caie 015,017
	jrst %L1197
%L1199:
	cail 013,0
	cail 013,2
	jrst %L1226
	jrst %L1195
%L1197:
	jumpn 013,%L1226
%L1195:
	move 010,2
	subi 010,1
	move 1,014
	pushj 17,children
	move 011,1
	jumpe 1,%L1233
%L1215:
	subi 011,1
	jumpe 010,%L1226
	move 4,0777777(017)
	add 4,010
	ldb 2,[POINT 10,(4),30]
	jumpe 2,%L1226
	camle 2,010
	jrst %L1226
	sub 010,2
	move 1,0777775(017)
	add 1,010
	movei 3,0
	cain 015,016
	jrst %L1214
	caie 015,017
	jrst %L1213
	cain 011,1
%L1214:
	movei 3,1
%L1213:
	move 6,0777764(017)
	movem 6,(017)
	move 4,016
	pushj 17,check
	seto 2,
	jumpn 1,%L1182
	jumpn 011,%L1215
%L1233:
	move 3,014
	lsh 3,-017
	andi 3,037
	move 4,0777776(017)
	sub 4,(016)
	addi 4,1
	seto 2,
	came 3,4
	jrst %L1182
	move 011,0777775(017)
	movei 014,0
	caml 014,012
	jrst %L1235
%L1229:
	jumpe 010,%L1226
	move 7,0777764(017)
	skipn (7)
	jrst %L1226
	move 6,0777764(017)
	sos (6)
	hrrz 4,(011)
	cail 4,0
	cail 4,0101
	jrst %L1226
	move 3,(011)
	ldb 4,[POINT 4,3,17]
	caie 4,1
	jrst %L1226
	lsh 3,-027
	cail 3,0
	cail 3,020
	jrst %L1226
	caie 015,1
	jrst %L1225
	trnn 013,010
	jrst %L1225
	move 4,013
	ash 4,-4
	came 014,4
	jrst %L1225
	move 4,(011)
	and 4,[020000000]
	jumpn 4,%L1226
	jumpe 3,%L1225
%L1226:
	seto 2,
	jrst %L1182
%L1225:
	move 1,011
	pushj 17,dsh_record_words
	camle 1,010
	jrst %L1226
	sub 010,1
	add 011,1
	addi 014,1
	camge 014,012
	jrst %L1229
%L1235:
	skipe 010
	tdza 4,4
	movei 4,1
	move 2,4
	subi 2,1
%L1182:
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
	jumpe 1,%L1241
	jumpe 2,%L1241
	cail 2,0
	cail 2,01021
	trna
	jrst %L1240
%L1241:
	seto 1,
	jrst %L1239
%L1240:
	movei 4,0777776(017)
	movem 4,(017)
	movei 3,0
	movei 4,0777777(017)
	pushj 17,check
%L1239:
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
	jrst %L1252
%L1250:
	move 1,010
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,011
	pushj 17,ir60_run_records
	skipe 0140(011)
	jrst %L1244
	move 1,010
	movei 2,1
	pushj 17,pf62_child
	move 010,1
	move 4,(1)
	andi 4,037
	cain 4,2
	jrst %L1250
%L1252:
	ldb 4,[POINT 5,(010),20]
	movem 4,dsh_nodes_active
	move 1,011
	move 2,010
	pushj 17,dsh_exec_node
	setzm dsh_nodes_active
%L1244:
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
	jumpe 3,%L1264
%L1262:
	jumpe 013,%L1257
	move 1,012
	move 2,011
	move 3,010
	pushj 17,dsys_write_words
	jrst %L1258
%L1257:
	move 1,012
	move 2,011
	move 3,010
	pushj 17,dsys_read_words
%L1258:
	jumple 1,%L1260
	move 3,1
	tlc 3,0400000
	move 4,010
	tlc 4,0400000
	camg 3,4
	jrst %L1259
%L1260:
	seto 1,
	jrst %L1253
%L1259:
	add 011,1
	sub 010,1
	jumpn 010,%L1262
%L1264:
	movei 1,0
%L1253:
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
	jumpn 1,%L1267
	movei 4,0777777(017)
	skipn 010,(4)
	jrst %L1267
	cail 010,0
	cail 010,01021
	trna
	jrst %L1266
%L1267:
	movei 1,2
	jrst %L1265
%L1266:
	move 1,010
	pushj 17,dsh_heap_alloc
	move 011,1
	movei 1,2
	jumpe 011,%L1265
	movei 1,0
	move 2,011
	move 3,010
	movei 4,0
	pushj 17,ir59_transfer
	jumpn 1,%L1271
	movei 2,(017)
	movei 3,1
	pushj 17,dsys_read_words
	jumpn 1,%L1271
	move 1,011
	move 2,010
	pushj 17,pf62_validate
	jumpn 1,%L1271
	add 010,011
	subi 010,1
	move 1,012
	move 2,010
	pushj 17,ir60_run_records
	move 013,1
%L1271:
	move 1,011
	pushj 17,dsh_heap_free
	move 1,013
%L1265:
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
	jrst %L1280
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
	jumpe 011,%L1285
	move 1,013
	pushj 17,dsys_close
	move 4,011
	jrst %L1280
%L1285:
	move 1,013
	movei 2,0777777(017)
	movei 3,1
	movei 4,1
	pushj 17,ir59_transfer
	move 011,1
	jumpn 1,%L1288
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
%L1288:
	move 1,013
	pushj 17,dsys_close
	jumpe 011,%L1293
	move 1,014
	move 2,(015)
	move 3,2
	movei 4,1
	pushj 17,dsh_cancel_group
	movei 4,2
	jrst %L1280
%L1293:
	movem 016,(017)
	move 1,014
	move 2,(015)
	move 3,2
	movei 4,1
	pushj 17,dsh_publish_background
	move 4,1
%L1280:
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
	jumpn 1,%L1298
	movei 010,0777765(017)
	skipe 2,(010)
	jrst %L1297
%L1298:
	movei 1,0176
	jrst %L1296
%L1297:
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
	jrst %L1352
%L1326:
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
	jrst %L1315
	pushj 17,dsys_pipe
	camn 1,[-1]
	jrst %L1354
	hlrz 016,1
	hrrz 014,1
%L1315:
	move 3,0777770(017)
	caige 3,0
	movei 3,0
	move 6,014
	jumpge 014,%L1318
	movei 6,1
%L1318:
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
	jumpn 1,%L1317
	skipge (010)
	jrst %L1354
	skipge 0777770(017)
	jrst %L1322
	move 1,0777770(017)
	pushj 17,dsys_close
%L1322:
	jumpl 014,%L1323
	move 1,014
	pushj 17,dsys_close
%L1323:
	movem 016,0777770(017)
	jumpn 013,%L1324
	move 015,(010)
	skipe 0777767(017)
	jrst %L1324
	skipn 0137(011)
	jrst %L1324
	skipn 0136(011)
	jrst %L1324
	move 1,011
	move 2,015
	movei 3,7
	pushj 17,dsh_tty_give
%L1324:
	movei 4,0777766(017)
	move 4,(4)
	movem 4,0777771(017)
	move 013,0777773(017)
	move 6,0777774(017)
	camge 013,(6)
	jrst %L1326
%L1352:
	skipn 0777767(017)
	jrst %L1327
	move 7,0777772(017)
	movem 7,(017)
	move 1,011
	move 2,015
	move 3,0777771(017)
	movei 4,0777765(017)
	move 4,(4)
	pushj 17,dsh_publish_background
	jrst %L1296
%L1327:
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
	jrst %L1330
	movei 013,0
	move 4,011
	addi 4,0110
%L1344:
	move 010,(4)
	addi 4,1
	jumpe 010,%L1333
	move 7,(010)
	came 7,015
	jrst %L1333
	move 1,010
	addi 1,4
	move 2,0777772(017)
	pushj 17,dsh_s6_copy
	skipn 0137(011)
	jrst %L1330
	skipn 0136(011)
	jrst %L1330
	pushj 17,dsh_tty_mode
	move 2,1
	cain 1,017
	jrst %L1330
	move 1,010
	pushj 17,dsh_job_set_tty
	jrst %L1330
%L1333:
	addi 013,1
	caig 013,3
	jrst %L1344
%L1330:
	skipn 0137(011)
	jrst %L1350
	jrst %L1356
%L1354:
	movei 012,2
%L1317:
	skipge 0777770(017)
	jrst %L1346
	move 1,0777770(017)
	pushj 17,dsys_close
%L1346:
	jumpl 016,%L1347
	move 1,016
	pushj 17,dsys_close
%L1347:
	jumpl 014,%L1348
	move 1,014
	pushj 17,dsys_close
%L1348:
	jumpe 015,%L1349
	move 1,011
	move 2,015
	move 3,0777771(017)
	move 4,013
	pushj 17,dsh_cancel_group
%L1349:
	skipe 0777767(017)
	jrst %L1350
	skipn 0137(011)
	jrst %L1350
	skipn 0136(011)
	jrst %L1350
%L1356:
	move 1,011
	pushj 17,dsh_tty_take
%L1350:
	move 1,012
%L1296:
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
%L1358:
	move 1,011
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,010
	pushj 17,dsh_exec_node
	jumpn 013,%L1366
	jumpn 1,%L1357
	jrst %L1361
%L1366:
	jumpe 1,%L1357
%L1361:
	move 1,011
	movei 2,1
	pushj 17,pf62_child
	move 2,1
	move 1,010
	pushj 17,dsh_exec_node
	move 012,1
	skipe 0140(010)
	jrst %L1357
	skipn 0142(010)
	jrst %L1358
%L1357:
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
	jrst %L1367
%L1391:
	movei 013,0777751(017)
	move 1,012
	move 2,010
	move 3,013
	movei 4,0
	pushj 17,dsh_expand_record
	jumpn 1,%L1375
	move 1,012
	move 2,015
	move 3,013
	movei 4,0
	pushj 17,dsh_var_set
	jumpe 1,%L1374
%L1375:
	movei 1,2
	jrst %L1367
%L1374:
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
	jrst %L1367
	skipe 0142(012)
	jrst %L1367
	addi 014,1
	ldb 4,[POINT 5,(011),15]
	move 3,014
	tlc 3,0400000
	tlc 4,0400000
	camge 3,4
	jrst %L1391
%L1367:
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
	jrst %L1432
	move 1,2
	movei 2,0
	pushj 17,ir58_arg
	move 2,1
	movei 016,0777746(017)
	move 1,014
	move 3,016
	movei 4,0
	pushj 17,dsh_expand_record
	jumpe 1,%L1395
%L1432:
	seto 1,
	jrst %L1394
%L1433:
	move 1,010
	movei 2,0
	pushj 17,pf62_child
	movem 1,(015)
	jrst %L1434
%L1395:
	move 1,010
	movei 2,0
	pushj 17,pf62_child
	move 010,1
	jumpe 1,%L1428
%L1426:
	move 4,(010)
	andi 4,037
	caie 4,017
	jrst %L1432
	ldb 4,[POINT 10,(010),30]
	aos 011,010
	sub 011,4
	subi 010,1
	movei 012,0
	ldb 4,[POINT 5,(010),15]
	caml 012,4
	jrst %L1430
%L1425:
	movei 013,0777762(017)
	move 1,014
	move 2,011
	move 3,013
	movei 4,0777776(017)
	pushj 17,dsh_expand_record
	jumpn 1,%L1432
	move 6,0777762(017)
	movem 6,(017)
	move 1,016
	move 2,013
	movei 3,0777776(017)
	movei 4,0
	pushj 17,dsh_wild_match
	jumpn 1,%L1433
	move 1,011
	pushj 17,dsh_record_words
	add 011,1
	addi 012,1
	ldb 4,[POINT 5,(010),15]
	camge 012,4
	jrst %L1425
%L1430:
	move 1,010
	movei 2,1
	pushj 17,pf62_child
	move 010,1
	jumpn 1,%L1426
%L1428:
	setzm (015)
%L1434:
	movei 1,0
%L1394:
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
%L1436:
	movei 2,2
	skipn 3,0777774(017)
	jrst %L1435
	move 010,(3)
	andi 010,037
	jumpl 010,%L1471
	caile 010,020
	jrst %L1471
	jrst @%L1472(010)
%L1472:
	.word	.1441
	.word	.1442
	.word	.1446
	.word	.1446
	.word	.1446
	.word	.1464
	.word	.1454
	.word	.1446
	.word	.1455
	.word	.1457
	.word	.1457
	.word	.1465
	.word	.1470
	.word	.1469
	.word	.1458
	.word	.1471
	.word	.1463
%L1441:
	movei 2,0
	jrst %L1435
%L1442:
	setzm (017)
	setzm 0777777(017)
	setzm 0777776(017)
	setzm 0777775(017)
	move 1,011
	move 2,0777774(017)
	movei 3,0
	movei 4,1
	pushj 17,dsh_exec_simple_node
	jrst %L1473
%L1446:
	move 1,0777774(017)
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,011
	pushj 17,dsh_exec_node
	skipe 0140(011)
	jrst %L1473
	skipe 0142(011)
	jrst %L1473
	caie 010,3
	jrst %L1449
	move 2,1
	jumpn 1,%L1435
%L1449:
	caie 010,4
	jrst %L1450
	movei 2,0
	jumpe 1,%L1435
%L1450:
	caie 010,7
	jrst %L1451
	jumpe 1,%L1451
	move 1,0777774(017)
	movei 2,2
	pushj 17,pf62_child
	movem 1,0777774(017)
	movei 2,0
	jumpe 1,%L1435
	jrst %L1436
%L1451:
	move 1,0777774(017)
	movei 2,1
	pushj 17,pf62_child
	movem 1,0777774(017)
	jrst %L1436
%L1454:
	move 1,0777774(017)
	movei 2,0
	pushj 17,pf62_child
	move 2,1
	move 1,011
	pushj 17,dsh_exec_node
	skipe 1
	tdza 2,2
	movei 2,1
	jrst %L1435
%L1455:
	move 1,011
	move 2,0777774(017)
	pushj 17,dsh_exec_for
	jrst %L1473
%L1457:
	movei 6,012
	came 010,6
	tdza 3,3
	movei 3,1
	move 1,011
	move 2,0777774(017)
	pushj 17,dsh_exec_loop
	jrst %L1473
%L1458:
	move 1,011
	move 2,0777774(017)
	movei 3,0777774(017)
	pushj 17,dsh_case_select
	movei 2,2
	jumpn 1,%L1435
	movei 2,0
	movei 4,0777774(017)
	skipn (4)
	jrst %L1435
	jrst %L1436
%L1463:
	movei 010,0777774(017)
	move 1,(010)
	movei 2,0
	pushj 17,pf62_child
	movem 1,(010)
	jrst %L1436
%L1464:
	move 1,011
	movei 4,0777774(017)
	move 2,(4)
	movei 3,0
	jrst %L1474
%L1465:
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
	jrst %L1467
	caie 4,1
	jrst %L1466
%L1467:
	move 1,011
	move 2,3
	movei 3,1
%L1474:
	pushj 17,dsh_exec_pipeline
	jrst %L1473
%L1466:
	caie 4,020
	jrst %L1470
	move 1,011
	pushj 17,dsh_exec_background_group
	jrst %L1473
%L1469:
	move 1,011
	movei 4,0777774(017)
	move 2,(4)
	pushj 17,dsh_define_function
%L1473:
	move 2,1
	jrst %L1435
%L1470:
	movei 2,0176
	jrst %L1435
%L1471:
	movei 2,2
%L1435:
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
	jrst %L1488
%L1486:
	move 1,011
	pushj 17,dsh_record_kw
	move 012,1
	move 1,011
	pushj 17,dsh_record_words
	add 011,1
	cail 012,1
	cail 012,010
	jrst %L1482
	aoja 010,%L1479
%L1482:
	cail 012,010
	cail 012,014
	jrst %L1479
	hrroi 1,0777772
	sojl 010,%L1476	; decrement_and_branch_until_zero
%L1479:
	addi 013,1
	camge 013,014
	jrst %L1486
%L1488:
	movem 010,3(015)
	movei 1,0
%L1476:
	movei 0,010
	hrli 0,0777773(017)
	blt 0,015
	sub 017,[6,,6]
	popj 17,

	.globl	dsh_script_init
dsh_script_init:
	push 017,010
	move 010,1
	jumpe 1,%L1489
	move 1,(1)
	pushj 17,dsh_heap_free
	setzm (010)
	setzm 1(010)
	setzm 2(010)
	setzm 3(010)
%L1489:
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
	jrst %L1494
	hrroi 1,0777773
	caile 013,037
	jrst %L1493
	addi 013,1
%L1494:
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
	jumpn 1,%L1499
	movei 6,0777771(017)
	movem 6,0777776(017)
	skipe (6)
	jrst %L1498
%L1499:
	move 1,012
	jrst %L1493
%L1498:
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
	jumpn 1,%L1501
	move 1,015
	pushj 17,dsh_heap_alloc
	move 010,1
	hrroi 1,0777773
	jumpe 010,%L1493
	caml 012,011
	jrst %L1501
	move 2,010
	move 3,016
	move 4,011
%L1509:
	move 6,(3)
	movem 6,(2)
	addi 3,1
	addi 2,1
	sojn 4,%L1509	; decrement_and_branch_until_zero
%L1501:
	jumpe 013,%L1510
	move 4,010
	add 4,011
	movsi 6,2
	movem 6,(4)
	addi 011,1
%L1510:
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
	jumpn 1,%L1516
	movei 4,0777773(017)
	move 4,(4)
	move 6,0777776(017)
	came 4,(6)
	jrst %L1516
	move 011,(011)
	move 6,0777775(017)
	camn 011,(6)
	jrst %L1515
%L1516:
	camn 010,016
	jrst %L1517
	move 1,010
	pushj 17,dsh_heap_free
	jrst %L1518
%L1517:
	move 1,010
	move 2,1(014)
	pushj 17,dsh_heap_trim
%L1518:
	skipe 1,012
	jrst %L1493
	seto 1,
	jrst %L1493
%L1515:
	camn 010,016
	jrst %L1520
	move 1,016
	pushj 17,dsh_heap_free
%L1520:
	movem 010,(014)
	move 6,0777776(017)
	add 013,(6)
	movem 013,2(014)
	movem 015,1(014)
	movei 1,0
%L1493:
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
	jrst %L1524
	move 1,2
	pushj 17,dsh_script_init
	setzb 1,(016)
	jrst %L1523
%L1524:
	move 014,dsh_nodes_active
	hrroi 1,0777773
	caile 014,017
	jrst %L1523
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
	jumpe 1,%L1528
	skipn 4,1(012)
	jrst %L1551
	move 3,010
	add 3,011
	add 3,4
	add 4,011
	move 2,011
%L1534:
	subi 3,1
	subi 4,1
	move 6,(4)
	movem 6,(3)
	came 4,2
	jrst %L1534
%L1551:
	move 015,011
	add 015,010
	setzm (012)
	jrst %L1536
%L1528:
	move 1,013
	pushj 17,dsh_heap_alloc
	move 011,1
	hrroi 1,0777773
	jumpe 011,%L1523
%L1536:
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
	jumpn 013,%L1545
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
%L1545:
	move 1,011
	pushj 17,dsh_heap_free
	move 1,013
%L1523:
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
	jumpe 1,%L1554
	jumpe 010,%L1554
	jumpe 3,%L1554
	jumpe 4,%L1554
	jumpn 015,%L1553
%L1554:
	seto 4,
	jrst %L1552
%L1553:
	setzm (015)
	move 6,0134(1)
	movem 6,(4)
	move 011,2(010)
	move 014,1(010)
	move 1,010
	pushj 17,dsh_script_append
	move 4,1
	jumpn 1,%L1552
	came 011,2(010)
	jrst %L1556
	skipe 4,3(010)
	movei 4,1
	movem 4,(015)
	jrst %L1562
%L1556:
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
	jumpn 1,%L1552
	skipn 3(010)
	jrst %L1561
	movei 6,1
	movem 6,(015)
%L1562:
	movei 4,0
	jrst %L1552
%L1561:
	move 1,013
	move 2,010
	move 3,012
	pushj 17,dsh_script_execute
	move 4,1
%L1552:
	move 1,4
	movei 0,010
	hrli 0,0777773(017)
	blt 0,015
	sub 017,[6,,6]
	popj 17,

	.globl	dsh_script_finish
dsh_script_finish:
	jumpe 1,%L1565
	jumpe 2,%L1565
	jumpn 3,%L1564
%L1565:
	seto 4,
	jrst %L1563
%L1564:
	hrroi 4,0777772
	skipn 3(2)
	jrst dsh_script_execute
%L1563:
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
	jumpn 1,%L1568
	move 1,012
	move 2,011
	movei 3,(017)
	pushj 17,dsh_script_execute
	move 010,1
%L1568:
	move 1,011
	pushj 17,dsh_script_init
	jumpn 010,%L1571
	movei 4,(017)
	move 1,(4)
	jrst %L1567
%L1571:
	movei 1,2
	move 2,[POINT 9,%LLC5,8]
	pushj 17,u_puts
	movei 1,2
	pushj 17,u_crlf
	movei 1,2
%L1567:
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
