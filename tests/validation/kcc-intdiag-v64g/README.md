# Deferred integer diagnostics v64g

Set KCC_BASE_SOURCE to e21c9e7 (v64e), KCC_SOURCE to v64g,
and PDP10_PREFIX to the installed tools. Run run-v64g.py.

The independent wire oracle maps KPTA integer records and
attribute-integer diagnostic records to KPTB records, checks
ordered diagnostic events and all remaining token payloads,
and compares KIR3, KPCODED and assembly byte-for-byte.
Twenty-five diagnostic cases cover invalid digits, suffixes,
overflow, ignored attributes, size attributes, lookahead and
macro expansion. Thirteen malformed records and both mixed
versions must fail. Twelve generated PDP-6 programs execute.
KI10 cases select input preprocessing/parsing target; compact
generation remains PDP-6. Evidence stays in versioned TMPDIR
directories.
