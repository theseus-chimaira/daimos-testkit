; Startup with 2 argv records and 1 environment record, including empty
; and multiword strings. Check exact pointers, copied words and stack.
        .text
        .globl main
main:
        movei 1,descriptor
        movei 2,records
        move 3,[2,,1]
        movei 4,result
        pushj 17,vm_space_startup
        jumpn 1,bad1
        movei 2,0
check_result:
        move 1,result(2)
        came 1,expected_result(2)
        jrst bad1
        aoj 2,
        caige 2,4
        jrst check_result
        setz 2,
check_image:
        move 1,vm+02000(2)
        came 1,expected_image(2)
        jrst bad2
        aoj 2,
        caige 2,013
        jrst check_image
        ; Environment only; pointer slot and NULL still required.
        movei 1,descriptor
        movei 2,records
        movei 3,1
        movei 4,result
        pushj 17,vm_space_startup
        jumpn 1,bad3
        skipe result
        jrst bad3
        skipe result+1
        jrst bad3
        move 1,result+2
        caie 1,02001
        jrst bad3
        move 1,result+3
        caie 1,02003
        jrst bad3
        move 1,vm+02001
        caie 1,02003
        jrst bad3
        skipe vm+02002
        jrst bad3
        ; XIP: neither result rejection nor success may write shared VM.
        setom pinned
        move 1,[012345670123]
        movem 1,vm+02000
        movei 1,descriptor
        movei 2,records
        move 3,[1,,0]
        movei 4,result
        pushj 17,vm_space_startup
        came 1,[-1]
        jrst bad4
        movei 1,descriptor
        movei 2,records
        movei 3,1
        movei 4,result
        pushj 17,vm_space_startup
        came 1,[-1]
        jrst bad4
        movei 1,descriptor
        setz 2,
        setz 3,
        movei 4,result
        pushj 17,vm_space_startup
        jumpn 1,bad4
        skipe result
        jrst bad4
        skipe result+1
        jrst bad4
        skipe result+2
        jrst bad4
        move 1,result+3
        caie 1,02000
        jrst bad4
        move 1,vm+02000
        came 1,[012345670123]
        jrst bad4
        setz 1,
        popj 17,
bad1: movei 1,1
        popj 17,
bad2: movei 1,2
        popj 17,
bad3: movei 1,3
        popj 17,
bad4: movei 1,4
        popj 17,
        .globl fs_provider_reg_call
fs_provider_reg_call:
        caie 6,031
        halt .
        caie 7,4
        halt .
        caie 1,vm
        halt .
        setz 1,
        skipe pinned
        movei 1,1
        popj 17,
        .data
descriptor: .word 0
        .word 04000,,vm
        .word 0
records: .word 0
        .word 7
        .word 012345670123
        .word 076543210765
        .word 1
        .word 0550000000000
expected_result: .word 2
        .word 02001
        .word 02003
        .word 02012
expected_image: .word 2,,1
        .word 02005
        .word 02006
        .word 02011
        .word 0
        .word 0
        .word 7
        .word 012345670123
        .word 076543210765
        .word 1
        .word 0550000000000
        .bss
pinned: .block 1
result: .block 4
vm: .block 04000
        .globl __test_exit
__test_exit: .block 1
