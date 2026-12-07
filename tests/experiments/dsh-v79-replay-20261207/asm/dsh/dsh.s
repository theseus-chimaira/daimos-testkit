	.abi native71
	.text
	.globl	dsh_read_line
dsh_read_line:
	movei 2,dsh_transient_v43+1
	movei 3,036
	pushj 17,u_text_getpacked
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
	add 017,[032,,032]
	movei 0,0777747(017)
	hrli 0,010
	blt 0,0777752(017)
	move 010,1
	move 012,2
	move 011,3
	setom 0777753(017)
	jumpn 2,%L12
	movei 1,0777753(017)
	pushj 17,u_text_open_fd
	movei 4,2
	jumpn 1,%L11
%L12:
	move 1,011
	pushj 17,dsh_script_init
	setzm 0777776(017)
	skipe 0140(010)
	jrst %L16
%L37:
	jumpe 012,%L19
	move 1,010
	move 2,0777776(017)
	pushj 17,dsh_put_prompt
	move 1,010
	pushj 17,dsh_getline_tty
	jrst %L20
%L19:
	movei 1,0777753(017)
	pushj 17,dsh_read_line
%L20:
	jumpl 1,%L16
	jumple 1,%L24
	movei 6,1
	movem 6,0134(010)
	move 1,011
	pushj 17,dsh_script_init
	setzm 0777776(017)
	jrst %L15
%L24:
	movei 013,0777776(017)
	movem 013,(017)
	move 1,010
	move 2,011
	movei 3,dsh_transient_v43
	movei 4,0777777(017)
	pushj 17,dsh_script_feed
	jumpe 1,%L30
	movei 1,2
	move 2,[POINT 9,%LLC0,8]
	pushj 17,u_puts
	movei 1,2
	pushj 17,u_crlf
	movei 6,2
	movem 6,0134(010)
	move 1,011
	pushj 17,dsh_script_init
	setzm (013)
	jrst %L15
%L30:
	movei 4,0777777(017)
	move 4,(4)
	movem 4,0134(010)
%L15:
	skipn 0140(010)
	jrst %L37
%L16:
	skipe 0140(010)
	jrst %L38
	skipn 2(011)
	jrst %L38
	move 1,010
	move 2,011
	movei 3,0777777(017)
	pushj 17,dsh_script_finish
	jumpn 1,%L41
	movei 4,0777777(017)
	move 4,(4)
	jrst %L42
%L41:
	movei 4,2
%L42:
	movem 4,0134(010)
%L38:
	move 1,011
	pushj 17,dsh_script_init
	jumpn 012,%L43
	movei 1,0777753(017)
	pushj 17,u_text_close
%L43:
	skipn 0140(010)
	jrst %L46
	move 1,0141(010)
	jrst %L47
%L46:
	move 1,0134(010)
%L47:
	move 4,1
%L11:
	move 1,4
	movei 0,010
	hrli 0,0777747(017)
	blt 0,013
	sub 017,[032,,032]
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
	jumpn 1,%L49
	move 4,0777760(017)
	caie 4,4
	jrst %L57
	movei 1,dsh_main_state
	pushj 17,dsh_ir_worker_v62
	jrst %L100
%L57:
	move 6,0777760(017)
	cail 6,1
	cail 6,3
	jrst %L62
	caie 4,2
	jrst %L63
	movei 1,1
	pushj 17,u_text_sink_attach
	movei 4,2
	jumpn 1,%L49
%L63:
	movei 1,dsh_main_state
	movei 2,dsh_transient_v43
	move 3,014
	pushj 17,dsh_execute_line
	move 010,1
	move 6,0777760(017)
	caie 6,2
	jrst %L74
	pushj 17,u_text_sink_detach
	movei 4,2
	jumpn 1,%L49
%L74:
	move 1,010
	jrst %L99
%L62:
	caie 4,3
	jrst %L77
	addi 013,3
	movei 1,dsh_main_state
	move 2,013
	pushj 17,dsh_execute_file
%L100:
	move 010,1
%L99:
	skipe dsh_main_state+0140
	move 1,dsh_main_state+0141
	move 4,1
	jrst %L49
%L77:
	skipn 0777761(017)
	jrst %L88
	pushj 17,dsh_interactive_enter_tty
	movei 4,1
	jumpn 1,%L49
%L88:
	skipe 2,0777762(017)
	jrst %L90
	skipn 0777761(017)
	jrst %L89
%L90:
	movei 1,dsh_main_state
	move 3,0777761(017)
	pushj 17,dsh_interactive_begin
%L89:
	movei 1,dsh_main_state
	move 2,0777761(017)
	move 3,014
	pushj 17,dsh_run_loop
	move 010,1
	skipn 0777761(017)
	jrst %L97
	movei 1,027
	movei 2,7
	pushj 17,dsys_procctl
%L97:
	move 4,010
%L49:
	move 1,4
	movei 0,010
	hrli 0,0777747(017)
	blt 0,014
	sub 017,[032,,032]
	popj 17,

	.comm	dsh_transient_v43, 192
	.bss
dsh_main_state:
	.space	408
