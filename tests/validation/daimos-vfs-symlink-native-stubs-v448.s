        .text
        .globl symlink_test_operation
        .globl symlink_test_argument_e
        .globl symlink_test_output
        .globl fs_provider_reg_call
fs_provider_reg_call:
        aos     mutation_calls_v26
        movem   1,mutation_args_v26
        movem   2,mutation_args_v26+1
        movem   3,mutation_args_v26+2
        movem   4,mutation_args_v26+3
        movem   7,mutation_provider_v26
        movem   6,symlink_test_operation
        movem   5,symlink_test_argument_e
        movem   3,symlink_test_output
        cail    6,6
        caile   6,010
        jrst    mutation_return_v26
        movei   0,0123
        movem   0,(4)
mutation_return_v26:
        move    1,mutation_result_v26
        popj    17,
        .bss
symlink_test_operation: .block 1
symlink_test_argument_e: .block 1
symlink_test_output: .block 1

        .text
        .globl pipe_read_words
        .globl pipe_write_words
        .globl mfsproc_read_words
        .globl proc_swap_backing_busy
pipe_read_words:
pipe_write_words:
mfsproc_read_words:
        halt .
proc_swap_backing_busy:
        move    1,mutation_busy_v26
        popj    17,
        .bss
        .globl mutation_calls_v26
        .globl mutation_args_v26
        .globl mutation_provider_v26
        .globl mutation_result_v26
        .globl mutation_busy_v26
mutation_calls_v26: .block 1
mutation_args_v26: .block 4
mutation_provider_v26: .block 1
mutation_result_v26: .block 1
mutation_busy_v26: .block 1
