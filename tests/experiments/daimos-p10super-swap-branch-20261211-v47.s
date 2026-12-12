.text
.globl main
main:
 movei 17,__stack-1
 hrli 17,-0400
 movei 1,__run
 pushj 17,proc_swap_exchange_preflight_v791
 jumpn 1,fail
 ; Force the final MM call to refuse, not an earlier consistency check.
 movei 2,1
 movem 2,force_mm_v47
 movei 1,__run
 pushj 17,proc_swap_exchange_preflight_v791
 came 1,[-1]
 jrst fail
 movei 2,2
 came 2,mm_calls_v47
 jrst fail
 setzm force_mm_v47
 movei 2,077
 movem 2,__account+2
 movei 1,__run
 pushj 17,proc_swap_exchange_preflight_v791
 camn 1,[-1]
 jrst restore
 jrst fail
restore:
 movei 2,3
 movem 2,__account+2
 movei 2,3
 movem 2,__publish+3
 movei 1,__run
 pushj 17,proc_swap_exchange_preflight_v791
 camn 1,[-1]
 jrst pass
 jrst fail
pass:
 setz 1,
 jrst done
fail:
 movei 1,1
done:
 movem 1,__test_exit
 jrst 4,0
.data
__run: .word __stage
 .word __commit
__stage: .word __prep
 .word __transfer
__commit: .word __prep
 .word __pure
 .word __records
 .word __account
 .word __publish
__prep: .word 02000
 .word 1
 .word 2
 .word 04000
 .word 06000
 .word 010
 .word 2
 .word 3
 .word 1
__transfer: .word 010
 .word 02000
 .word 02200
 .word 3
 .word 2
 .word 0
 .word 1
__pure: .word 01234
 .word 02000
 .word 03000
 .word 0200
__records: .word 03000
 .word 04000
 .word 05000
 .word 06000
 .word 02000
 .word 010
 .word 3
 .word 01234
__account: .word 010
 .word 2
 .word 3
 .word 1
__publish: .word 03000
 .word 04000
 .word 1
 .word 2
 .word 02000
.bss
.globl __test_exit
__test_exit: .block 1
force_mm_v47: .block 1
mm_calls_v47: .block 1
__stack: .block 0400
.text
.globl mm_process_verify_pinned_v792
mm_process_verify_pinned_v792:
 aos mm_calls_v47
 movei 4,02000
 came 1,4
 jrst bad_mm
 movei 4,1
 came 2,4
 jrst bad_mm
 movei 4,04000
 came 3,4
 jrst bad_mm
 skipn force_mm_v47
 jrst mm_success_v47
 jrst bad_mm
mm_success_v47:
 setz 1,
 popj 17,
bad_mm:
 seto 1,
 popj 17,
