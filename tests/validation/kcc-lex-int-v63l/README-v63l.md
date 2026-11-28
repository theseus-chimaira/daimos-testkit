# KPT6 integer literal transport

Use f3a9640 (v63k) as KCC_BASE_SOURCE and v63l as KCC_SOURCE.
Run run-v63l.py with Python 3 and PDP10_PREFIX set. The hosted
native-phase harness compares KPT5 and KPT6, KIR2 and assembly,
checks independent integer images/suffix types, diagnostics,
malformed streams and real PDP-6 program executions. Differences
caused by the corrected LL signedness are intentionally permitted
and must be inspected. The new fixture fails on v63k and passes
on v63l. Existing wide conversion runtime is explicitly linked
where required.

For direct native-width testing set KCC_HOST to the freshly
built candidate hosted compiler and run run-native-v63l.sh.
This compiles the production decoder into a standalone test
and executes the 22-case table in both optimization modes.
It does not execute the full native compiler. All evidence is
retained in versioned TMPDIR directories.
