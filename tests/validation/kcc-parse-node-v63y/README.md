# Private compact parser nodes and chain runtime v63y

Run run-v63y.sh with KCC_HOST and KCC_NATIVE_BUILD set to
absolute paths and PDP10_PREFIX pointing to the tools. The
parser fixture executes the actual CCNODE-PARSE assembly and
verifies the six-word NODE, 205 live nodes (including two
overflow blocks), allocation footprint, stable indices and
cleanup. The chain fixture executes both native chain variants
and validates their KGEN EXEC records with mocked syscalls,
including optimized/unoptimized argument lists and path length
rejection. Full DAIMOS native compilation is not covered.

The existing kcc-parse-prune-v63u/run-v63u.py differential
harness can be rerun using the v63x baseline and v63y candidate.
