# Merged native KCC/KCPP front end v64j

Set KCC_BASE_SOURCE to 2b90c2e, KCC_SOURCE to the candidate,
and PDP10_PREFIX to the installed tools. Run run-v64j.py.
The actual hosted merged preprocessor is linked with a mock
DAIMOS EXEC/unlink boundary. The harness compares KPTB bytes
with the old standalone KCPP and validates both aliases,
exact counted SIXBIT EXEC arguments, dialect/target propagation,
and the -Z parser optimization mode by KIR5 identity.
Missing source, diagnostic/fatal errors, scratch open/flush
failure, rejected native target, failed EXEC and argument
bounds must not leave scratch files or enter an invalid chain.

Set KCC_HOST and KCC_NATIVE_BUILD to the actual hosted compiler
and native build, then run run-native-v64j.py. This executes the
cross-built driver assembly on PDP-6, changing only the entry
symbol to call it from a fixture. The real DAIMOS ABI headers
are used; preprocessing and kernel calls are mocked. Check the
packed EXEC request, cleanup counts and standalone dispatch.
This is not a full native DAIMOS compiler/EXEC execution.
