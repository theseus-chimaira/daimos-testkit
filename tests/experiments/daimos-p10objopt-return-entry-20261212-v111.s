; Exercise original and specialized entry in the actual generated helper.
.abi native71
.text
.globl main
main:
 movei 10,0101
 movei 11,0102
 movei 12,0103
 movem 17,saved_sp_v111
 movei 1,0234
 movei 4,0567
 pushj 17,leaf_plain_v111
 caie 1,0234
 jrst fail_v111
 pushj 17,check_v111
 movei 1,0234
 movei 4,0567
 pushj 17,leaf_ret4_v111
 caie 1,0567
 jrst fail_v111
 pushj 17,check_v111
 setz 1,
 popj 17,
leaf_plain_v111:
 jsp 7,p10frame_push3_v301
 setz 10,
 setz 11,
 setz 12,
 jrst p10frame_pop3_v301
leaf_ret4_v111:
 jsp 7,p10frame_push3_v301
 setz 10,
 setz 11,
 setz 12,
 jrst p10frame_pop3_ret4_v111
check_v111:
 ; PUSHJ has added one word to the saved caller stack pointer.
 move 3,17
 sub 3,[1,,1]
 came 3,saved_sp_v111
 jrst fail_v111
 caie 10,0101
 jrst fail_v111
 caie 11,0102
 jrst fail_v111
 caie 12,0103
 jrst fail_v111
 caie 4,0567
 jrst fail_v111
 popj 17,
fail_v111:
 jrst 4,0
.bss
.globl __test_exit
__test_exit: .block 1
saved_sp_v111: .block 1
