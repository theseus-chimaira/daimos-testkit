# DAIMOS REGRESSION MATRIX

THE SERIAL RESUMABLE DAIMOS ACCEPTANCE SWEEP INCLUDES USERLAND AND
KERNEL COVERAGE. THE EXACT ORDER AND MAKE TARGETS LIVE IN
`tests/validation/daimos-regression-matrix.tsv`; THIS FILE IS THE COMPACT
HUMAN-READABLE VIEW.

| ROWS | AREA | COVERAGE |
| --- | --- | --- |
| 001-003 | HOST / TARGET / SIZE | HOST CHECKS, DIRECT PDP-6 TARGET TESTS, MRES, PERMANENT SIZE, P10FOLD, STAGE1 SIZE |
| 004-008 | BOOT / LOGIN | BOOT SOURCE, ROOT CLASS, AUTO PRIORITY, CROSS-MATRIX, LOGIN LIFECYCLE |
| 009-016 | PROCESS / TTY | MONITORFS, CREDENTIALS, PROCESS LIFETIME/HIERARCHY/DOMAINS/EVENTS, TTY, WORD I/O, JOBS |
| 017-022 | SCHEDULER / MM / IPC | NORMAL AND RT SCHEDULING, 32K BOOT, STACK WATERMARKS, PIPES, SWAP, UUO ISOLATION, TRAPS |
| 023-027 | STORAGE | D6FS, BCACHE, LOGSTORE, DSK270, DRM236, DECTAPE, DTFS/TSFS |
| 028-030 | SYSTEM / RUNTIME | KERNEL/STAND RUNTIME, D6FS HDD/RECOVERY, RUNTIME, EXEC, DISPLAY AND MULTI-TTY |
| 031 | DSH | CONFORMANCE |
| 032 | TOOLS | PDP-10 TOOLS AND D6FS CHECKER OWNER-ID WIDTH |

The matrix currently contains 32 rows and 126 Make-target references.
The runner continues after a failed row, uses make -k within each row,
records failures, and exits nonzero if any row fails. A restart of the
ordinary sweep skips saved PASS rows, even if their fingerprints are old.
The checkpoint records Git HEAD plus tracked-diff fingerprints for
DAIMOS and testkit, and a matrix checksum combined with selected
compiler fingerprints (GCC driver/cc1/libgcc or KCC executable).
This does not fingerprint all untracked files, installed tools, runtime
archives, media or emulator inputs. Keep these fixed and record their
identities separately for release acceptance.

Current blocker (2026-12-14): restored the missing
test-daimos-wcnsls-raw recipe in row 030; all 126 target references
now have explicit rules. The original fixture executes its private
boot build but stops at the DSH initial VM size gate: 16744 words
versus 16384 allowed. No WCNSLS guest execution or coverage PASS.
Earlier no-op target results are not WCNSLS evidence. No gate changed.

`MAKE REGRESSION-STATUS` SHOWS `PASS` FOR A PASS FROM THE CURRENT SOURCE,
`OLD` FOR A PASS RETAINED FROM AN EARLIER FINGERPRINT, `FAIL` FOR A SAVED
FAILED ROW, AND `TODO` FOR AN UNFINISHED ROW. THIS ALLOWS A LONG SWEEP TO CONTINUE AFTER A FIX WITHOUT
PRETENDING THAT EVERY EARLIER ROW WAS RERUN ON THE NEW REVISION.

`MAKE REGRESSION-RESTART` REMOVES SAVED ROWS AND STARTS AT 001. USE THAT FORM
FOR THE FINAL STRICT SINGLE-REVISION RELEASE/ACCEPTANCE RESULT.
