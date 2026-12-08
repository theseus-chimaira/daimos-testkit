; Private native RUN environment encoder. AC1 block, AC2 capacity,
; AC3 used pointer, AC4 native variable descriptor. The shared libc
; join handles canonical padding and the unaligned NAME=VALUE payload.
        .text
        .globl dsh_append_env_record_v88
dsh_append_env_record_v88:
        ldb 5,[POINT 7,(4),17]  ; name length, bits 18..24
        ldb 6,[POINT 7,(4),10]  ; value length, bits 25..31
        caile 5,0100
         jrst env_bad_v88
        caile 6,0100
         jrst env_bad_v88
        move 7,5
        add 7,6
        aoj 7,
        caile 7,0146
         jrst env_bad_v88
        hrrz 4,(4)
        jumpe 4,env_bad_v88
        push 17,10
        push 17,11
        push 17,12
        move 10,3
        move 11,7
        addi 11,5
        idivi 11,6              ; AC12 holds remainder
        aoj 11,
        add 11,(10)
        caile 11,0300
         jrst env_pop_bad_v88
        camle 11,2
         jrst env_count_v88
        add 1,(10)
        movem 7,(1)
        aoj 1,
        push 17,6              ; right length, sixth arg
        move 3,5
        addi 5,5
        idivi 5,6
        add 5,4
        push 17,5              ; right pointer, fifth arg
        move 2,4
        movei 4,035
        pushj 17,u_s6_join
        sub 17,[2,,2]
env_count_v88:
        movem 11,(10)
        setz 1,
        jrst env_return_v88
env_pop_bad_v88:
        seto 1,
env_return_v88:
        pop 17,12
        pop 17,11
        pop 17,10
        popj 17,
env_bad_v88:
        seto 1,
        popj 17,
