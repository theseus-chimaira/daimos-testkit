; Native PDP-6 source-linked v1555/V1557 DTVOL/CLEAN RO/RW mount cases.
; The actual dtfs_mount_unit, identity V1 parser and v1550 V2 validator
; are linked from DAIMOS; only raw Type-551 and VFS publication are mocked.
;
; Auxiliary support routines and workspace symbols are extracted from
; the separately accepted v1520 native mount fixture by the test driver.
        .text
        .globl main
        .globl __test_exit
        .globl record_v2_clean_v1555
        .globl record_v2_dirty_v1555
        .globl record_v2_other_v1555
        .globl record_v1_v1555
        .globl record_dir_v1555
        .globl patched_media_v1555
        .globl mount_flags_v1555

main:
        movei   010,case_table_v1555
        movei   011,034                ; 28 mount scenarios through v1558
case_next_v1555:
        setzm   raw_reads_v1519
        setzm   published_v1519
        setzm   patched_v1519
        setzm   patched_media_v1555
        setzm   roots_v1557
        setzm   roots_v1557+1
        setzm   mounted_media_v1557
        setzm   mounted_media_v1557+1
        setzm   dtfs_cache_mount
        movei   4,cache_slab_v1519
        movem   4,bcache_state
        setom   media_online_v1519
        setzm   identity_unreadable_v1520
        movei   4,0111
        movem   4,shape_slabs_v1519+1
        movei   4,0222
        movem   4,extent_slabs_v1519+1

        ; Load *actual* host mkdtfs RBN0144 and RBN0 bytes from the
        ; independently decoded 36-bit low/high image word lanes.
        movei   4,media_dir_v1519
        hrli    4,record_dir_v1555
        movei   5,media_dir_v1519+0177
        blt     4,(5)
        ; Seed the *shared* raw workspace with a complete older valid
        ; directory before the new mount. A false-successful DTC READ
        ; must not be able to reuse it when no physical words arrived.
        movei   4,fs_block_workspace
        hrli    4,record_dir_v1555
        movei   5,fs_block_workspace+0177
        blt     4,(5)
        move    6,(010)
        movei   4,media_id_v1519
        hrl     4,6
        movei   5,media_id_v1519+0177
        blt     4,(5)
        move    5,1(010)
        movem   5,mount_flags_v1555

        move    5,6(010)                ; damage-mode enum
        movem   5,fault_mode_v1558
        cain    5,1                     ; nonzero padding
        jrst    case_bad_padding_v1555
        cain    5,2                     ; invalid checked seal
        jrst    case_bad_seal_v1555
        cain    5,3                     ; short/failed RBN0 read
        jrst    case_bad_read_v1555
        cain    5,4                     ; bad native directory
        jrst    case_bad_dir_v1555
        cain    5,5                     ; zero high ID with valid checks
        jrst    case_bad_high_v1555
        cain    5,6                     ; zero low ID with valid checks
        jrst    case_bad_low_v1555
        cain    5,7                     ; legacy V1 checksum corrupt
        jrst    case_bad_v1_check_v1555
        cain    5,010                   ; V1 on same physical DTC3
        jrst    case_existing_v1_v1557
        cain    5,011                   ; V2 on same DTC3
        jrst    case_existing_v2_v1557
        cain    5,012                   ; V1 on another DTC2
        jrst    case_existing_other_v1_v1557
        cain    5,013                   ; V2 on another DTC2
        jrst    case_existing_other_v2_v1557
        cain    5,014                   ; retired stale V2 tag
        jrst    case_retired_v2_v1557
        cain    5,015                   ; V1 on later published slot
        jrst    case_existing_later_v1_v1557
        cain    5,016                   ; V2 on later published slot
        jrst    case_existing_later_v2_v1557
        jrst    case_mount_v1555
case_existing_v1_v1557:
        move    5,[050101000000]
        movem   5,roots_v1557
        movei   5,3
        movem   5,mounted_media_v1557
        jrst    case_mount_v1555
case_existing_v2_v1557:
        move    5,[050101000000]
        movem   5,roots_v1557
        movei   5,0100003
        movem   5,mounted_media_v1557
        jrst    case_mount_v1555
case_existing_other_v1_v1557:
        move    5,[050101000000]
        movem   5,roots_v1557
        movei   5,2
        movem   5,mounted_media_v1557
        jrst    case_mount_v1555
case_existing_other_v2_v1557:
        move    5,[050101000000]
        movem   5,roots_v1557
        movei   5,0100002
        movem   5,mounted_media_v1557
        jrst    case_mount_v1555
case_retired_v2_v1557:
        movei   5,0100003
        movem   5,mounted_media_v1557
        jrst    case_mount_v1555
case_existing_later_v1_v1557:
        move    5,[050201000000]
        movem   5,roots_v1557+1
        movei   5,3
        movem   5,mounted_media_v1557+1
        jrst    case_mount_v1555
case_existing_later_v2_v1557:
        move    5,[050201000000]
        movem   5,roots_v1557+1
        movei   5,0100003
        movem   5,mounted_media_v1557+1
        jrst    case_mount_v1555
case_bad_padding_v1555:
        movei   5,1
        movem   5,media_id_v1519+040
        jrst    case_mount_v1555
case_bad_seal_v1555:
        movei   5,1
        xorm    5,media_id_v1519+5
        jrst    case_mount_v1555
case_bad_read_v1555:
        setom   identity_unreadable_v1520
        jrst    case_mount_v1555
case_bad_dir_v1555:
        setzm   media_dir_v1519+0177
        jrst    case_mount_v1555
case_bad_high_v1555:
        setzm   media_id_v1519+1
        jrst    case_reseal_v1555
case_bad_low_v1555:
        setzm   media_id_v1519+2
case_reseal_v1555:
        move    5,media_id_v1519
        xor     5,media_id_v1519+1
        xor     5,media_id_v1519+2
        setcm   5,5
        movem   5,media_id_v1519+3
        move    5,media_id_v1519
        xor     5,media_id_v1519+1
        xor     5,media_id_v1519+2
        xor     5,media_id_v1519+4
        xor     5,[0246134572610]
        setcm   5,5
        movem   5,media_id_v1519+5
        jrst    case_mount_v1555
case_bad_v1_check_v1555:
        aos     media_id_v1519+3

case_mount_v1555:
        pushj   17,try_mount_v1519
        came    1,2(010)                ; exact result
        jrst    case_failed_v1555
        move    4,published_v1519
        came    4,3(010)
        jrst    case_failed_v1555
        move    4,patched_v1519
        came    4,3(010)
        jrst    case_failed_v1555
        move    4,patched_media_v1555
        came    4,4(010)                ; exact V2 flag + UNIT + owner
        jrst    case_failed_v1555
        move    4,returned_root_v1519
        skipn   3(010)
        jrst    case_refused_v1555
        came    4,[050201000000]
        jrst    case_failed_v1555
        move    4,shape_slabs_v1519+1
        came    4,media_id_v1519+1
        jrst    case_failed_v1555
        move    4,extent_slabs_v1519+1
        came    4,media_id_v1519+2
        jrst    case_failed_v1555
        jrst    case_final_v1555
case_refused_v1555:
        caie    4,0777
        jrst    case_failed_v1555
        move    4,shape_slabs_v1519+1
        caie    4,0111
        jrst    case_failed_v1555
        move    4,extent_slabs_v1519+1
        caie    4,0222
        jrst    case_failed_v1555
case_final_v1555:
        move    4,raw_reads_v1519
        came    4,5(010)                ; do not bypass physical I/O
        jrst    case_failed_v1555
        addi    010,7
        sojg    011,case_next_v1555
        setz    1,
        popj    17,
case_failed_v1555:
        move    1,011                   ; nonzero failing case index
        popj    17,

        .data
; record ptr, MOUNT flags, expected ret, publications, media,
; physical raw reads, corruption mode.
case_table_v1555:
        .word record_v2_clean_v1555
        .word 011                      ; DTVOL CLEAN read-only
        .word 0
        .word 1
        .word 0100003
        .word 2
        .word 0
        .word record_v2_clean_v1555
        .word 010                      ; DTVOL CLEAN RW under operator policy
        .word 0
        .word 1
        .word 0100003
        .word 2
        .word 0
        .word record_v2_dirty_v1555
        .word 011                      ; DTVOL DIRTY even RO refused
        .word -1
        .word 0
        .word 0
        .word 2
        .word 0
        .word record_v2_dirty_v1555
        .word 010                      ; DIRTY writable refused too
        .word -1
        .word 0
        .word 0
        .word 2
        .word 0
        .word record_v2_clean_v1555
        .word 011                      ; corrupted reserved padding
        .word -1
        .word 0
        .word 0
        .word 2
        .word 1
        .word record_v2_clean_v1555
        .word 011                      ; corrupted V2 seal
        .word -1
        .word 0
        .word 0
        .word 2
        .word 2
        .word record_v2_clean_v1555
        .word 011                      ; unreadable identity RBN0
        .word -1
        .word 0
        .word 0
        .word 2
        .word 3
        .word record_v2_clean_v1555
        .word 011                      ; damaged directory admission
        .word -1
        .word 0
        .word 0
        .word 1
        .word 4
        .word record_v2_clean_v1555
        .word 011                      ; zero high ID, rechecked seal
        .word -1
        .word 0
        .word 0
        .word 2
        .word 5
        .word record_v2_clean_v1555
        .word 011                      ; zero low ID, rechecked seal
        .word -1
        .word 0
        .word 0
        .word 2
        .word 6
        .word record_v2_other_v1555
        .word 011                      ; different V2 CLEAN identity RO
        .word 0
        .word 1
        .word 0100003
        .word 2
        .word 0
        .word record_v1_v1555
        .word 010                      ; DTID RW retains old policy
        .word 0
        .word 1
        .word 3
        .word 2
        .word 0
        .word record_v1_v1555
        .word 011                      ; DTID RO likewise accepted
        .word 0
        .word 1
        .word 3
        .word 2
        .word 0
        .word record_v1_v1555
        .word 010                      ; malformed V1 identity refused
        .word -1
        .word 0
        .word 0
        .word 2
        .word 7
        .word blank_identity_v1520
        .word 010                      ; legacy all-zero RW preserved
        .word 0
        .word 1
        .word 3
        .word 2
        .word 0
        .word record_v2_clean_v1555
        .word 011                      ; V2 must reject prior V1 same unit
        .word -1
        .word 0
        .word 0
        .word 2
        .word 010
        .word record_v2_clean_v1555
        .word 011                      ; V2 must reject prior V2 same unit
        .word -1
        .word 0
        .word 0
        .word 2
        .word 011
        .word record_v1_v1555
        .word 010                      ; V1 must reject prior V2 same unit
        .word -1
        .word 0
        .word 0
        .word 2
        .word 011
        .word record_v1_v1555
        .word 010                      ; prior V1 and new V1 still allowed
        .word 0
        .word 1
        .word 3
        .word 2
        .word 010
        .word record_v2_clean_v1555
        .word 011                      ; prior V1 on different unit allowed
        .word 0
        .word 1
        .word 0100003
        .word 2
        .word 012
        .word record_v1_v1555
        .word 010                      ; prior V2 on different unit allowed
        .word 0
        .word 1
        .word 3
        .word 2
        .word 013
        .word record_v2_clean_v1555
        .word 011                      ; retired stale V2 tag not an owner
        .word 0
        .word 1
        .word 0100003
        .word 2
        .word 014
        .word record_v2_clean_v1555
        .word 011                      ; later-slot V1 same unit blocks V2
        .word -1
        .word 0
        .word 0
        .word 2
        .word 015
        .word record_v1_v1555
        .word 010                      ; later-slot V2 same unit blocks V1
        .word -1
        .word 0
        .word 0
        .word 2
        .word 016
        .word record_v2_clean_v1555
        .word 011                      ; false successful directory, no bytes
        .word -1
        .word 0
        .word 0
        .word 1
        .word 017
        .word record_v2_clean_v1555
        .word 011                      ; false successful directory prefix
        .word -1
        .word 0
        .word 0
        .word 1
        .word 020
        .word record_v2_clean_v1555
        .word 011                      ; false successful RBN0, no bytes
        .word -1
        .word 0
        .word 0
        .word 2
        .word 021
        .word record_v2_clean_v1555
        .word 011                      ; false successful RBN0, 3-word prefix
        .word -1
        .word 0
        .word 0
        .word 2
        .word 022

patched_media_v1555: .word 0
mount_flags_v1555: .word 011
        .globl fault_mode_v1558
fault_mode_v1558: .word 0
