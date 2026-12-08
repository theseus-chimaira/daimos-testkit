	.abi native71
	.text
	.globl	dsh_read_line
dsh_read_line:
	jumpe 1,%L2
	movei 2,dsh_transient_v43+1
	movei 3,036
	pushj 17,u_text_getpacked
	jrst %L3
%L2:
	movei 2,dsh_transient_v43+1
	movei 3,036
	pushj 17,u_text_getpacked_fd
%L3:
	move 4,1
	jumpl 1,%L1
	movem 1,dsh_transient_v43
	movei 4,0
%L1:
	move 1,4
	popj 17,

%LLC0:
	.word	0104123110072
	.word	040123131116
	.word	0124101130000
dsh_run_loop:
	add 017,[7,,7]
	movei 0,0777772(017)
	hrli 0,010
	blt 0,0777775(017)
	move 010,1
	move 013,2
	move 011,3
	move 1,3
	pushj 17,dsh_script_init
	setzm 0777776(017)
	skipe 0136(010)
	jrst %L23
%L42:
	jumpe 013,%L26
	move 1,010
	move 2,0777776(017)
	pushj 17,dsh_put_prompt
	move 1,010
	pushj 17,dsh_getline_tty
	jrst %L27
%L26:
	movei 1,0
	pushj 17,dsh_read_line
%L27:
	jumpl 1,%L23
	jumple 1,%L29
	movei 6,1
	movem 6,0132(010)
	move 1,011
	pushj 17,dsh_script_init
	setzm 0777776(017)
	jrst %L22
%L29:
	movei 012,0777776(017)
	movem 012,(017)
	move 1,010
	move 2,011
	movei 3,dsh_transient_v43
	movei 4,0777777(017)
	pushj 17,dsh_script_feed
	jumpe 1,%L35
	movei 1,2
	move 2,[POINT 9,%LLC0,8]
	pushj 17,u_puts
	movei 1,2
	pushj 17,u_crlf
	movei 6,2
	movem 6,0132(010)
	move 1,011
	pushj 17,dsh_script_init
	setzm (012)
	jrst %L22
%L35:
	movei 4,0777777(017)
	move 4,(4)
	movem 4,0132(010)
%L22:
	skipn 0136(010)
	jrst %L42
%L23:
	skipe 0136(010)
	jrst %L43
	skipn 2(011)
	jrst %L43
	move 1,010
	move 2,011
	movei 3,0777777(017)
	pushj 17,dsh_script_finish
	jumpn 1,%L46
	movei 4,0777777(017)
	move 4,(4)
	jrst %L47
%L46:
	movei 4,2
%L47:
	movem 4,0132(010)
%L43:
	move 1,011
	pushj 17,dsh_script_init
	jumpn 013,%L48
	movei 1,0
	pushj 17,dsys_close
%L48:
	skipn 0136(010)
	jrst %L49
	move 1,0137(010)
	jrst %L50
%L49:
	move 1,0132(010)
%L50:
	movei 0,010
	hrli 0,0777772(017)
	blt 0,013
	sub 017,[7,,7]
	popj 17,

	.globl	main
main:
	add 017,[032,,032]
	movei 0,0777747(017)
	hrli 0,010
	blt 0,0777753(017)
	move 010,1
	move 011,2
	move 012,3
	pushj 17,__main
	setzm 0777754(017)
	setzm 0777755(017)
	setzm 0777756(017)
	setzm 0777757(017)
	movei 014,0777754(017)
	move 1,014
	pushj 17,dsh_script_workspace_set
	movei 013,0777760(017)
	movem 011,(017)
	movem 012,0777777(017)
	movei 1,dsh_main_state
	movei 2,dsh_transient_v43
	move 3,013
	move 4,010
	pushj 17,dsh_start_prepare
	move 010,1
	move 4,1
	jumpn 1,%L52
	move 4,0777760(017)
	caie 4,4
	jrst %L60
	movei 1,dsh_main_state
	pushj 17,dsh_ir_worker_v62
	jrst %L103
%L60:
	move 6,0777760(017)
	cail 6,1
	cail 6,3
	jrst %L65
	caie 4,2
	jrst %L66
	movei 1,1
	pushj 17,u_text_sink_attach
	movei 4,2
	jumpn 1,%L52
%L66:
	movei 1,dsh_main_state
	movei 2,dsh_transient_v43
	move 3,014
	pushj 17,dsh_execute_line
	move 010,1
	move 6,0777760(017)
	caie 6,2
	jrst %L77
	pushj 17,u_text_sink_detach
	movei 4,2
	jumpn 1,%L52
%L77:
	move 1,010
	jrst %L102
%L65:
	caie 4,3
	jrst %L80
	addi 013,3
	movei 1,dsh_main_state
	move 2,013
	pushj 17,dsh_execute_file
%L103:
	move 010,1
%L102:
	skipe dsh_main_state+0136
	move 1,dsh_main_state+0137
	move 4,1
	jrst %L52
%L80:
	skipn 0777761(017)
	jrst %L91
	pushj 17,dsh_interactive_enter_tty
	movei 4,1
	jumpn 1,%L52
%L91:
	skipe 2,0777762(017)
	jrst %L93
	skipn 0777761(017)
	jrst %L92
%L93:
	movei 1,dsh_main_state
	move 3,0777761(017)
	pushj 17,dsh_interactive_begin
%L92:
	movei 1,dsh_main_state
	move 2,0777761(017)
	move 3,014
	pushj 17,dsh_run_loop
	move 010,1
	skipn 0777761(017)
	jrst %L100
	movei 1,027
	movei 2,7
	pushj 17,dsys_procctl
%L100:
	move 4,010
%L52:
	move 1,4
	movei 0,010
	hrli 0,0777747(017)
	blt 0,014
	sub 017,[032,,032]
	popj 17,

	.comm	dsh_transient_v43, 192
	.bss
dsh_main_state:
	.space	400
