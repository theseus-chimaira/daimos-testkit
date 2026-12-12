; Production seven-register return tail with zero, two and thirteen locals.
        .text
        .globl main
main:
        move 10,[012345670123]
        move 11,[076543210765]
        move 12,[-1]
        movei 13,0
        move 14,[0400000000000]
        move 15,[0333333333333]
        move 16,[0555555555555]
        movem 17,saved_sp
        pushj 17,frame_zero
        pushj 17,check_frame
        jumpn 1,bad
        pushj 17,frame_two
        pushj 17,check_frame
        jumpn 1,bad
        pushj 17,frame_thirteen
        pushj 17,check_frame
        jumpn 1,bad
        pushj 17,frame_six_zero_v34
        pushj 17,check_frame
        jumpn 1,bad
        pushj 17,frame_six_one_v34
        pushj 17,check_frame
        jumpn 1,bad
        pushj 17,frame_six_path_v34
        pushj 17,check_frame
        popj 17,
frame_six_zero_v34:
        add 17,kconst_6_6
        movei 0,-5(17)
        hrli 0,10
        blt 0,(17)
        jrst clobber_six_v34
frame_six_one_v34:
        add 17,kconst_7_7
        movei 0,-6(17)
        hrli 0,10
        blt 0,-1(17)
        setom (17)
        sub 17,kconst_1_1
        jrst clobber_six_v34
frame_six_path_v34:
        add 17,[0127,,0127]
        movei 0,-0126(17)
        hrli 0,10
        blt 0,-0121(17)
        setom (17)
        sub 17,[0121,,0121]
clobber_six_v34:
        setz 10,
        setz 11,
        setz 12,
        seto 13,
        setz 14,
        setz 15,
        move 1,[-5]
        move 2,[012345670123]
        movei 3,3
        movei 4,4
        movei 5,5
        movei 6,6
        movei 7,7
        jrst kret_restore6_v20261211_34
frame_zero:
        add 17,kconst_7_7
        movei 0,-6(17)
        hrli 0,10
        blt 0,(17)
        jrst clobber
frame_two:
        add 17,[011,,011]
        movei 0,-010(17)
        hrli 0,10
        blt 0,-2(17)
        setom -1(17)
        setom (17)
        sub 17,kconst_2_2
        jrst clobber
frame_thirteen:
        add 17,[024,,024]
        movei 0,-023(17)
        hrli 0,10
        blt 0,-015(17)
        setom (17)
        sub 17,kconst_15_15
clobber:
        setz 10,
        setz 11,
        setz 12,
        seto 13,
        setz 14,
        setz 15,
        setz 16,
        move 1,[-5]
        move 2,[012345670123]
        movei 3,3
        movei 4,4
        movei 5,5
        movei 6,6
        movei 7,7
        jrst kret_restore7_v20261211_31
check_frame:
        came 1,[-5]
        jrst bad
        came 2,[012345670123]
        jrst bad
        caie 3,3
        jrst bad
        caie 4,4
        jrst bad
        caie 5,5
        jrst bad
        caie 6,6
        jrst bad
        caie 7,7
        jrst bad
        came 10,[012345670123]
        jrst bad
        came 11,[076543210765]
        jrst bad
        came 12,[-1]
        jrst bad
        jumpe 13,check_remaining
        jrst bad
check_remaining:
        came 14,[0400000000000]
        jrst bad
        came 15,[0333333333333]
        jrst bad
        came 16,[0555555555555]
        jrst bad
        move 0,17
        sub 0,kconst_1_1
        came 0,saved_sp
        jrst bad
        setz 1,
        popj 17,
bad:    movei 1,1
        popj 17,
        .bss
saved_sp: .block 1

        .globl __test_exit
__test_exit: .block 1
