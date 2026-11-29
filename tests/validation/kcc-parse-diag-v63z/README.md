# Streaming parser diagnostics v63z

Set KCC_BASE_SOURCE to c88a0d3, KCC_SOURCE to v63z,
KCC_HOST and KCC_NATIVE_BUILD to the corresponding absolute
host compiler and native build paths, and PDP10_PREFIX to
the installed tools. Run run-v63z.py.

The fixture compares bounded diagnostic output with the old
formatter, tests compiler-specific format extensions, counters,
stdout/stderr routing and numeric formatting, and executes the
actual native parser diagnostic/runtime assembly on PDP-6.
The candidate also emits a 3500-character message without the
old 2000-character buffer. The generated oracle escapes question
marks to prevent trigraph translation. Syscalls are mocked;
this is not a full native compiler invocation.

The existing kcc-parse-prune-v63u/run-v63u.py corpus additionally
compares all four intermediate/output streams.
