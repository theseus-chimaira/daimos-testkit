# Parser bootstrap specialization v63w

Run run-v63w.sh with PDP10_PREFIX, KCC_HOST and KCC_NATIVE_BUILD
set to absolute paths. The source repositories default to the
corresponding checkouts in HOME/git. Build native KCC first.

The fixture executes both native runtime assembly variants on PDP-6
with mock syscalls. It covers nine-bit binary input/output (including
NUL, EOF and short final word), packed ASCII and S6REC text argument
files, diagnostics and valid/invalid counted SIXBIT startup arguments.
This is not a full DAIMOS compiler invocation. Evidence remains under
TMPDIR.
