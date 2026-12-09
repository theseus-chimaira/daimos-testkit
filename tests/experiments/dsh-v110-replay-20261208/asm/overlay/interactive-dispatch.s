	.abi native71
	.text
	.globl	dsh_interactive_load_v31
dsh_interactive_load_v31:
	add 017,[3,,3]
	movem 010,0777776(017)
	movem 011,0777777(017)
	move 010,1
	hlrz 011,dsh_interactive_manifest_v31+2
	movei 2,dsh_interactive_manifest_v31
	move 3,011
	hrrz 4,dsh_interactive_manifest_v31+2
	pushj 17,das_overlay_next_v32
	jumpn 1,%L4
	move 1,010
	setzb 2,3
	movei 4,(017)
	pushj 17,das_overlay_call_v1
	jumpn 1,%L4
	movei 4,(017)
	skipn (4)
	jrst %L3
%L4:
	seto 1,
	jrst %L1
%L3:
	add 011,dsh_interactive_manifest_v31+6
	movem 011,interactive_entry
	movei 1,0
%L1:
	move 010,0777776(017)
	move 011,0777777(017)
	sub 017,[3,,3]
	popj 17,

	.globl	dsh_history_discard
dsh_history_discard:
	popj 17,

	.globl	dsh_interactive_enter_tty
dsh_interactive_enter_tty:
	movei 1,027
	movei 2,0
	pushj 17,dsys_procctl
	skipe 1
	movei 1,1
	popj 17,

interactive_call:
	add 017,[4,,4]
	move 6,1
	seto 1,
	skipn 7,interactive_entry
	jrst %L13
	movem 6,0777775(017)
	movem 2,0777776(017)
	movem 3,0777777(017)
	movem 4,(017)
	movei 1,0777775(017)
	jumpe 1,%L15
	tlo 1,0331100
%L15:
	pushj 17,(7)
%L13:
	sub 017,[4,,4]
	popj 17,

	.globl	dsh_put_prompt
dsh_put_prompt:
	move 4,1
	move 3,2
	movei 1,1
	move 2,4
	movei 4,0
	jrst interactive_call

	.globl	dsh_getline_tty
dsh_getline_tty:
	move 2,1
	movei 1,2
	setzb 3,4
	jrst interactive_call

	.globl	dsh_interactive_begin
dsh_interactive_begin:
	move 6,1
	move 7,2
	move 4,3
	movei 1,3
	move 2,6
	move 3,7
	jrst interactive_call

	.bss
interactive_entry:
	.space	4
