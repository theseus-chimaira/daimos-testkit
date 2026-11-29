; Independent GCC-ABI caller. Detect failure before subsequent calls
; can obscure the first scratch register clobber.
.text
.global main
.extern scratch_cast_v64m
.extern scratch_load_v64m
.extern scratch_store_v64m
.extern scratch_eq_v64m
.extern scratch_add_v64m
main:
    move 16,[0123456701234]
    movei 1,probe_word
    pushj 17,scratch_cast_v64m
    came 16,[0123456701234]
     jrst bad
    movei 1,probe_word
    pushj 17,scratch_load_v64m
    caie 1,7
     jrst bad
    came 16,[0123456701234]
     jrst bad
    movei 1,probe_word
    movei 2,12
    pushj 17,scratch_store_v64m
    caie 1,12
     jrst bad
    came 16,[0123456701234]
     jrst bad
    movei 1,probe_word
    movei 2,probe_word
    pushj 17,scratch_eq_v64m
    caie 1,1
     jrst bad
    came 16,[0123456701234]
     jrst bad
    movei 1,probe_word
    movei 2,1
    pushj 17,scratch_add_v64m
    caie 1,probe_word+1
     jrst bad
    came 16,[0123456701234]
     jrst bad
    setz 1,
    popj 17,
bad:
    movei 1,1
    popj 17,
.data
probe_word:
    .word 7
    .word 0
