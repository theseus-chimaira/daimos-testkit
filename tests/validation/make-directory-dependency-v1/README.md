# Directory prerequisite diagnostic v1

This reproduces the observed dry-run/actual-build difference in native
MAKE on D6FS. It deliberately tests the OLD behavior, not the desired
order-only prerequisite semantics. Seed reproducer-v1.mk as packed
SIXBIT text at /CONFIG/MDIRV1 on a disposable full PDP-6 guest and run
reproducer-v1.probes with the SIMH harness. The test creates a private
/TEMP/MDIRV1 directory. It expects OLD_REBUILT during actual MAKE but
not during MAKE -N.

Verified on 2026-12-02: 11/11 probes passed. BUILD mtime 023301236213,
OLD mtime 023301236214 before the build. After creating NEW, BUILD
mtime 023301236217; OLD is unnecessarily rebuilt. Evidence retained
under HOME/tmp/daimos-make-directory-dep-v1.q7yyJi.

A future order-only prerequisite regression should use an explicit
order-only edge, require OLD not to rebuild, verify that a missing
BUILD is created, and retain the normal-dependency case as a control.

## Corrected implementation

`run-order-only-v1.sh` uses the private MAKE binary and the matching
staged KCC Makefile from MAKE_ORDER_CANDIDATE_V1. It constructs separate
full-256K media using the previous immutable boot inputs and candidate
KCC source snapshot. It does not update the running compiler guest or
install MAKE. Required variables are checked by the runner.

21/21 probes passed on 2026-12-02 (daimos-make-order-only-v1.MwMxCY),
including real/dry-run agreement, phony order-only prerequisites,
missing directory creation, duplicate normal-edge precedence, ordinary
directory dependency control, automatic variables, missing prerequisite
and cycle errors, and complete native KCC dry-run. No production binary
or staged source was deployed.
