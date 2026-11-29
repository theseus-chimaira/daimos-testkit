# Integer-only split generator conversion profile (v64x)

Set KCC_BASE_SOURCE to KCC af553d3, KCC_SOURCE to the candidate,
and PDP10_PREFIX to the installed PDP-10 tools. Run run-v64x.py.

The candidate split generator is built with the same
KCC_GEN_INTEGER_CONV_V64X=1 profile as native KGEN. The comparison
requires byte-identical KPT, KIR, KPCODE and assembly across
the full corpus, including the compiler source files. Additional
VLA cases exercise narrow, qualified, exact-width, unsigned and long
integer bounds, pointer arithmetic and side-effecting bound capture.
The wide integer fixture is compile-only: a separate runtime probe
reproduced an existing wide-bound VLA access bug in both baseline
and candidate, so do not claim wide VLA execution correctness here.
The historical hosted GEN driver retains its full conversion layer.
