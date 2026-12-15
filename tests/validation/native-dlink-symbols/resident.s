.text
.globl _start
.globl resident_lower
.globl RESIDENT_LOWER
.globl wide_constant
.entry _start
_start: JRST _start
resident_lower: POPJ 17,
RESIDENT_LOWER: POPJ 17,
.equ wide_constant,0o765432107654
