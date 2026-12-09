; Actual candidate RUN publication tail linked below with observable hooks.
        .text
        .globl main
        .globl file_commit_refs_v142
        .globl proc_runq_add
        .globl proc_run_claimed_bad
        .globl proc_run_return
        .globl file_table
        .globl __test_exit
main:
        setzm parent+024
        setzm parent+066
        pushj 17,setup
        pushj 17,proc_run_map_done
        caie 1,7
        jrst fail1
        pushj 17,check_publish
        ; Caught TERM allows publication.
        movsi 1,4
        movem 1,parent+024
        movsi 1,0100000
        movem 1,parent+066
        pushj 17,setup
        pushj 17,proc_run_map_done
        caie 1,7
        jrst fail2
        pushj 17,check_publish
        ; Same TERM uncaught must leave all refs uncommitted.
        setzm parent+066
        pushj 17,setup
        pushj 17,proc_run_map_done
        came 1,[-1]
        jrst fail3
        pushj 17,check_refuse
        ; PIPE fatal despite catch mask.
        movei 1,1
        movem 1,parent+024
        movsi 1,0340000
        movem 1,parent+066
        pushj 17,setup
        pushj 17,proc_run_map_done
        came 1,[-1]
        jrst fail4
        pushj 17,check_refuse
        ; Nonfatal ALRM does not prevent RUN.
        movsi 1,0100
        movem 1,parent+024
        pushj 17,setup
        pushj 17,proc_run_map_done
        caie 1,7
        jrst fail5
        pushj 17,check_publish
        setz 1,
        popj 17,
setup:
        setzm refs
        setzm queued
        setzm rejected
        movsi 1,0100024
        movem 1,descriptor+2
        movei 012,7
        movei 013,descriptor
        movei 014,child
        popj 17,
check_publish:
        move 1,refs
        caie 1,1
        jrst fail6
        move 1,queued
        caie 1,1
        jrst fail6
        skipn rejected
        jrst .+2
        jrst fail6
        move 1,descriptor+2
        came 1,[0200024,,0]
        jrst fail6
        popj 17,
check_refuse:
        skipn refs
        skipe queued
        jrst fail7
        move 1,rejected
        caie 1,1
        jrst fail7
        move 1,descriptor+2
        came 1,[0100024,,0]
        jrst fail7
        popj 17,
file_commit_refs_v142:
        aos refs
        popj 17,
proc_runq_add:
        aos queued
        popj 17,
proc_run_claimed_bad:
        aos rejected
        seto 1,
proc_run_return:
        popj 17,
fail1: movei 1,1
        jrst fail
fail2: movei 1,2
        jrst fail
fail3: movei 1,3
        jrst fail
fail4: movei 1,4
        jrst fail
fail5: movei 1,5
        jrst fail
fail6: movei 1,6
        jrst fail
fail7: movei 1,7
fail:   movem 1,__test_exit
        jrst 4,0
        .data
file_table: .word parent+026
        .bss
parent: .block 070
child: .block 070
descriptor: .block 3
refs: .block 1
queued: .block 1
rejected: .block 1
__test_exit: .block 1
