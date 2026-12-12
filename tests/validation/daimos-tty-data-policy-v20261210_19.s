; Production TTY admission and syscall wrappers. Controlled device, editor
; and signal boundaries; real cooked line processing covered by guest tests.
        .text
        .globl main
main:
        setzm ctl_v19
        pushj 17,proc_tty_read_enter
        jumpn 1,bad1_v19
        movei 1,0
        movei 2,0301
        pushj 17,proc_tty_input
        caie 1,0101
        jrst bad1_v19
        movei 1,0301
        pushj 17,proc_tty_output
        caie 1,0301
        jrst bad1_v19
        movsi 1,010000             ; DETACHED
        movem 1,ctl_v19
        pushj 17,proc_tty_read_enter
        came 1,[-1]
        jrst bad2_v19
        setz 1,
        movei 2,0101
        pushj 17,proc_tty_input
        came 1,[-1]
        jrst bad2_v19
        movei 1,0101
        pushj 17,proc_tty_output
        came 1,[-1]
        jrst bad2_v19
        ; Attached tty 1, session 2, foreground group 3, RAW.
        movsi 1,030000
        movem 1,ctl_v19
        movei 1,2
        dpb 1,[POINT 8,ctl_v19,32]
        movei 1,2
        movem 1,proc_tty_records+1
        movei 1,3
        dpb 1,[POINT 8,proc_tty_records+1,27]
        pushj 17,proc_tty_read_enter
        caie 1,1
        jrst bad3_v19
        movei 1,1
        movei 2,3
        pushj 17,proc_tty_input
        caie 1,3                    ; RAW signals disabled
        jrst bad3_v19
        movei 1,0101
        pushj 17,proc_tty_output
        caie 1,0501
        jrst bad3_v19
        pushj 17,tty_sys_getchar_v20261210_19
        caie 1,0102
        jrst bad3_v19
        movei 1,0103
        pushj 17,tty_sys_putchar_v20261210_19
        jumpn 1,bad3_v19
        move 1,out_v19
        caie 1,0503
        jrst bad3_v19
        ; Wrong session rejects all paths. The actual tty record stays.
        movei 1,4
        dpb 1,[POINT 8,ctl_v19,32]
        pushj 17,proc_tty_read_enter
        came 1,[-1]
        jrst bad4_v19
        movei 1,1
        movei 2,0101
        pushj 17,proc_tty_input
        came 1,[-1]
        jrst bad4_v19
        movei 1,0101
        pushj 17,proc_tty_output
        came 1,[-1]
        jrst bad4_v19
        movei 1,2
        dpb 1,[POINT 8,ctl_v19,32]
        ; Pending native fatal event refuses read even for owner.
        movsi 1,02
        iorm 1,ctl_v19
        pushj 17,proc_tty_read_enter
        came 1,[-1]
        jrst bad5_v19
        movsi 1,02
        andcam 1,ctl_v19
        ; Background input cannot deliver a byte; read requests TSTP.
        movei 1,4
        dpb 1,[POINT 8,proc_tty_records+1,27]
        movei 1,1
        movei 2,0101
        pushj 17,proc_tty_input
        came 1,[-1]
        jrst bad6_v19
        pushj 17,proc_tty_read_enter
        caie 1,1
        jrst bad6_v19
        move 1,event_v19
        caie 1,3
        jrst bad6_v19
        ; Native signal mode: ^C and ^Z reach group dispatcher.
        movei 1,4
        dpb 1,[POINT 3,proc_tty_records+1,10]
        movei 1,1
        movei 2,3
        pushj 17,proc_tty_input
        came 1,[-1]
        jrst bad7_v19
        skipe event_v19
        jrst bad7_v19
test_z_v19:
        movei 1,1
        movei 2,032
        pushj 17,proc_tty_input
        came 1,[-3]
        jrst bad7_v19
        move 1,event_v19
        caie 1,3
        jrst bad7_v19
        ; Canonical admission preserves exact tty and character args.
        movei 1,1
        dpb 1,[POINT 3,proc_tty_records+1,10]
        movei 1,1
        movei 2,0104
        pushj 17,proc_tty_input
        came 1,[-3]
        jrst bad8_v19
        move 1,canon_v19
        came 1,[1,,0104]
        jrst bad8_v19
        ; All 256 bytes round-trip, including zero and 0377. The pending
        ; field cannot overwrite an existing byte or any neighboring bit.
        move 1,[777600177777]
        movem 1,proc_tty_records+2
        setz 010,
pending_loop_v25:
        movei 1,2
        move 2,010
        pushj 17,proc_tty_pending_store
        jumpn 1,bad9_v25
        move 1,proc_tty_records+2
        and 1,[777600177777]
        came 1,[777600177777]
        jrst bad9_v25
        movei 1,2
        movei 2,0100
        pushj 17,proc_tty_pending_store
        came 1,[-1]
        jrst bad9_v25
        movei 1,2
        pushj 17,proc_tty_pending_take
        came 1,010
        jrst bad9_v25
        move 1,proc_tty_records+2
        came 1,[777600177777]
        jrst bad9_v25
        movei 1,2
        pushj 17,proc_tty_pending_take
        came 1,[-1]
        jrst bad9_v25
        aoj 010,
        caige 010,0400
        jrst pending_loop_v25
        ; Mode update preserves every non-mode bit and checks MM refusal.
        move 1,[-1]
        movem 1,proc_tty_records+2
        setom reset_result_v25
        movei 1,2
        movei 2,0
        pushj 17,proc_tty_mode_set
        came 1,[-1]
        jrst bad10_v25
        move 1,proc_tty_records+2
        came 1,[-1]
        jrst bad10_v25
        setzm reset_result_v25
        movei 1,2
        movei 2,0
        pushj 17,proc_tty_mode_set
        jumpn 1,bad10_v25
        move 1,proc_tty_records+2
        came 1,[776177777777]
        jrst bad10_v25
        movei 1,2
        movei 2,5
        pushj 17,proc_tty_mode_set
        caie 1,5
        jrst bad10_v25
        move 1,proc_tty_records+2
        came 1,[777377777777]
        jrst bad10_v25
        setz 1,
        popj 17,
bad1_v19: movei 1,1
        popj 17,
bad2_v19: movei 1,2
        popj 17,
bad3_v19: movei 1,3
        popj 17,
bad4_v19: movei 1,4
        popj 17,
bad5_v19: movei 1,5
        popj 17,
bad6_v19: movei 1,6
        popj 17,
bad7_v19: movei 1,7
        popj 17,
bad8_v19: movei 1,010
        popj 17,

bad9_v25: movei 1,011
        popj 17,
bad10_v25: movei 1,012
        popj 17,
        .globl proc_tty_line_try_reset_v897
proc_tty_line_try_reset_v897:
        caie 1,2
        halt .
        move 1,reset_result_v25
        popj 17,
        .globl proc_event_send
proc_event_send:
        caie 1,3                    ; caller's group
        halt .
        caie 3,1
        halt .
        movem 2,event_v19
        movei 1,3                   ; simulate shell foreground return
        dpb 1,[POINT 8,proc_tty_records+1,27]
        setz 1,
        popj 17,
        .globl tty_canon_input_v20261210_6
tty_canon_input_v20261210_6:
        hrlz 3,1
        hrr 3,2
        movem 3,canon_v19
        movni 1,3
        popj 17,
        .globl tty_line_take_v20261210_6
tty_line_take_v20261210_6:
        movni 1,3
        popj 17,
        .globl native_sys_getchar_call
native_sys_getchar_call:
        caie 1,1
        halt .
        movei 1,0102
        popj 17,
        .globl native_sys_putchar_call
native_sys_putchar_call:
        movem 1,out_v19
        setz 1,
        popj 17,
        .data
        .globl proc_current_ptr
proc_current_ptr: .word desc_v19
desc_v19: .word uarea_v19,,0400003
        .word 0
        .word 0
        .globl proc_tty_records
proc_tty_records: .block 025
uarea_v19: .block 024
ctl_v19: .word 0
out_v19: .word 0
event_v19: .word -1
canon_v19: .word 0
reset_result_v25: .word 0

        .bss
        .globl __test_exit
__test_exit: .block 1
