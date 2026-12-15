.text
.globl _start
.entry _start
_start: JRST _start
.bss
.globl overlay_window
overlay_window: .block 0o400
