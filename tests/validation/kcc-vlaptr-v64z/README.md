# Declaration-time VLA pointer capture (v64z)

Set KCC_BASE_SOURCE to KCC e55b685, KCC_SOURCE to the candidate,
and PDP10_PREFIX to the installed PDP-10 tools. Run run-v64z.py.
KCC_VLA_FOCUSED=1 selects only the six VLA sources.

The candidate split KGEN is built without cctype.c. Verify identical
KPT, and unchanged assembly outside the explicitly listed VLA cases.
The new fixture checks capture before initialization, uninitialized
pointers, changes to the source bound, loop declarations, reuse of
captured typedef dimensions, and local static pointers whose type
bounds must be recaptured on each entry while storage stays static.
The baseline fails the original capture check (status 1).
No intermediate format changes.
