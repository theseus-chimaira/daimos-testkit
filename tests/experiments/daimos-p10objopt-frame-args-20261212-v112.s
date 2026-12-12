; Exercise both actual V112 specialized native71 entry helpers.
.abi native71
.text
.globl main
main:
 movei 10,0101
 movei 11,0102
 movei 12,0103
 movem 17,saved_sp_v112
 movei 1,0234
 movei 2,0567
 pushj 17,leaf2_v112
 pushj 17,check_v112
 movei 1,0234
 movei 2,0567
 pushj 17,leaf3_v112
 pushj 17,check_v112
 setz 1,
 popj 17,
leaf2_v112:
 jsp 7,p10frame_push2_v301_args_v112
 caie 11,0234
 jrst fail_v112
 caie 10,0567
 jrst fail_v112
 move 3,-1(17)
 caie 3,0101
 jrst fail_v112
 move 3,0(17)
 caie 3,0102
 jrst fail_v112
 caie 1,0234
 jrst fail_v112
 caie 2,0567
 jrst fail_v112
 jrst p10frame_pop2_v301
leaf3_v112:
 jsp 7,p10frame_push3_v301_args_v112
 caie 10,0234
 jrst fail_v112
 caie 12,0567
 jrst fail_v112
 move 3,-2(17)
 caie 3,0101
 jrst fail_v112
 move 3,-1(17)
 caie 3,0102
 jrst fail_v112
 move 3,0(17)
 caie 3,0103
 jrst fail_v112
 caie 1,0234
 jrst fail_v112
 caie 2,0567
 jrst fail_v112
 jrst p10frame_pop3_v301
check_v112:
 move 3,17
 sub 3,[1,,1]
 came 3,saved_sp_v112
 jrst fail_v112
 caie 10,0101
 jrst fail_v112
 caie 11,0102
 jrst fail_v112
 caie 12,0103
 jrst fail_v112
 popj 17,
fail_v112:
 jrst 4,0
.bss
.globl __test_exit
__test_exit: .block 1
saved_sp_v112: .block 1
