	.abi native71
	.data
	.align	2
bundle_path:
	.long	16
	.long	16976919845
	.long	48579689007
	.long	58724524032
	.text
	.globl	dsh_overlay_reserve_streams
dsh_overlay_reserve_streams:
	add 017,[6,,6]
	movem 010,0777773(017)
	movem 011,0777774(017)
	movem 012,0777775(017)
	move 011,1
	movei 012,0
	move 1,2(1)
	caile 1,2
	jrst %L3
	movei 010,0777776(017)
%L6:
	pushj 17,dsys_dup
	jumpl 1,%L3
	move 6,2(011)
	movem 6,(010)
	addi 010,1
	addi 012,1
	movem 1,2(011)
	caig 1,2
	jrst %L6
%L3:
	jumpe 012,%L15
	movei 010,0777776(017)
	add 010,012
	movei 012,0777776(017)
%L10:
	subi 010,1
	move 1,(010)
	pushj 17,dsys_close
	came 010,012
	jrst %L10
%L15:
	move 011,2(011)
	movei 6,2
	camg 011,6
	tdza 1,1
	movei 1,1
	subi 1,1
	move 010,0777773(017)
	move 011,0777774(017)
	move 012,0777775(017)
	sub 017,[6,,6]
	popj 17,

%LLC0:
	.word	0104123110072
	.word	040117126105
	.word	0122114101131
	.word	0
	.globl	dsh_start_prepare
dsh_start_prepare:
	add 017,[026,,026]
	movei 0,0777753(017)
	hrli 0,010
	blt 0,0777756(017)
	move 012,3
	movei 3,0777760(017)
	hrli 3,0777757(017)
	setzm 0777757(017)
	blt 3,0777766(017)
	setom 0777761(017)
	movei 6,1
	movem 6,0777767(017)
	movem 1,0777770(017)
	movem 2,0777771(017)
	movem 012,0777772(017)
	movem 4,0777773(017)
	move 6,0777751(017)
	movem 6,0777774(017)
	move 6,0777750(017)
	movem 6,0777775(017)
	movei 011,0777757(017)
	movei 6,02710
	movem 6,(017)
	move 6,dsh_interactive_manifest_v31+3
	hrrzm 6,0777777(017)
	move 1,011
	movei 2,bundle_path
	movei 3,das_overlay_manifest_v1
	movei 4,das_overlay_window_v1
	pushj 17,das_overlay_open_chain_v32
	jumpn 1,%L22
	move 1,011
	pushj 17,dsh_overlay_reserve_streams
	jumpn 1,%L30
	movei 010,0777767(017)
	move 3,010
	jumpe 010,%L27
	tlo 3,0331100
%L27:
	move 1,011
	movei 2,0
	movei 4,0777776(017)
	pushj 17,das_overlay_call_v1
	jumpn 1,%L30
	movei 013,0777776(017)
	skipn (013)
	jrst %L31
	move 1,011
	pushj 17,das_overlay_close_v1
	move 1,(013)
	jrst %L16
%L31:
	skipe 2(012)
	jrst %L34
	skipn 1(012)
	jrst %L33
%L34:
	pushj 17,dsh_interactive_reserve_v31
	jumpn 1,%L30
%L33:
	movei 6,2
	movem 6,0777767(017)
	skipe 3,010
	tlo 3,0331100
	move 1,011
	movei 2,0
	movei 4,0777776(017)
	pushj 17,das_overlay_call_v1
	jumpn 1,%L30
	skipe (013)
	jrst %L30
	move 1,011
	movei 2,1
	movei 3,0
	movei 4,0777776(017)
	pushj 17,das_overlay_call_v1
	jumpn 1,%L30
	skipe (013)
	jrst %L30
	skipe 2(012)
	jrst %L46
	skipn 1(012)
	jrst %L45
%L46:
	move 1,011
	pushj 17,dsh_interactive_load_v31
	jumpn 1,%L30
%L45:
	move 1,011
	pushj 17,das_overlay_close_v1
	jumpn 1,%L22
	move 6,das_overlay_manifest_v1+012
	movei 6,das_overlay_window_v1(6)
	movem 6,parser_entry
	movei 1,0
	jrst %L16
%L30:
	movei 1,0777757(017)
	pushj 17,das_overlay_close_v1
%L22:
	movei 1,2
	move 2,[POINT 9,%LLC0,8]
	pushj 17,u_puts
	movei 1,2
	pushj 17,u_crlf
	movei 1,2
%L16:
	movei 0,010
	hrli 0,0777753(017)
	blt 0,013
	sub 017,[026,,026]
	popj 17,

	.globl	pf63_lex
pf63_lex:
	add 017,[013,,013]
	movei 6,1
	movem 6,0777766(017)
	movem 1,0777767(017)
	movem 2,0777770(017)
	movem 3,0777771(017)
	movem 4,0777772(017)
	move 6,0777764(017)
	movem 6,0777773(017)
	move 6,0777763(017)
	movem 6,0777774(017)
	movei 1,0777766(017)
	jumpe 1,%L58
	tlo 1,0331100
%L58:
	pushj 17,@parser_entry
	sub 017,[013,,013]
	popj 17,

	.globl	pf63_parse
pf63_parse:
	add 017,[013,,013]
	movei 6,2
	movem 6,0777766(017)
	movem 1,0777767(017)
	move 6,0777756(017)
	movem 6,0777770(017)
	movem 2,0777771(017)
	movem 3,0777772(017)
	movem 4,0777773(017)
	move 6,0777764(017)
	movem 6,0777774(017)
	move 6,0777760(017)
	movem 6,0777775(017)
	move 6,0777763(017)
	movem 6,0777776(017)
	move 6,0777762(017)
	movem 6,0777777(017)
	move 6,0777761(017)
	movem 6,(017)
	movei 1,0777766(017)
	jumpe 1,%L61
	tlo 1,0331100
%L61:
	pushj 17,@parser_entry
	sub 017,[013,,013]
	popj 17,

	.comm	das_overlay_window_v1, 5920
	.bss
parser_entry:
	.space	4
