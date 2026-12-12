; Production reload and backing unpack, controlled VFS and codec services.
; The callback verifies the exact native argument ABI and can refuse I/O.
        .text
        .globl main
main:
        setzm   mode_v20261210_4
        pushj   17,reload_case_v20261210_4
        jumpn   1,fail_v20261210_4
        move    2,image_v20261210_4+020
        caie    2,012345
        jrst    fail_v20261210_4
        move    2,image_v20261210_4+022
        caie    2,012347
        jrst    fail_v20261210_4
        ; Compressed DXR routes through the actual grouped codec ABI.
        movei   2,1
        movem   2,mode_v20261210_4
        pushj   17,reload_case_v20261210_4
        jumpn   1,fail_v20261210_4
        move    2,image_v20261210_4+020
        caie    2,07654
        jrst    fail_v20261210_4
        ; Short header, short plain payload, and codec refusal.
        movei   2,2
        movem   2,mode_v20261210_4
        pushj   17,reload_case_v20261210_4
        came    1,[-1]
        jrst    fail_v20261210_4
        movei   2,3
        movem   2,mode_v20261210_4
        pushj   17,reload_case_v20261210_4
        came    1,[-1]
        jrst    fail_v20261210_4
        movei   2,4
        movem   2,mode_v20261210_4
        pushj   17,reload_case_v20261210_4
        came    1,[-1]
        jrst    fail_v20261210_4
        ; Mismatched original provider cannot reach the read callback.
        setzm   uarea_v20261210_4+066
        move    10,reads_v20261210_4
        pushj   17,reload_case_v20261210_4
        came    1,[-1]
        jrst    fail_v20261210_4
        came    10,reads_v20261210_4
        jrst    fail_v20261210_4
        setz    1,
        popj    17,
fail_v20261210_4:
        movei   1,1
        popj    17,
reload_case_v20261210_4:
        move    1,record_v20261210_4
        movei   2,image_v20261210_4
        movei   3,uarea_v20261210_4
        jrst    proc_swap_reload_pure

        .globl vfs_read_words
vfs_read_words:
        aos     reads_v20261210_4
        came    1,[060101,,012345]
        halt    .
        cain    2,1
        jrst    header_v20261210_4
        caie    2,3
        halt    .
        caie    3,image_v20261210_4+020
        halt    .
        caie    4,3
        halt    .
        move    5,mode_v20261210_4
        cain    5,3
        jrst    short_v20261210_4
        movei   5,012345
        movem   5,(3)
        aoj     5,
        movem   5,1(3)
        aoj     5,
        movem   5,2(3)
        movei   1,3
        popj    17,
header_v20261210_4:
        caie    4,1
        halt    .
        move    5,mode_v20261210_4
        cain    5,2
        jrst    short_v20261210_4
        move    6,[3,,0]
        cain    5,1
        tro     6,0100000
        cain    5,4
        tro     6,0100000
        movem   6,(3)
        movei   1,1
        popj    17,
short_v20261210_4:
        setz    1,
        popj    17,

        .globl d6codec_decode_vfs_v1458
d6codec_decode_vfs_v1458:
        came    1,[060101,,012345]
        halt    .
        caie    2,3
        halt    .
        jumpe   3,codec_dest_v20261210_4
        halt    .
codec_dest_v20261210_4:
        came    4,[3,,image_v20261210_4+020]
        halt    .
        move    5,mode_v20261210_4
        cain    5,4
        jrst    codec_fail_v20261210_4
        movei   5,07654
        hrrz    4,4
        movem   5,(4)
        setz    1,
        popj    17,
codec_fail_v20261210_4:
        seto    1,
        popj    17,

        .data
        .globl vfs_mount_limit
vfs_mount_limit: .word 1
        .globl vfs_mount_root_base
vfs_mount_root_base: .word root_v20261210_4
root_v20261210_4: .word 060101,,0
record_v20261210_4: .word 060,,012345
        .bss
mode_v20261210_4: .block 1
reads_v20261210_4: .block 1
image_v20261210_4: .block 040
        .data
uarea_v20261210_4: .block 066
        .word 014000,,0
        .bss
        .globl __test_exit
__test_exit: .block 1
