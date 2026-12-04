        .text
        .globl main
        .globl __test_exit
; Exercise the actual create/rename entry points with injected scan errors.
; All downstream allocation and mutation calls are forbidden in these cases.
main:
        setzm scan_count
        setzm scan_mode
        push 17,[0]
        push 17,[1]
        movei 1,1
        movei 2,1
        setz 3,
        movei 4,0666
        pushj 17,d6fs_provider_create_object
        sub 17,[2,,2]
        came 1,[-1]
        jrst failure
        move 1,scan_count
        caie 1,1
        jrst failure
        setzm scan_count
        movei 1,1
        movem 1,scan_mode
        movei 1,1
        movei 2,1
        movei 3,1
        movei 4,2
        pushj 17,d6fs_provider_rename
        came 1,[-1]
        jrst failure
        move 1,scan_count
        caie 1,2
        jrst failure
        setz 1,
        popj 17,
failure:
        movei 1,1
        popj 17,
        .globl d6fs_provider_scan_slot
d6fs_provider_scan_slot:
        aos scan_count
        skipn scan_mode
        jrst scan_error
        move 1,scan_count
        caie 1,1
        jrst scan_error
        setzm (3)
        setz 1,
        popj 17,
scan_error:
        seto 1,
        popj 17,
; Reaching any forbidden operation halts with CRT0's failure sentinel.
        .globl d6fs_provider_free_fcb
        .globl d6fs_provider_write_dirent
        .globl d6fs_provider_resize_fcb
        .globl d6fs_reader_fcb
        .globl d6fs_reader_put_fcb
        .globl d6fs_reader_write_words
        .globl d6fs_name_hash24
        .globl fs_zero_words
        .globl fs_copy_words
        .globl vfs_current_owner
        .globl wall_time36
d6fs_provider_free_fcb:
d6fs_provider_write_dirent:
d6fs_provider_resize_fcb:
d6fs_reader_fcb:
d6fs_reader_put_fcb:
d6fs_reader_write_words:
d6fs_name_hash24:
fs_zero_words:
fs_copy_words:
vfs_current_owner:
wall_time36:
        jrst 4,0
        .bss
        .globl d6fs_active_reader
d6fs_active_reader: .block 1
scan_count: .block 1
scan_mode: .block 1
__test_exit: .block 1
