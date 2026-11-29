# Statement facts and scope ownership v64i

Set KCC_BASE_SOURCE to 9530a76 (v64i1, ownership fix alone),
KCC_SOURCE to v64i, and PDP10_PREFIX to the installed tools.
Run run-v64i.py. It compares all token bytes and KIR node
records after masking only the two statement facts. It checks
labels in constant IF arms, reachable suffixes after returns,
switch cases nested in constant branches, repeated local label
names across functions, loops and goto entry through a loop.
Both focused modes execute on PDP-6, as do the corpus programs.
Two malformed fact placements and two mixed versions must fail.

The original v64h parser rejects the repeated label names.
Its integrated compiler also loses the return after the
constant IF in branch(), despite a goto into the alternate arm.
These are independently reproduced baseline defects.

Run run-vla-v64i.sh with KCC_PHASE_BUILD set to the evidence
directory printed by run-v64i.py. This tests VLA declarations
with identical names in separate functions and repeated calls
in both modes, after the new function ownership cleanup.
