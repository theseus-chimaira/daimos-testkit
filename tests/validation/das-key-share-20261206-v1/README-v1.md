# Native shared mnemonic key regression

classifier-check-v1.py extracts actual V18 and V19 staged C
classifiers and compares their directive, mnemonic-membership,
and packed-key results for mixed case, recognized names and
near misses. Supply the frozen V18 das.c, V19 das.c and an
unused evidence directory. 161784 input comparisons pass.
This is compatibility testing, not a hardware ISA oracle.

policy-fixtures-v1.py creates two independently encoded
positive images and five negative sources. Build BASEOK
with frozen host DAS -A -F -B and KERNELOK with -A -F -K;
check their DXR image at file word 2 and zero relocation
bitmap. BADADJ, BADPORT, BADXCT, BADIBP and BADIO must
fail in -B. policy-run-v1.sh tests positive images, negative
status and scratch cleanup in SIMH/D6FS. Use the same
environment and matched native pair as opcode-run-v1.sh
from das-op-family-20261206-v1.

Repeat standard regression, stress, opcode, lexer and startup
suites. Verify kernel map, exact installed pair and result counts.
Observed regression and opcode suites must use a read-only
observer matched to the actual bundle identity. Other suites
are functional only; do not infer a comprehensive peak bound.
