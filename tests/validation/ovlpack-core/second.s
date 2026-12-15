.text
.globl overlay_entry
.entry overlay_entry
overlay_entry: POPJ 17,
.word 0o765432107654
.word 0o123456701234
.word 0o777777777777
.word 0
