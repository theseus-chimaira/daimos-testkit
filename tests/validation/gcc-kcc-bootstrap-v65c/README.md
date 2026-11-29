# GCC 3.2 bootstrap blocker: static record padding

Run run-v65c.sh with the installed PDP-10 GCC. The oracle checks
a natural, word-aligned array of records with a pointer, a 9-bit
character and an 18-bit short. On the compiler used for the v65c
bootstrap experiment, sizeof reports the expected two-word record,
but the static initializer emits an additional .space 1 per row.
The second element's token check fails (guest exit 2). This test is
expected to fail until the GCC layout/emission discrepancy is fixed.
It is not a passing regression gate or a proposed workaround.

A separate full DAIMOS run also found a KPARSE cooked-token reader
failure with both native-produced and independently generated KPT.
Do not infer that correcting this record layout alone fixes KPARSE.
