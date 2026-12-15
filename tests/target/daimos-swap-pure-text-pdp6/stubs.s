        .text
; No filesystem pressure victim or installed MEMFS XIP provider in this
; fixture. The real MM and disk-swap reclaim paths remain active.
        .globl fs_memory_reclaim
        .globl fs_provider_reg_call
fs_memory_reclaim:
fs_provider_reg_call:
        seto    1,
        popj    17,

; This fixture supplies enough core for restoration; exchanging two owners
; or switching a current process would be an unexpected path.
        .globl proc_swap_exchange_pair
        .globl proc_swap_exchange_execute
        .globl proc_sched_resched_current
proc_swap_exchange_pair:
proc_swap_exchange_execute:
proc_sched_resched_current:
        halt .
        .bss
        .globl fs_provider_wait_event
fs_provider_wait_event: .block 1
