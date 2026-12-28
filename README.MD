# DAIMOS operating-system testkit

This repository tests the **DAIMOS operating system** on PDP-6/PDP-10:
boot and root selection, KINIT/KCORE/MRES, filesystems, device drivers,
DSH, processes, memory management, scheduling, syscalls and user runtime.
Standalone GCC/KCC, DAS/DLINK, optimizer, ABI, assembler-output and CPU
ISA tests belong in the separate `../pdp10-testkit` repository. The
operator-selected guest-native toolchain integration suites live here.

## Boundary between the testkits

Ownership is divided by execution domain for native integration: guest
toolchain tests requiring a booted DAIMOS instance belong here, alongside
OS tests. Standalone compiler and assembler regression tests remain in
`pdp10-testkit`, even when they examine DAIMOS-generated code.

The historical split is recorded by the 150-source v3 manifest, and
the subsequent native re-home by
`tests/validation/NATIVE-TOOLCHAIN-MIGRATION-20261119-v2.md` and its
71-file v4 return ledger. Neither a transfer nor a static test is a
record of guest execution.

## SIMH console regressions

`make test-simh-pdp6-go-pc test-daimos-simh-console-pc` checks the
GO/PC register invariant and interactive console, breakpoint and step
PC preservation. `SIMH_PDP6` may select a private candidate binary.
The two tests retain their separate assertions and require no guest boot.

## Native manual and stream utility regression targets

Use `make test-native-manual-coverage test-cat test-cmp` for the
current-source manual inventory and source-linked host stream tests.
The CAT host suite covers 26 command/edge cases and 112 packed alignment
cases; the CMP host suite covers 38 command cases. The native targets
`test-cat-native`, `test-cmp-native` and `test-cat-profile` require the
explicit matched DXR and boot fixtures declared by their runners.
`make check` reads `probes/daimos-runtime-probes.txt` and the four
standalone coverage drivers. These checks do not replace guest execution.

## Requirements

- POSIX shell and GNU Make, ordinary host utilities and a host C compiler.
- PDP-6 SIMH for PDP-6 runtime/guest work.
- `PDP10_PREFIX`: installed PDP-10 toolchain root.
- `DAIMOS_REPO`: current DAIMOS source checkout.
- `TMPDIR`: writable scratch directory (prefer `$HOME/tmp` by default).
- For OS tests using generic CPU/ISA evidence helpers,
  `PDP10_TESTKIT_REPO` optionally overrides the sibling checkout.

Example setup:

```sh
export PDP10_PREFIX="$HOME/cross"
export DAIMOS_REPO="$HOME/git/DAIMOS"
export PDP10_TESTKIT_REPO="$HOME/git/pdp10-testkit"
export TMPDIR="${TMPDIR:-$HOME/tmp}"
mkdir -p "$TMPDIR"
make test-testkit-scope
make test-daimos-migrated-os-host
```

The two commands above are **static/host-only**, not a guest-boot or
compiler matrix sweep. The shared boundary audit currently passes with
zero problems; see pdp10-testkit/TODO.md for remaining standalone
script and manual-root blockers. The second runs eight bounded OS
helper tests.
`make test-daimos-native-kcc-host` checks the native source stager
24-character filename boundary and guest/host KCC phase membership
and compile definitions. It also generates the native generation-2
probes, compares the complete assembly inventory and checks command
limits. These are bounded host checks, not guest self-host
qualification. `make test-daimos-native-kcc-generation2` is an explicit
256K guest transition check using staged bootstrap DXRs, not a
compiler self-build. It checks refusal with a missing phase, installation
and exact comparison, then a MAKE dry-run using the new compiler path.

`make test-daimos-native-kcc-selfhost` explicitly requests a fresh 256K
two-generation native build with all five phase-image and 60 assembly
comparisons. It reserves 2048 free FCBs using the source-built formatter.
Set `KCC_SELFHOST_TIMEOUT` to change the per-build probe timeout. The
historical preboot and stack-breakpoint diagnostic modes are not part
of the canonical acceptance runner.

`make test-daimos-native-dlink-symbols` checks fixed-base symbol export
and DOBJ re-import. `make test-daimos-native-dlink-capacity` uses the same
private guest build and includes those checks plus 512/513 definitions,
16/17 archives and the exact KCPP link from the nine retained inputs.
The fixture is `tests/validation/native-dlink-symbols/kcpp-link-inputs.tar.gz`;
no earlier boot image or external checkpoint is required. Neither target
is an implicit default regression or a full native self-host test.

The following explicit native KCC diagnostics are not default regression
roots: `make test-daimos-native-kcc-ccpp-diagnostic`,
`make test-daimos-native-kcc-ccpp-exit-trace`,
`make test-daimos-native-kcc-kpt-fatal` and
`make test-daimos-native-kcc-kpt-replay`. They use private build and disk
paths. Select the bootstrap with `KCC_BOOT_BUILD`; it is required for
both KPT tests. `KCC_CCPP_TIMEOUT` controls the CCPP phase timeout;
`KCC_TRUNCATED_KPT` optionally supplies the original truncated native
stream for the fatal-error test. KPT replay requires `KCC_REPLAY_KPT`
and optionally selects `KCC_REPLAY_NORMAL_CHAIN` or
`KCC_REPLAY_CHAIN_KPT`. These are explicit diagnostic modes, not a
completed self-host qualification. The exit trace retains SIMH CTY
transport for its stop instrumentation; the other three use DCS0.

The manual KGEN checkpoint replay now uses
`tests/validation/daimos-native-kgen-cceval-replay.sh`. Provide
`KGEN_REPLAY_WORDS` for the retained native KIR; optionally provide
`KGEN_REPLAY_DXR` for a candidate generator. The original captured
checkpoint layout and hash inputs remain required. These diagnostic
helpers are not new default regression roots.
The original recursive `RM -R` OS assertions have the explicit target
`test-daimos-rm-recursive-os-20261117-v1`; native KCC Makefile suffix
and CLEAN assertions moved to `pdp10-testkit/misc/kcc-host/`.

## Test areas and entry points

- `tests/host/`: DAIMOS host-side assertions and fixture preparation.
- `tests/target/`: small programs exercising DAIMOS on the PDP-6.
- `tests/system/`: kernel, MM, filesystem, devices and boot integration.
- `tests/validation/`: targeted OS invariants, boot/media probes,
  root-state verification, versioned supporting evidence and the
  authoritative regression matrix.
- `tools/`: DAIMOS-specific PTY/SIMH, disk-media and root-state helpers.

`make check` performs the ordinary host and target checks. `make target`
selects the direct OS target group. `make regression` performs the **full,
serial, resumable DAIMOS acceptance sweep**; it may be long-running and
is run only on explicit request. `make regression-status` inspects saved
checkpoints, while `make regression-restart` begins a new sweep.

The authoritative matrix is
`tests/validation/daimos-regression-matrix.tsv` with the summary in
`REGRESSION-MATRIX.MD`. It currently contains 32 rows. The runner
continues after failed rows and records them. Saved old PASS rows
are skipped by the ordinary resume; a final strict sweep requires
regression-restart and source-matched, fixed external inputs.
The missing WCNSLS row-030 recipe is restored. The actual run
is blocked by the DSH initial VM admission gate (16744 words,
limit 16384), before guest execution. Older no-op passes are
not WCNSLS evidence. See TODO.MD.
`COMPILER=gcc` (PDP-6 default) or explicit `COMPILER=kcc` selects the toolchain when
building the DAIMOS programs under test. It does not move generic
compiler correctness tests into this repository.

The DSH guest harness, `tools/daimos-simh-harness.sh`, drives PDP-6
SIMH through `tools/pty-run.c`. The basic and timeout-snapshot variants
retain their distinct behavior. The harness communicates with SIMH
using a persistent FIFO. The declarative probes assert guest output and
exit/terminal conditions. No Python `pexpect`/Tcl `expect` is needed.

Retired mutable-memory compression (PACKED process and zero-bitmap
experiments) and removed D6LZ36 research codecs are not acceptance
targets. Preserve current RAW PURE, disk swap and block-codec tests.
The canonical host block-codec comparison is
`make test-d6codec-host-reference`; the native fixed-core/VFS tests use
`make test-d6codec-native`. DAIMOS_BUILD_DXR_DIR may select an existing
source-matched boot image build for either suite. The current reference
model imports historical codec helpers, which are not production
fallbacks. The VFS host and assembly checks are in tests/system/vfs-*.
The HDD single-member, multimember and recovery suites are in
tests/system/d6fs-hdd; the fresh-host launcher rebuilds its relays.

## Explicit native toolchain guest integration

DAIMOS-specific GCC console integration is owned here:
`make test-daimos-gcc-stdio-console-abi` validates the
GCC variadic console adapter against a recording WRITECHAR sink;
`make test-daimos-gcc-stdio-console-guest-v1` tests the real monitor
in a booted PDP-6 guest. The first historical guest attempt failed in
boot/root I/O; a later 2026-11-23 guest run passed. No fresh guest replay
has been performed with the source-built runtime qualified on 2026-12-14.
For a candidate runtime select matching P10_STDIO_LIBDIR and
P10_STDIO_INCLUDEDIR together. Without these, the ABI test requires the
canonical installed archive/header set. Neither test is in the default
regression sweep. See
`../pdp10-doc/TOOLCHAIN/GCC-DAIMOS-CONSOLE.MD#initial-integration`.

Generic GCC sprintf/snprintf/stdarg tests remain in
`pdp10-testkit/misc/compat/`, without duplicate sources here.

The standalone KCC phase-comparison family (133 files, 48 historical
roots) is now owned by `pdp10-testkit/misc/validation/`. It does not boot
DAIMOS. The native ABI, mocked DAIMOS EXEC, and native runtime integration
checks that depend on the OS source/build remain here. The merged-frontend
host/EXEC harness can locate the relocated shared compiler helper through
`PDP10_TESTKIT_REPO` (default `$HOME/git/pdp10-testkit`).

The 25 native KCC/DAS/DLINK guest suites are not part of normal OS or
compiler runs. List and execute them independently:

```sh
python3 tools/run-native-toolchain.py list
python3 tools/run-native-toolchain.py run TEST_ID
python3 tools/test-native-toolchain-dispatch.py
```

The last command validates dispatch and fixture integrity without
launching DAIMOS. Guest runs still need staged build prerequisites.

## Explicit boot and guest-native OS tests

The relocated DAIMOS boot/media and guest acceptance checks are **opt-in**:

```sh
make test-daimos-aap-stage1-v1
make test-daimos-aap-stage1-trace-v1
make test-daimos-aap-alt-stage1-media-v1
make test-daimos-aap-ptr-handoff-v1
make test-daimos-simh-ptr-tsfs-boot-v1
make test-daimos-native-das-guest-v1
```

These targets need their original SIMH, media, staged build and/or
native DAS prerequisites. Listing a target or passing its static
ownership check does **not** mean it has completed execution.

## Documentation

- `TODO.MD`: open OS testkit tasks and acceptance blockers.
- `STATUS.MD`: dated verification observations, not present-day
  compiler/assembler ownership or a fresh sweep result.
- `REGRESSION-MATRIX.MD`: condensed DAIMOS acceptance stages.
- `tests/validation/TESTKIT-SCOPE-MIGRATION-20261117-v3.md`: canonical
  scope, migration and static enforcement explanation.
- `tests/validation/DAIMOS-AAP-KERNEL-COVERAGE-MATRIX-20261117-v2.md`:
  **historical** DAIMOS kernel static mnemonic coverage; generic AAP
  timing/ISA fixtures remain in `pdp10-testkit`.

Five dated D6FS/DTFS reports now reference their actual production
`$DAIMOS_REPO/tools/host/` sources, not nonexistent testkit-local
copies. The accompanying PDP10 historical-source path audits are in
`../pdp10-testkit/history/`.

Only the explicitly recorded, focused host and ownership checks were
executed for the repository split. Full DAIMOS runtime validation is
still a separate acceptance task.

## DSH current host checks

The current prompt, parameter and positional expansion host tests are
tests/host/daimos-dsh-prompt.sh, daimos-dsh-parameter.sh and
daimos-dsh-positional-expansion.sh. Set DAIMOS_REPO and PDP10_PREFIX.
They link the current DSH source with the existing portable native
SIXBIT reference; parameter and positional cases run in both profiles.
The active conformance, pipeline, failed-launch reap, SOURCE,
argument-frame and variable-heap probes have unversioned paths.
Do not confuse probe-format validation with a live guest pass.
Superseded host test generations are retained only in Git history.
The existing independent dynamic-programming wildcard oracle is
available as make test-daimos-dsh-wildcard. It compares current
matcher range/quote behavior on the host and native PDP-6 rather than
rebuilding a rejected tagged-pattern experiment. Host 12192 comparisons
and all 612 native cases pass with GCC/KCC on SIMH/AAP. KCC AAP
requires 45407331 steps; identical SIMH step controls confirm the
former 15M/30M caps were insufficient, so this combination uses
50M steps and 360s. The final matrix was qualified by component
runs, including the identical DXR retest with the measured budget.
The canonical make test-daimos-text-shared-read fixture reuses
all former shared/buffered/counting cases and tests the actual
text.c and text_direct.c variants on both compilers and emulators.
All eight combinations pass. The direct-only variant exercises
only its exported shared-descriptor API; full retains the counted
wrapper. Six obsolete comparison/adapter inputs were deleted.
Historical candidate
generators for rejected optimization directions have been retired.
Obsolete early replay chains were deleted; independently useful component tests remain.
The current focused grammar test is make test-daimos-dsh-grammar.
It uses the production pull parser and postfix validator with the
existing heap model in both relocation modes. The retired AST source
emitter is no longer tested. The exhaustive parser oracle runs via make test-daimos-dsh-parser-oracle
against the current pull lexer and parser in both profiles.
Its independent AST and indexed lexer reference algorithms remain.
The historical synthetic token caps are applied by the fixture:
lexical error precedence differences are reported separately.
Empty input emits no current tree; the obsolete fixed flat-parser
capacity and error-offset interfaces are not exercised.
The old V218 fixture remains for dependent historical replay scripts.

## Current editor, history and profile tests

The reusable editor line and packed-data suites are
tests/validation/daimos-edcore-line.sh and daimos-edcore-packed.sh.
The latest undo/range cases supersede the earlier EDCORE generations.
The DSH host suites are daimos-edcore-dsh-input.sh,
daimos-dsh-history-cache.sh, daimos-dsh-history-vi.sh,
daimos-dsh-history-record.sh and daimos-dsh-profile.sh in tests/host.
History VI and record tests reuse the cache fixture. The input fixture
models terminal I/O and completion responses, not the semantic
completion implementation. The profile suite compares the current
serializer against the independent copy-out reference, explicitly
serializing hosted length fields. Frozen historical serializers remain
available to dependent replay scripts.

## Current RUN/EXEC and descriptor tests

Use make test-daimos-dsh-run-packed, make test-daimos-dsh-fds and
make test-daimos-dsh-profile. The current RUN/EXEC fixture checks
all 4225 name/value length pairs, 1404 path/FD/ABI comparisons
and 208 caller-owned argument guard/success/refusal cases per
configuration (standard with and without completion; minimal).
The FD fixture uses the actual node descriptor installation and
restoration functions in both profiles. The profile suite includes
worker packet header, prefix, FD footer and failed RUN checks.
Historical candidate-specific caching and argument-arena reuse
contracts are retired, not current requirements. The current profile
and RUN fixtures supersede the former profile generations and the
V262 threshold campaign's host adapter. Its selected 40-word scratch
limit remains unchanged. Independent current reference algorithms,
historical measurements remain; obsolete early replay chains were deleted and the
superseded campaign sources are available in history. Worker-pipe cases now
exercise actual capture/background-group callers in the FD suite:
72 launch, refusal, close and transfer cases per profile, plus full
FD tables. They preserve fail-closed descriptor ownership and check
exact cancellation/WAIT after group transfer refusal. The host model
injects I/O error for a retained capture writer; it does not simulate
blocking EOF. These are host fixtures, not a live pipeline/reap or
scheduler qualification.

## Current DSH guest probe collections

The active conformance and variable-heap fixtures use NAME=VALUE
instead of the removed SET builtin. The canonical builtin, minimal
profile, pipe isolation and extended parameter collections are
probes/daimos-dsh-builtin.txt, daimos-dsh-minimal-profile.txt,
daimos-dsh-pipe-isolation.txt and daimos-dsh-parameter.txt.
Use the extended parameter collection only with the standard profile.
Earlier SET-dependent generations are retired; the independent
UNSET arity and empty/nonempty assignment cases remain. All six
collections (203 probes) pass format checks. An isolated copy of
the previously qualified 96K PDP-6 minimal release passed heap
7/7, failed-launch/reap 3/3, minimal profile 17/17, pipe isolation
11/11 and orderly HALT, with CLEAN D6FS afterward. This is not a
new source build or full guest conformance qualification. The old
four-job resource contract is still unresolved for standard DSH.

The remaining duplicate GETOPTS, READ, background-worker, COMMAND
and EXEC collections have been consolidated to
probes/daimos-dsh-{getopts,read,bgworker,command,exec}.txt.
The canonical EXEC fixture runner is tests/validation/daimos-dsh-exec.sh;
the separate extended PATH runner still uses the shared EXEC probes.
The READ collection has unique probe IDs for its single-variable
and multi-field scripts. All 95 probe formats pass; GETOPTS 19/19
and orderly HALT passed on the isolated previous 96K PDP-6 minimal
release. READ, background-worker, COMMAND and EXEC were not executed
in that round.

The canonical LOCAL, redirection and cursor probe collections are
probes/daimos-dsh-{local,redir,cursor}.txt. LOCAL retains the earlier
SOURCE and file exit-status checks; all 33 probes pass on the isolated
previous 96K PDP-6 minimal release. The native LOCAL descriptor test
tests/validation/daimos-dsh-local.sh reuses actual current frame helpers
and native variable/SIXBIT routines; GCC/SIMH and GCC/AAP pass.
The redirect and cursor guest entry points share one witness builder
(tests/validation/daimos-dsh-redir.sh, with the cursor wrapper).
The separate 20 and 26 probe collections pass format checks only in
this round. Earlier shared-offset rejection expectations are obsolete
after explicit shared cursor integration. The removed SET builtin in
the cursor output-merge probe is replaced with GETOPTS.

## Current scoped cleanup and WAIT lifecycle tests

Use make test-daimos-dsh-scope-cleanup and
make test-daimos-dsh-job-progress. Both exercise current production
helpers and syscall/structure definitions, with injected host syscall
responses, in standard and minimal profiles. Scoped cleanup and
common WAIT events retain all eight cases each. The 1153 lifecycle
cases compare the complete syscall trace and normalized job state
against daimos-dsh-job-progress-reference.txt, copied from the three
byte-identical pre-existing V237 baseline traces (raw SHA256
c2a7df6143e11d47ddb090d4b22689869d8de1f484c22fcb1ed7322e134b52a4).
Only trailing spaces and the historical footer label are normalized;
the current implementation was not used to generate the reference.
TRAP interruption is injected by the inherited fixture, not evidence
of configured TRAP behavior. Historical optimization generators and
superseded host fixtures are retired. Live nested background-job,
terminal STOP/CONT and profile-resource qualification remain separate.

## Retired DSH and PURE/MM diagnostic campaigns

Operator decision 2026-12-14: delete obsolete tests rather than
maintaining separate campaign archives. Git history retains the
committed source versions; historical measurement documents remain.
The three earlier grouped campaign archives were deleted. No
additional archive is maintained. Local changes to retired obsolete
files are deliberately discarded along with the files.

Early DSH campaigns: 326 paths removed, 73 retained because of
standalone test value or remaining dependencies. Later DSH
campaigns: 71 paths removed, 33 retained for test, diagnostic,
accounting or heap-model use. All nine canonical DSH component
Make tests passed after the removals.

Early PURE/MM/Swap diagnostics: 100 paths removed, 137 retained
within the 237-file candidate set. Native MM capacity, exhaustion
classification, swap result and PURE disk reload coverage remain.
Before removal, three selected tests already failed due to stale
test-harness dependencies. Capacity and exhaustion classification
passed after restoring their actual external state and production
lower-bound search dependencies. At that deletion checkpoint the
no-partner swap fixture still required a port; both native no-partner
suites subsequently passed as recorded in TODO.MD and STATUS.MD.
The five selected target statuses were unchanged immediately after
deletion. These are component checks, not a fresh full guest regression.

## Retired native grouped-codec experiments

Deleted 263 obsolete files: 33 early grouped-codec families
(262 files) and the pre-cutover V1350 baseline runner. No new
archive was created. Six old families (61 files) remain because
current or independent toolchain tests still reference their
fixtures or generators, including the shared CRT stack.
Current block-codec host reference passes 26 real boot DXRs,
DSH, eight stress streams, 77191 source words and seven invalid
streams. Native low-core six exact decodes and five malformed
streams, VFS eight valid and nine malformed streams, five full
DXRs and stack canary (52 words high-water) pass before and after
deletion with the full ABI-consolidation build DXR inputs.
The minimal release lacks swap-mres.dxr and cannot supply the
full native corpus; no fixture was excluded. No fresh guest
release qualification. make check and dispatcher validation pass.

## Native DSH SIXBIT component tests

Use make test-daimos-dsh-native-s6 and
make test-daimos-dsh-packed-append. The former retains the
portable-reference and native-assembly variants on PDP-6 SIMH
and AAP with GCC and KCC (eight combinations). The latter checks
4355 destination/source length pairs for each of the three
append interfaces, source padding and metadata, truncation,
guard words and invalid inputs. Host portable reference and both
native compilers on SIMH pass. Restored KCC execution in the
superset fixture before deleting the older two-interface test.
Four fixture/runner paths are canonical; two superseded files
were deleted without a separate archive. These are native
component checks, not a new whole-system guest qualification.

## Native DSH records and alias component tests

Use make test-daimos-dsh-records and make test-daimos-dsh-alias.
Record packing/copying/mask tests retain all 1040 length/mask
combinations and the pipe keyword case. The unnecessary retired
AST parser dependency and old output stub were removed. The host
reference and native GCC/KCC on SIMH/AAP pass. Alias tests reuse
the guarded heap fixture and extract the current production
builtin-variable and alias helpers; actual native record and
slice leaves are linked. The unrelated variable branches are
guarded mocks, not variable behavior tests. SIMH covers 2016
name/value partitions per compiler; AAP retains the previous
85 selected boundary partitions. Both also check full tables,
replacement without allocation, refusal and slot reuse. All four
native combinations pass. Earlier differential candidate runners
are retired; only the current implementation is tested, not
historical candidate comparisons. No source archive.

## Native DSH heap occupancy model

Use make test-daimos-dsh-heap-model. The current two-pool fixture
reuses the independent historical occupancy oracle, with lower
first-fit placement and the actual production allocator. Standard
reserve geometry comes from the current source; minimal uses a
synthetic BSS/stack/BRK arena. The prior 640-operation deterministic
sequence retains allocation/free/growth and refusal checks; former
trim operations exercise growth because trim was removed. Optional
allocation admission remains checked with history enabled.
GCC standard/history/minimal and KCC standard/history each pass
on PDP-6 SIMH and AAP (ten cells) using the private corrected GCC
for GCC compilation and the existing native linker. No guest BRK
or whole-shell high-water claim.

The independent make test-gcc-address-subtraction reproduced the
constant-folder pointer-sign bug in the previously installed compiler.
The correction in gcc/fold-const.c rejects pointer reassociation
before split_tree can discard a subtraction sign. Private
candidate passes 48 native witness cells (both integer ABIs,
four optimization levels, PDP-6 SIMH/AAP and KA10 SIMH), and 24
existing pointer regression cells on PDP-6/KA10 SIMH.
The current installed cc1 (f9c50a0b...) includes the correction
and passes all 48 original witness cells, as recorded in TODO.MD.
Use PDP10_GCC for a source-matched private compiler when needed.
The earlier ten-cell heap-model result remains private-candidate
evidence, not a fresh replay using the installed compiler.
The new Make targets were dry-run after their underlying scripts
passed. Broader compiler regression and remaining heap boundary/
pressure/grow fixture migration are open. Deleted the obsolete
trim fixture/runner, whose 32 non-trim checks remain in the growth
fixture. No new source archive.

### PDP10-JS tests

Run native host regressions with `make pdp10-js-host-tests`.
Run original-media acceptance with `make pdp10-js-boot-tests
PDP10_JS_MEDIA=/path/to/images` (on one shell command line).
`make pdp10-js-tests PDP10_JS_MEDIA=/path/to/images` runs all three stages
sequentially. Override PDP10_JS_REPO to select another emulator checkout.

`make pdp10-js-diagnostic-tests DIAG=DBKAH` explores a bundled DEC
image; DIAG=all selects all bundled DBK images. DIAG_STEPS and
DIAG_SECONDS bound CPU cycles and wall time per diagnostic. Results
are JSON lines. Each diagnostic runs in a separate process. The
DIAMON/SUBRTN load order and entry state are exploratory, not qualified;
all guest outcomes remain UNQUALIFIED and the target fails closed.
Historical startup/completion contracts and SIMH reference comparison
remain outstanding. Do not interpret a HALT or a cycle limit as PASS.

`make pdp10-js-daimos-boot-tests` is a no-op placeholder, also invoked
by the aggregate target. It reports SKIP until DAIMOS supports KI10;
it does not launch an emulator or establish boot acceptance.
