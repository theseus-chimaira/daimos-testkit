; Standalone PDP-6 CPU fixture, not a DAIMOS monitor implementation.
; The test runner supplies length and read-only backing words at 050000.
; AC1..AC7 are volatile. Return values use AC1.
        .text
        .globl dsys_open
        .globl dsys_close
        .globl dsys_seek
        .globl dsys_read_words
        .globl dsys_writechar
        .globl dsys_exit

dsys_open:
        setzm fixture_pos_v1
        movei 1,3
        popj 17,

dsys_close:
        setz 1,
        popj 17,

dsys_seek:
        jumpe 3,fixture_seek_v1
        cain 3,2
         add 2,050000
        cain 3,2
         jrst fixture_seek_v1
        jrst fixture_error_v1
fixture_seek_v1:
        jumpl 2,fixture_error_v1
        camle 2,050000
         jrst fixture_error_v1
        movem 2,fixture_pos_v1
        move 1,2
        popj 17,

dsys_read_words:
        ; Force short reads, including directory and payload.
        move 4,fixture_pos_v1
        move 5,050000
        sub 5,4
        jumple 5,fixture_eof_v1
        camle 3,5
         move 3,5
        caile 3,3
         movei 3,3
        move 1,3
fixture_read_loop_v1:
        move 6,050001(4)
        movem 6,0(2)
        ; Optional one-shot fault: corrupt a parent payload word only
        ; after its first successful transfer. The restore must fail.
        skipe 047777
         came 4,047777
          jrst fixture_read_next_v1
        setzm 047777
        setcm 6,6
        movem 6,050001(4)
fixture_read_next_v1:
        aoj 4,
        aoj 2,
        sojg 3,fixture_read_loop_v1
        movem 4,fixture_pos_v1
        popj 17,
fixture_eof_v1:
        setz 1,
        popj 17,
fixture_error_v1:
        seto 1,
        popj 17,

dsys_writechar:
        move 1,2
        popj 17,

dsys_exit:
        movem 1,probe_result_v1
        halt .
        jrst .-1

        .data
        .globl probe_result_v1
probe_result_v1:
        .word -1
fixture_pos_v1:
        .word 0
