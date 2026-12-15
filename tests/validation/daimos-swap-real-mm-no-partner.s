; Native PDP-6: real production MM allocator returns pressure to slot 0.
; A real occupied MM extent is released; retry can then restore the job.
; Disk and exchange admission are test stubs; no full-system claim.
        .text
        .globl main
main:
        movei   1,1
        movem   1,mm_arena_count
        move    1,[010000,,02000]
        movem   1,mm_arenas
        movei   1,4
        movem   1,mm_extent_capacity
        movei   1,1
        movem   1,mm_extent_count
        move    1,[010000,,02000]
        movem   1,mm_extents
        move    1,[03,,3]           ; 8K physical kernel-dynamic extent
        movem   1,mm_extents+1

        movei   1,4
        movem   1,proc_high_slot
        move    1,[0200000000000]
        movem   1,__proc_descriptors+010
        movei   1,__records
        movem   1,proc_swap_records
        movei   1,0402
        movem   1,proc_sched_cursor
        pushj   17,proc_swap_mres_service
        jumpn   1,fail1
        move    1,proc_swap_pressure_ticks
        caie    1,0100
        jrst    fail2
        move    1,proc_sched_cursor
        caie    1,2
        jrst    fail3
        move    1,alloc_fail
        caie    1,1
        jrst    fail4
        move    1,pair_calls
        caie    1,3
        jrst    fail5
        move    1,mm_extent_count
        caie    1,1
        jrst    fail6
        skipn   __records+2
        jrst    fail7
        skipn   __proc_descriptors+010
        jrst    fail8
        skipn   event_calls
        jrst    age_cooldown
        jrst    fail9

age_cooldown:
        ; Clock PI6's *production* timekeeping prefix decreases the
        ; retry delay. Do not clear it manually or use synthetic ticks.
        movei   010,077              ; 63 of 64 actual PI6 tick calls
tick_loop:
        pushj   17,proc_sched_pi_tick
        sojg    010,tick_loop
        move    1,proc_swap_pressure_ticks
        caie    1,1
        jrst    fail23
        move    1,proc_timer_clock
        caie    1,077
        jrst    fail24
        move    1,proc_sched_cursor
        caie    1,2                  ; no premature pending request
        jrst    fail25
        ; Exercise the unmodified production swap-pressure gate.
        ; The available resident process can run while swap-in waits.
        movei   16,__proc_descriptors+6
        pushj   17,proc_select_rt_normal_swap
        move    1,independent_run
        caie    1,1
        jrst    fail28
        move    1,proc_sched_cursor
        caie    1,2
        jrst    fail29

free_owner:
        ; Independently free the exact occupied extent through real MM.
        movei   1,02000
        movei   2,3
        movei   3,3
        pushj   17,mm_free
        jumpn   1,fail10
        skipn   mm_extent_count
        jrst    retry
        jrst    fail11

retry:
        pushj   17,proc_sched_pi_tick
        skipn   proc_swap_pressure_ticks
        jrst    cooldown_expired
        jrst    fail26
cooldown_expired:
        move    1,proc_timer_clock
        caie    1,0100
        jrst    fail27
        ; The production selector, not the fixture, raises SWAP_REQUEST.
        movei   16,__proc_descriptors+6
        pushj   17,proc_select_rt_normal_swap
        move    1,proc_sched_cursor
        caie    1,0402
        jrst    fail30
        move    1,independent_run
        caie    1,1
        jrst    fail31
        pushj   17,proc_swap_mres_service
        caie    1,01002
        jrst    fail12
        move    1,proc_sched_cursor
        caie    1,01002
        jrst    fail13
        move    1,mm_extent_count
        caie    1,1
        jrst    fail14
        move    1,mm_extents
        camn    1,[02000,,010000]
        jrst    check_owner
        jrst    fail15
check_owner:
        move    1,mm_extents+1
        camn    1,[01,,2]
        jrst    check_backing
        jrst    fail16
check_backing:
        skipn   __records+2
        jrst    check_counters
        jrst    fail17
check_counters:
        move    1,alloc_success
        caie    1,1
        jrst    fail18
        move    1,alloc_fail
        caie    1,1
        jrst    fail19
        move    1,fs_reclaim_calls
        caie    1,2
        jrst    fail20
        move    1,swap_reclaim_calls
        caie    1,1
        jrst    fail21
        skipn   event_calls
        jrst    success
        jrst    fail22
success:
        setz    1,
        popj    17,
fail1: movei 1,1
        popj 17,
fail2: movei 1,2
        popj 17,
fail3: movei 1,3
        popj 17,
fail4: movei 1,4
        popj 17,
fail5: movei 1,5
        popj 17,
fail6: movei 1,6
        popj 17,
fail7: movei 1,7
        popj 17,
fail8: movei 1,010
        popj 17,
fail9: movei 1,011
        popj 17,
fail10: movei 1,012
        popj 17,
fail11: movei 1,013
        popj 17,
fail12: movei 1,014
        popj 17,
fail13: movei 1,015
        popj 17,
fail14: movei 1,016
        popj 17,
fail15: movei 1,017
        popj 17,
fail16: movei 1,020
        popj 17,
fail17: movei 1,021
        popj 17,
fail18: movei 1,022
        popj 17,
fail19: movei 1,023
        popj 17,
fail20: movei 1,024
        popj 17,
fail21: movei 1,025
        popj 17,
fail22: movei 1,026
        popj 17,
fail23: movei 1,027
        popj 17,
fail24: movei 1,030
        popj 17,
fail25: movei 1,031
        popj 17,
fail26: movei 1,032
        popj 17,
fail27: movei 1,033
        popj 17,
fail28: movei 1,034
        popj 17,
fail29: movei 1,035
        popj 17,
fail30: movei 1,036
        popj 17,
fail31: movei 1,037
        popj 17,

; The slot-0 service body is unchanged production assembler. Its
; proc_swap_in dependency allocates from the real production MM,
; but intentionally models the disk transfer as a test-only commit.
        .globl proc_swap_in
proc_swap_in:
        push    17,1
        push    17,[0]
        movei   2,(17)
        push    17,2
        push    17,[1]                ; MM_ALLOC_HIGH
        movei   1,02000
        movei   2,02000
        movei   3,1                    ; MM_TYPE_PROCESS
        movei   4,2                    ; target slot
        pushj   17,mm_alloc_aligned
        sub     17,[2,,2]
        jumpe   1,swap_alloc_ok
        ; In this full-arena scenario the *actual* allocator must
        ; report typed physical NOMEM, not an invalid argument,
        ; failed rollback or a fabricated pressure result.
        camn    1,[-1]
        jrst    swap_alloc_pressure
        sub     17,[1,,1]
        pop     17,2
        seto    1,
        popj    17,
swap_alloc_pressure:
        aos     alloc_fail
        sub     17,[1,,1]
        pop     17,2
        movei   1,1                    ; retryable resource pressure
        popj    17,
swap_alloc_ok:
        aos     alloc_success
        pop     17,2                   ; real physical allocated base
        pop     17,3                   ; original requested slot
        movem   2,__restored_base
        setzm   __records+2            ; model completed disk transfer
        setz    1,
        popj    17,

        .globl proc_swap_exchange_pair
proc_swap_exchange_pair:
        aos     pair_calls
        seto    1,                    ; no eligible physical peer
        popj   17,
        .globl proc_swap_exchange_execute
proc_swap_exchange_execute:
        aos     exchange_calls
        seto    1,
        popj   17,
        .globl fs_memory_reclaim
fs_memory_reclaim:
        aos     fs_reclaim_calls
        seto    1,                    ; no movable filesystem cache
        popj   17,
        .globl proc_swap_reclaim
proc_swap_reclaim:
        aos     swap_reclaim_calls
        seto    1,                    ; no reclaimable resident peer
        popj   17,
        .globl mm_move_extent
mm_move_extent:
        movei   1,1                   ; impossible to relocate fixed extent
        popj   17,
        .globl proc_event_apply
proc_event_apply:
        aos     event_calls
        setz    1,
        popj   17,
        .globl kret_one
kret_one:
        movei   1,1
        popj    17,
        .globl kret_zero
kret_zero:
        setz    1,
        popj   17,
        .globl kret_neg1
kret_neg1:
        seto    1,
        popj   17,

        .data
        .globl mm_arena_count
mm_arena_count: .word 0
        .globl mm_arenas
mm_arenas: .block 3
        .globl mm_extent_count
mm_extent_count: .word 0
        .globl mm_extent_capacity
mm_extent_capacity: .word 0
        .globl mm_extents
mm_extents: .block 010
        .globl proc_high_slot
proc_high_slot: .word 0
        .globl proc_sched_cursor
proc_sched_cursor: .word 0
        .globl proc_swap_pressure_ticks
proc_swap_pressure_ticks: .word 0
        .globl proc_timer_clock
proc_timer_clock: .word 0
        .globl proc_timer_next
proc_timer_next: .word 0
        .globl proc_swap_records
proc_swap_records: .word 0
        .globl proc_table
proc_table: .word __proc_descriptors
        .globl kconst_1_1
kconst_1_1: .word 1,,1
__records: .word 0
        .word 0
        .word 012345
        .word 0
__restored_base: .word 0
        .globl alloc_fail
alloc_fail: .word 0
        .globl alloc_success
alloc_success: .word 0
        .globl pair_calls
pair_calls: .word 0
        .globl exchange_calls
exchange_calls: .word 0
        .globl fs_reclaim_calls
fs_reclaim_calls: .word 0
        .globl swap_reclaim_calls
swap_reclaim_calls: .word 0
        .globl event_calls
event_calls: .word 0
        .globl independent_run
independent_run: .word 0
        .bss
__proc_descriptors: .block 014
        .globl __test_exit
__test_exit: .block 1

        .data
        .globl proc_storage_runtime
proc_storage_runtime: .word storage_modes
        .word 4
storage_modes: .word 020

        .globl proc_current_slot
proc_current_slot: .word 0
