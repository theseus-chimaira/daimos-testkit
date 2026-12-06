; Full 7168-word window, entry at the last four words.
        .text
        .block 0o15774
        .globl overlay_c_v1
        .entry overlay_c_v1
overlay_c_v1:
        movei 2,5
        addb 2,0(1)
        move 1,2
        popj 17,
