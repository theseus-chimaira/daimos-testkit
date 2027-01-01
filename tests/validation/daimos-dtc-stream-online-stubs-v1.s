        .text
        .globl pdp10_pi_handler_return
        .globl pdp10_pi_dispatch_done
        .globl kret_ok
        .globl kret_arg
        .globl kret_busy
        .globl kret_neg5
        .globl proc_wait_event
        .globl proc_wakeup_event
pdp10_pi_dispatch_done:
pdp10_pi_handler_return: popj 017,
kret_ok:       setz 1,
                        popj 017,
kret_arg:      seto 1,
                        popj 017,
kret_busy:     seto 1,
                        popj 017,
kret_neg5: move 1,[-5]
        popj 017,
proc_wait_event:     setz 1,
                        popj 017,
proc_wakeup_event:   popj 017,
        .bss
        .globl storage_state
        .globl storage_iowd
        .globl storage_count
        .globl proc_table
storage_state: .block 1
storage_iowd: .block 1
storage_count: .block 1
proc_table:      .block 4
