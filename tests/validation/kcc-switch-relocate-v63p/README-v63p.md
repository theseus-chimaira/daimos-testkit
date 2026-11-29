# Nonlinear switch relocation and pruning v63p

Use KCC_BASE_SOURCE at 4d6b7f3 (v63o) and KCC_SOURCE at v63p.
Set PDP10_PREFIX and run run-v63p.py with Python 3. This compares
the actual compact hosted pipelines on PDP-6 and KI10, with and
without optimization. KPT and KIR must remain identical. KGEN
records a finalized nonlinear dispatch in KPCODED; small linear
switches retain the historical peepholes. Each focused PDP-6
program is executed against the independent expected results.
The suite checks the dense overflow and signed-boundary regressions
from v63o, maximum cases, hash variants, nested control, register
pressure, malformed records and incompatible stream versions.
The candidate KOPT link inventory excludes CCASMB.
Evidence is retained in versioned TMPDIR directories.
