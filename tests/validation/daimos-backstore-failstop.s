; v1541: exercise the real fixed BACKSTORE transfer gateway and v1515 HALT.
; Only disk/drum transport completion is supplied by this native fixture.
        .text
        .globl main
        .globl __test_exit
        .globl backstore_read
        .globl backstore_write
        .globl backstore_enabled
        .globl backstore_blocks_used
        .globl device_region_map
        .globl volume_data_blocks
        .globl backing_region_count
        .globl dsk270_read_sector
        .globl dsk270_write_sector
        .globl drm236_read_block
        .globl drm236_write_block
        .globl kconst_6_6
        .globl kret_zero
        .globl kret_neg1

main:
        setzm   transfer_count
        skipn   test_write
        jrst    test_read
        move    1,test_first
        move    2,test_blocks
        move    3,test_buf
        pushj   17,backstore_write
        jrst    test_result
test_read:
        move    1,test_first
        move    2,test_blocks
        move    3,test_buf
        pushj   17,backstore_read
test_result:
        camn    1,test_expected
        jrst    test_count
        movei   1,7
        popj    17,
test_count:
        move    2,transfer_count
        camn    2,test_expected_calls
        jrst    test_pass
        movei   1,6
        popj    17,
test_pass:
        setz    1,
        popj    17,

dsk270_read_sector:
drm236_read_block:
        jrst    physical_io
dsk270_write_sector:
drm236_write_block:
        jrst    physical_io
physical_io:
        aos     transfer_count
        move    0,transfer_count
        camn    0,test_fail_at
        jrst    physical_fail
        movei   0,0670
        movem   0,(3)
        setz    1,
        popj    17,
physical_fail:
kret_neg1:
        seto    1,
        popj    17,
kret_zero:
        setz    1,
        popj    17,

        .data
test_first: .word 0
test_blocks: .word 1
test_buf: .word transfer_buffer
test_write: .word 0
test_fail_at: .word 1
test_expected: .word -1
test_expected_calls: .word 1
test_force_enabled: .word 1
test_force_zero: .word 0
backstore_enabled: .word 1
backstore_blocks_used: .word 0
; High half: physical selector. DSK0 default; 0400000 selects DRM0.
device_region_map: .word 0,,010
volume_data_blocks: .word 0
backing_region_count: .word 4
kconst_6_6: .word 6,,6

        .bss
transfer_count: .block 1
transfer_buffer: .block 0400
__test_exit: .block 1
