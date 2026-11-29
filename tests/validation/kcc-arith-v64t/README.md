# Shared scalar arithmetic dispatch (v64t)

Set KCC_BASE_SOURCE to KCC 829b254, KCC_SOURCE to the candidate,
and PDP10_PREFIX to the installed PDP-10 tools. Run run-v64t.py.

The hosted split-phase corpus compares all four streams exactly
(KPT, KIR, KPCODE and assembly) in optimized and unoptimized
modes. It covers compiler source units, integer and wide division,
casts, shifts, packed fields and floating arithmetic. The new
fixture exercises word, wide and floating arithmetic, compound
assignments, narrow conversions, and side-effecting packed
and representation-polymorphic increments/decrements.
It executes on PDP-6, with the existing software double helpers.
