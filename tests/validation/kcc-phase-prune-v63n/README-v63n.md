# Native phase pruning v63n

Use 5ed7eff as KCC_BASE_SOURCE and the candidate v63n tree as KCC_SOURCE.
Set PDP10_PREFIX and run run-v63n.py with Python 3. This builds the
actual compact hosted phase inventories of both source trees, including
CCKGEN and CCEVALGEN, then compares KPT7, KIR2, KPCODEC and assembly
byte for byte. The two generators read the same input filename because
KPCODE module metadata contains that name. It covers compiler source
units, packed scalar/aggregate operations, quoted identifiers, strings,
wide integer and floating literals on PDP-6 and KI10 with and without
optimization. The six focused PDP-6 fixtures also execute in both modes.
All evidence is retained under versioned TMPDIR directories.
