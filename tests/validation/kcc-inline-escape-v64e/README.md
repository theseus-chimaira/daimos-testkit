# Inline numeric escape scanner v64e

Set KCC_BASE_SOURCE to 020f954, KCC_SOURCE to v64e,
KCC_HOST to its hosted KCC executable and PDP10_PREFIX to
the installed toolchain. Run run-v64e.py.

The test compares all four split output streams and executes
both optimized and unoptimized literal fixtures on PDP-6.
It compares eleven actual parser diagnostic cases, and checks
the intentional correction of hosted hexadecimal overflow
recovery to the native 36-bit word behavior. An independent
Python integer oracle checks 99 hexadecimal cases, all 512
three-digit octal values and non-ASCII input using the actual
scanner macros on both host and PDP-6.

The existing kcc-parse-prune-v63u corpus supplies broader
four-stream identity coverage.
