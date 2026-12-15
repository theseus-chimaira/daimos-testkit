/* Instrument only external reclaim services, not the production MM. */
.text
.globl vm_extent_move
.globl proc_swap_reclaim
.globl fs_memory_reclaim
.globl mach_pi_disable
.globl mach_pi_restore
vm_extent_move:
        seto 1,
        popj 17,
proc_swap_reclaim:
        aos swap_calls
        move 1,3
        movem 1,swap_excluded
        seto 1,
        popj 17,
fs_memory_reclaim:
        aos fs_calls
        skipn reclaim_enabled
        jrst fs_no_reclaim
        move 1,reclaim_base
        movei 2,2
        movei 3,7
        pushj 17,mm_free
        popj 17,
fs_no_reclaim:
        seto 1,
        popj 17,
mach_pi_disable:
        setz 1,
        popj 17,
mach_pi_restore:
        setz 1,
        popj 17,
.bss
.globl fs_calls
.globl swap_calls
.globl swap_excluded
.globl reclaim_enabled
.globl reclaim_base
.globl mm_extents
.globl proc_current_slot
; Standalone MM has no active process. Supply the actual external
; scheduler state word required by the production compaction path.
proc_current_slot: .block 1
; Production KINIT reserves this array outside linked KCORE. The
; standalone native test must provide its own 32-entry backing store.
mm_extents: .block 0100
reclaim_enabled: .block 1
reclaim_base: .block 1
fs_calls: .block 1
swap_calls: .block 1
swap_excluded: .block 1
