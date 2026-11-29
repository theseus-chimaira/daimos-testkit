# Scoped backend symbol identities (v64s)

Set KCC_BASE_SOURCE to KCC f8c4706, KCC_SOURCE to the candidate,
and PDP10_PREFIX to the installed tools. Run run-v64s.py.

The hosted split-phase corpus requires identical KPT, KIR and
assembly. KPCODE version 20 deliberately changes symbol IDs and
adds scope-end events. The generated 160-function module checks
both optimized and unoptimized streams, compares the ID
high-water mark during definition generation and executes on
the PDP-6 simulator. The global-declaration pass is counted
separately. Reject malformed scope lengths, references to
expired IDs, oversized undefined IDs, reset after linking the
global list, and both directions of mixed KPCODE versions.
