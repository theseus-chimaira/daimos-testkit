; Generated syscall subset; do not edit.
        .text

        .globl dsys_close

        .globl dsys_stat

        .globl dsys_readchar

        .globl dsys_dup2
        .globl dsys_seek

        .globl dsys_procctl
        .globl dsys_pipe
        .globl dsys_brk


dsys_close:            uuo 042,0(1)
                       popj 17,

dsys_stat:             uuo 047,0(1)
                       popj 17,



dsys_readchar:         uuo 061,0(1)
                       popj 17,





dsys_procctl:          uuo 077,0(1)
                       popj 17,
dsys_pipe:             movei 1,020
                       uuo 077,0(1)
                       popj 17,
dsys_brk:             move 2,1
                       movei 1,052
                       uuo 077,0(1)
                       popj 17,
dsys_dup2:             move 3,2
                       move 2,1
                       movei 1,024
                       uuo 077,0(1)
                       popj 17,
dsys_seek:             move 4,3
                       move 3,2
                       move 2,1
                       movei 1,032
                       uuo 077,0(1)
                       popj 17,
