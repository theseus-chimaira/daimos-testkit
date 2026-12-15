; Source-linked PDP-6 proof of staged MM and backing teardown.
; An accepted physical release must never be repeated after a refused
; backing detach. An MM refusal must retain the original VM owner.
        .text
        .globl main
main:
        setom   fail_mm
        pushj   17,destroy
        came    1,[-1]
        jrst    fail1
        move    1,descriptor+1
        came    1,[04000,,012000]
        jrst    fail2
        move    1,mm_owned
        caie    1,1
        jrst    fail3
        skipn   detach_calls
        jrst    retry_mm
        jrst    fail4

retry_mm:
        setzm   fail_mm
        setom   fail_detach
        pushj   17,destroy
        came    1,[-1]
        jrst    fail5
        move    1,descriptor+1
        came    1,[-1]                  ; physical VM no longer owned
        jrst    fail6
        skipn   mm_owned
        jrst    check_retired
        jrst    fail7
check_retired:
        move    1,mm_calls
        caie    1,2                    ; refused then successful release
        jrst    fail8
        move    1,detach_calls
        caie    1,1
        jrst    fail9
        move    1,backing_owned
        caie    1,1                    ; detach refusal retains record
        jrst    fail10

retry_backing:
        setzm   fail_detach
        pushj   17,destroy
        jumpn   1,fail11
        move    1,descriptor+1
        came    1,[-1]
        jrst    fail12
        move    1,mm_calls
        caie    1,2                    ; never free physical base twice
        jrst    fail13
        move    1,detach_calls
        caie    1,2
        jrst    fail14
        skipn   backing_owned
        jrst    pass
        jrst    fail15
pass:
        setz    1,
        popj    17,
fail1: movei 1,1
        popj 17,
fail2: movei 1,2
        popj 17,
fail3: movei 1,3
        popj 17,
fail4: movei 1,4
        popj 17,
fail5: movei 1,5
        popj 17,
fail6: movei 1,6
        popj 17,
fail7: movei 1,7
        popj 17,
fail8: movei 1,010
        popj 17,
fail9: movei 1,011
        popj 17,
fail10: movei 1,012
        popj 17,
fail11: movei 1,013
        popj 17,
fail12: movei 1,014
        popj 17,
fail13: movei 1,015
        popj 17,
fail14: movei 1,016
        popj 17,
fail15: movei 1,017
        popj 17,

destroy:
        movei   1,descriptor
        movei   2,2
        pushj   17,vm_space_destroy
        popj    17,

bad_mode:
        seto    1,
        popj    17,

        .globl fs_provider_reg_call
fs_provider_reg_call:
        seto    1,                     ; unavailable XIP provider
        popj    17,

        .globl mm_free
mm_free:
        aos     mm_calls
        caie    1,012000
        jrst    bad_mm
        caie    2,1
        jrst    bad_mm
        caie    3,2
        jrst    bad_mm
        skipn   fail_mm
        jrst    free_mm
bad_mm:
        movni   1,5
        popj    17,
free_mm:
        skipn   mm_owned
        jrst    bad_mm
        setzm   mm_owned
        setz    1,
        popj    17,

        .globl proc_swap_detach
proc_swap_detach:
        caie    1,2
        jrst    bad_mode
        aos     detach_calls
        skipn   fail_detach
        jrst    detach_ok
        seto    1,
        popj    17,
detach_ok:
        setzm   backing_owned
        setz    1,
        popj    17,

        .data
        .globl proc_storage_runtime
proc_storage_runtime: .word storage_modes
        .word 3
storage_modes: .word 0               ; exact RESIDENT mode, slot two
        .globl kconst_2_2
kconst_2_2: .word 2,,2
descriptor: .word 0
        .word 04000,,012000
        .word 0
mm_owned: .word 1
backing_owned: .word 1
fail_mm: .word 0
fail_detach: .word 0
mm_calls: .word 0
detach_calls: .word 0
        .bss
        .globl __test_exit
__test_exit: .block 1
