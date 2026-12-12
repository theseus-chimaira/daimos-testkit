; Controlled VFS and device boundaries for the production FILE tests.
; Unused provider and allocator operations must not silently succeed.
        .data
        .globl  file_table
file_table:             .word 0
        .globl  vfs_namespace_root
vfs_namespace_root:     .word 0
        .globl  proc_table
proc_table:              .word 0
        .globl  proc_current_slot
proc_current_slot:       .word 0

        .text
        .globl  file_parent_path
        .globl  vfs_parent_name
        .globl  vfs_create
        .globl  vfs_sync
        .globl  vfs_read_words
        .globl  vfs_readdir
        .globl  vfs_write_words
        .globl  vfs_readchar
        .globl  vfs_writechar
        .globl  vfs_symlink
        .globl  vfs_rename
        .globl  vfs_mkdir
        .globl  vfs_mkfifo
        .globl  vfs_lookup
        .globl  vfs_unlink
        .globl  vfs_truncate
        .globl  vfs_stat
        .globl  file_lookup_path
        .globl  lpt_putchar
file_parent_path:
vfs_parent_name:
vfs_create:
vfs_readdir:
vfs_symlink:
vfs_rename:
vfs_mkdir:
vfs_mkfifo:
vfs_lookup:
vfs_unlink:
vfs_truncate:
file_lookup_path:
lpt_putchar:
        seto    1,
        popj    17,

        .globl  proc_swap_backing_busy
proc_swap_backing_busy:
        setz    1,
        popj    17,


; Deterministic bulk-I/O providers for the FILE word-I/O validation.
; Record the production ABI and return short positive transfers so FILE must
; advance its descriptor offset by the returned count rather than NWORDS.
vfs_read_words:
        movem   1,file_test_read_node
        movem   2,file_test_read_off
        movem   3,file_test_read_buf
        movem   4,file_test_read_count
        movei   1,2
        popj    17,

vfs_write_words:
        movem   1,file_test_write_node
        movem   2,file_test_write_off
        movem   3,file_test_write_buf
        movem   4,file_test_write_count
        movei   1,3
        popj    17,

vfs_sync:
        setz    1,
        popj    17,

        .globl  pipe_readchar
        .globl  pipe_writechar
        .globl  pipe_fifo_open
        .globl  pipe_add_ref
        .globl  pipe_close_ref
        .globl  pipe_fifo_detach
pipe_readchar:
pipe_writechar:
        seto    1,
        popj    17,
pipe_fifo_open:
        setz    1,
        popj    17,
pipe_add_ref:
        popj    17,
pipe_close_ref:
        setz    1,
        popj    17,
pipe_fifo_detach:
        popj    17,

        .bss
        .globl file_test_read_node
        .globl file_test_read_off
        .globl file_test_read_buf
        .globl file_test_read_count
        .globl file_test_write_node
        .globl file_test_write_off
        .globl file_test_write_buf
        .globl file_test_write_count
file_test_read_node:    .block 1
file_test_read_off:     .block 1
file_test_read_buf:     .block 1
file_test_read_count:   .block 1
file_test_write_node:   .block 1
file_test_write_off:    .block 1
file_test_write_buf:    .block 1
file_test_write_count:  .block 1

        .text
        .globl vfs_dtfs_poisoned_slot_v1531
        .globl mm_alloc
        .globl mm_free
        .globl proc_wait_event_intr
        .globl proc_wakeup_event
        .globl pipe_add_refs
vfs_dtfs_poisoned_slot_v1531:
mm_alloc:
mm_free:
proc_wait_event_intr:
proc_wakeup_event:
pipe_add_refs:
        halt    .

; Character provider uses the same witness words as bulk I/O. A mode
; of 1 transfers a character, 0 returns EOF, -1 returns failure.
vfs_readchar:
        movem   1,file_test_read_node
        movem   2,file_test_read_off
        movem   3,file_test_read_buf
        move    1,file_test_char_mode_v20261210_16
        jumpg   1,file_test_read_ok_v20261210_16
        popj    17,
file_test_read_ok_v20261210_16:
        movei   4,0123
        movem   4,(3)
        popj    17,
vfs_writechar:
        movem   1,file_test_write_node
        movem   2,file_test_write_off
        movem   3,file_test_write_buf
        move    1,file_test_char_mode_v20261210_16
        jumpl   1,file_test_write_done_v20261210_16
        setz    1,
file_test_write_done_v20261210_16:
        popj    17,
        .data
        .globl file_test_char_mode_v20261210_16
file_test_char_mode_v20261210_16: .word 1
        .globl vfs_mount_root_base
vfs_mount_root_base: .word 0
        .globl vfs_mount_limit
vfs_mount_limit: .word 0
        .globl dtfs_media_base
dtfs_media_base: .word 0
        .globl proc_high_slot
proc_high_slot: .word 0

        .text
vfs_stat:
        move    1,file_test_stat_result_v27
        jumpn   1,file_test_stat_done_v27
        movei   3,2
        movem   3,(2)
        move    3,file_test_stat_mode_v27
        movem   3,1(2)
        setzm   2(2)
        setzm   3(2)
        movei   3,0157
        movem   3,4(2)
        movei   3,0312
        movem   3,5(2)
        setzm   6(2)
file_test_stat_done_v27:
        popj    17,
        .data
        .globl file_test_stat_result_v27
        .globl file_test_stat_mode_v27
file_test_stat_result_v27: .word -1
file_test_stat_mode_v27: .word 0750
