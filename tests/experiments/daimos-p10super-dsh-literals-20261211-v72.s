; Fixed regression of the V72 resident pool's numeric and byte-pointer
; operands against the original literal spelling. No DSH system run.
.text
.globl main
main:
        move 3,p10literal_777777777777_v72
        camn 3,[-1]
         jrst literal2_v72
        jrst fail_v72
literal2_v72:
        move 3,p10literal_777777777776_v72
        camn 3,[-2]
         jrst literal3_v72
        jrst fail_v72
literal3_v72:
        move 3,p10literal_400000000001_v72
        camn 3,[-0377777777777]
         jrst mask_v72
        jrst fail_v72
mask_v72:
        seto 3,
        and 3,p10literal_000020000000_v72
        camn 3,[020000000]
         jrst pointers_v72
        jrst fail_v72
pointers_v72:
        movei 1,word_v72
        move 2,1
        ldb 3,[POINT 4,(1),17]
        ldb 4,p10literal_220401000000_v72
        came 3,4
         jrst fail_v72
        ldb 3,[POINT 10,(2),30]
        ldb 4,p10literal_051202000000_v72
        came 3,4
         jrst fail_v72
        ldb 3,[POINT 5,(2),20]
        ldb 4,p10literal_170502000000_v72
        came 3,4
         jrst fail_v72
        push 17,010
        movei 010,word_v72
        ldb 3,[POINT 4,(010),17]
        ldb 4,p10literal_220410000000_v72
        came 3,4
         jrst fail_saved_v72
        move 5,word_v72
        movem 5,copy_v72
        movei 3,013
        dpb 3,[POINT 4,(010),17]
        movei 010,copy_v72
        dpb 3,p10literal_220410000000_v72
        move 3,word_v72
        came 3,copy_v72
         jrst fail_saved_v72
        pop 17,010
        setz 1,
        popj 17,
fail_saved_v72:
        pop 17,010
fail_v72:
        movei 1,1
        popj 17,
.data
word_v72: .word 0123456701234
copy_v72: .word 0
.bss
.globl __test_exit
__test_exit: .block 1
