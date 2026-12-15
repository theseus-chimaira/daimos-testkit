.text
.globl overlay_entry
.extern resident_lower
.extern RESIDENT_LOWER
.extern wide_constant
.entry overlay_entry
overlay_entry: PUSHJ 17,resident_lower
               PUSHJ 17,RESIDENT_LOWER
               POPJ 17,
.word %WORD36(wide_constant,1)
