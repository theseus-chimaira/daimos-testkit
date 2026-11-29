# Compact generator symbol/type ownership (v65a)

Set KCC_BASE_SOURCE to KCC c1e90e4, KCC_SOURCE to the candidate,
and PDP10_PREFIX to the installed PDP-10 tools. Run run-v65a.py.

The candidate actual split generator is built without cctype.c and
with KCC_GEN_HELPERS_V65A=1. Compare KPT, KIR, KPCODE and assembly
byte for byte against the prior split backend. The corpus includes
compiler sources, generated runtime helper linkage with explicit
source declarations, arithmetic, VLA and aggregate initializer cases.
Run the existing focused semantic programs on PDP-6, opt/noopt.
The compiler module corpus exercises multiple graph lifetimes.
The test is not a measurement of native heap peaks or lookup speed.
No intermediate format changes.
