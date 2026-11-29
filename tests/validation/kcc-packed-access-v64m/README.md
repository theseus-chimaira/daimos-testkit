# Polymorphic scalar accesses and AC16 preservation (v64m)

Set KCC_BASE_SOURCE to KCC e4970bc, KCC_SOURCE to the candidate,
and PDP10_PREFIX to the installed tools. Run run-v64m.py.
The harness builds the actual hosted split-phase inventories for both
versions. Each version uses its own KPARSE and KGEN because KIR6
has corrected scratch-register summary semantics.

Six fixtures exercise both optimization modes on PDP-6, including
the mixed-width v64l arithmetic stress test and a new side-effecting
load/store regression. A separate assembly caller verifies AC16
preservation across casts, native exact-width accesses, equality,
and arithmetic. The baseline must return failure status 1; the
candidate must return 0. Both modes are tested. Two new packed
operation variants must occur in the streams. Fourteen malformed
records and four incompatible phase pairs must be rejected.
All evidence is kept under TMPDIR.
