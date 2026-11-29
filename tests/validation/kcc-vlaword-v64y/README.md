# Address-word VLA extents (v64y)

Set KCC_BASE_SOURCE to KCC 3fa3c94, KCC_SOURCE to the candidate,
and PDP10_PREFIX to the installed PDP-10 tools. Run run-v64y.py.
Set KCC_VLA_FOCUSED=1 for the five VLA-focused sources only.

The candidate actual split KGEN is built without cctype.c. KIR7
is intentionally incompatible with KIR6; require identical KPT
and identical assembly outside the explicitly changed fixtures.
The extent fixture is rejected by the old parser for legal VLA
pointer ++/--; require that rejection and successful candidate
compilation. The wide-bound fixture previously failed at runtime
with status 2 in both v64w and v64x (see the v64x documentation).
Candidate PDP-6 tests exercise wide dimensions, sizeof, fixed
outer dimensions, side-effecting bound capture, word and byte
pointer increment/decrement, explicit register pointers, wide
positive and negative pointer indices, and existing VLA cases.
Wide-v64x.c remains compile-only; wide-v64y.c is the execution
oracle for wide bounds. Reject malformed VLA records with status 1
and incompatible KIR in both directions. No native compiler
process execution under DAIMOS is implied by these guest tests.
