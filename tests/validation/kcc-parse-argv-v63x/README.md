# Parser startup allocation v63x

Build native KCC and set KCC_HOST and KCC_NATIVE_BUILD to
absolute paths. Run run-v63x.sh. PDP10_PREFIX is required;
repository locations default to HOME/git. The native bootstrap
fixture checks exact argument text allocation, no arguments,
empty arguments, writable strings and pointer vector, all 16
maximum-length arguments, invalid input, allocation failure,
return status and releasing the allocated text. It uses a mock
allocator, not the full DAIMOS heap or process environment.
