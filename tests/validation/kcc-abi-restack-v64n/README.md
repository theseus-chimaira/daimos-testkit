# Fixed ABI argument stack maps (v64n)

Set KCC_BASE_SOURCE to KCC 93261d7, KCC_SOURCE to the candidate,
and PDP10_PREFIX to the installed tools. Run run-v64n.py.

Eight fixtures exercise both optimization modes using actual hosted
split phases and PDP-6 execution, including a new test for register
holes after a stack-only aggregate, a split pair, and hidden result
pointers. Both baseline and candidate must pass. Ten malformed
records and both directions of mixed KPCODE versions must fail.

With KCC_HOST set to the candidate integrated hosted compiler,
run-targets-v64n.sh also runs the new fixture on KA10 and KI10.
Evidence is retained in TMPDIR (default HOME/tmp).
