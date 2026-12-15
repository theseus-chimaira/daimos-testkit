; Production reload and backing unpack, controlled VFS and codec services.
; The callback verifies the exact native argument ABI and can refuse I/O.
        .text
        .globl main
main:
        setzm   mode
        pushj   17,reload_case
        jumpn   1,fail
        move    2,image+020
        caie    2,012345
        jrst    fail
        move    2,image+022
        caie    2,012347
        jrst    fail
        ; Compressed DXR routes through the actual grouped codec ABI.
        movei   2,1
        movem   2,mode
        pushj   17,reload_case
        jumpn   1,fail
        move    2,image+020
        caie    2,07654
        jrst    fail
        ; Short header, short plain payload, and codec refusal.
        movei   2,2
        movem   2,mode
        pushj   17,reload_case
        came    1,[-1]
        jrst    fail
        movei   2,3
        movem   2,mode
        pushj   17,reload_case
        came    1,[-1]
        jrst    fail
        movei   2,4
        movem   2,mode
        pushj   17,reload_case
        came    1,[-1]
        jrst    fail
        ; Mismatched original provider cannot reach the read callback.
        setzm   uarea+066
        move    10,reads
        pushj   17,reload_case
        came    1,[-1]
        jrst    fail
        came    10,reads
        jrst    fail
        setz    1,
        popj    17,
fail:
        movei   1,1
        popj    17,
reload_case:
        move    1,record
        movei   2,image
        movei   3,uarea
        jrst    proc_swap_reload_pure

        .globl vfs_read_words
vfs_read_words:
        aos     reads
        came    1,[060101,,012345]
        halt    .
        cain    2,1
        jrst    header
        caie    2,3
        halt    .
        caie    3,image+020
        halt    .
        caie    4,3
        halt    .
        move    5,mode
        cain    5,3
        jrst    short
        movei   5,012345
        movem   5,(3)
        aoj     5,
        movem   5,1(3)
        aoj     5,
        movem   5,2(3)
        movei   1,3
        popj    17,
header:
        caie    4,1
        halt    .
        move    5,mode
        cain    5,2
        jrst    short
        move    6,[3,,0]
        cain    5,1
        tro     6,0100000
        cain    5,4
        tro     6,0100000
        movem   6,(3)
        movei   1,1
        popj    17,
short:
        setz    1,
        popj    17,

        .globl d6codec_decode_vfs
d6codec_decode_vfs:
        came    1,[060101,,012345]
        halt    .
        caie    2,3
        halt    .
        jumpe   3,codec_dest
        halt    .
codec_dest:
        came    4,[3,,image+020]
        halt    .
        move    5,mode
        cain    5,4
        jrst    codec_fail
        movei   5,07654
        hrrz    4,4
        movem   5,(4)
        setz    1,
        popj    17,
codec_fail:
        seto    1,
        popj    17,

        .data
        .globl vfs_mount_limit
vfs_mount_limit: .word 1
        .globl vfs_mount_root_base
vfs_mount_root_base: .word root
root: .word 060101,,0
record: .word 060,,012345
        .bss
mode: .block 1
reads: .block 1
image: .block 040
        .data
uarea: .block 066
        .word 014000,,0
        .bss
        .globl __test_exit
__test_exit: .block 1
