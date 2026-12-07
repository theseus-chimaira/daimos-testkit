; Real PDP-6 DCS leaf, no connected terminal. The test runner supplies
; expected_tx: 0 with the corrected simulator, -2 with the old model.
        .text
        .globl main
main:
        cono    0004,02026
        cono    0004,000200
        pushj   17,save_pi_v40
        movei   1,0101                 ; unconnected line zero
        pushj   17,dcs_putchar
        came    1,expected_tx
        jrst    fail1_v40
        pushj   17,check_pi_v40
        jumpn   1,fail1_v40

        cono    0004,01002             ; nested PI6 exclusion
        pushj   17,save_pi_v40
        movei   1,07501                ; unconnected/unconfigured line 15
        pushj   17,dcs_putchar
        came    1,expected_tx
        jrst    fail2_v40
        pushj   17,check_pi_v40
        jumpn   1,fail2_v40

        cono    0004,02002
        cono    0004,000400            ; global gate remains closed
        pushj   17,save_pi_v40
        movei   1,0101
        pushj   17,dcs_putchar
        came    1,expected_tx
        jrst    fail3_v40
        pushj   17,check_pi_v40
        jumpn   1,fail3_v40

        movei   1,010101               ; invalid line 16
        pushj   17,dcs_putchar
        came    1,[-1]
        jrst    fail4_v40
        pushj   17,check_pi_v40
        jumpn   1,fail4_v40
        setz    1,
        popj    17,

save_pi_v40:
        coni    0004,1
        andi    1,0226
        movem   1,pi_state_v40
        popj    17,
check_pi_v40:
        coni    0004,1
        andi    1,0226
        came    1,pi_state_v40
        jrst    pi_bad_v40
        setz    1,
        popj    17,
pi_bad_v40:
        seto    1,
        popj    17,
fail1_v40: movei 1,1
        popj    17,
fail2_v40: movei 1,2
        popj    17,
fail3_v40: movei 1,3
        popj    17,
fail4_v40: movei 1,4
        popj    17,
        .bss
        .globl __test_exit
pi_state_v40: .block 1
__test_exit: .block 1
