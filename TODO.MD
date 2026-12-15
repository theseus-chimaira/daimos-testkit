# DAIMOS testkit - open work

## Current consolidation blockers

- WCNSLS row 030 resolved: the restored Make target now passes an
  actual fresh PDP-6 guest. Canonical fixture and runner
  tests/validation/daimos-wcnsls-raw.c and .sh; original C and all
  assertions unchanged. The HEADLESS boot template disables WCNSLS;
  the test explicitly enables it without the color-scope window.
  No kernel credential or device policy change.
- Standard DSH live editor/completion/variable-heap acceptance passes
  31/31 probes at 96K, logical VM 16384, orderly HALT and CLEAN D6FS.
  Current semantic completion policy requires ECHO STRING operands
  not to complete paths. Canonical completion probe retains the old
  path assertions using an unannotated shell function and checks the
  STRING refusal separately. Full maximum-pressure, timing, history
  and other compiler/CPU configurations remain open.
- Cross-repository boundary audit PASS, zero problems (2026-12-15).
  Relocated path, changed fixture and native ownership issues are resolved. Four checkpoint-specific native KCC recovery
  scripts (archive, FCB, filename and generation-2 resume) are retired;
  their original source is in Git. All nine DLINK checkpoint replay
  variants are retired. The current DLINK capacity test retains the
  four boundary assertions and exact KCPP comparison. The native KCC
  filename and phase-graph host checks
  are registered and PASS. Five further checkpoint-only recovery scripts
  and the superseded one-generation selfhost runner were retired.
  The canonical generation-2 transition and probe generators use
  NAME=VALUE (SET is no longer a DSH builtin). All 60 assembly
  comparisons remain; generated command bounds PASS.
  Fresh 256K transition build and four guest probes passed, including
  missing KPARSE refusal and restoration. The positive install/CMP/MAKE
  transition was stopped by the consolidation session before completion;
  the final preservation probe was not reached. No complete transition
  or native self-host qualification is claimed. The two-generation
  selfhost runners now share one fresh-media entry point, retaining
  the formatter reserve and original acceptance probes. The historical
  preboot and stack-breakpoint experiment remains recoverable from Git.
  The two KGEN replay modes share one runner and media helper; six
  assignment-recovery callers use the canonical helper path. Host
  comparison checks passed; no new guest execution is claimed.
  Four native KCC diagnostics now have canonical paths and explicit
  Make targets. The KPT error-handling test passed nine guest probes
  on a fresh isolated 256K PDP-6 using the retained staged bootstrap,
  including the original truncated-stream input and orderly HALT;
  D6FS CLEAN. The other three diagnostics passed host syntax and
  probe-bound checks only. Fresh current-source native DLINK capacity
  and symbol tests pass 14/14 probes, exact KCPP DXR (35195 words),
  exact symbol artifacts and orderly HALT; D6FS CLEAN. The original
  nine inputs and historical reference are retained as a test fixture.
  Static ownership and dispatcher PASS are not guest execution evidence.
- The serial regression runner resumes past old PASS rows and does
  not bind every external dependency or untracked source file into
  the checkpoint fingerprint. Record complete matched release inputs
  and do not claim a fresh full release result from a mixed sweep.
  See REGRESSION-MATRIX.MD.

- Native DSH SIXBIT, packed-append, wildcard and shared-reader fixtures
  are canonical. Wildcard host12192 and GCC/KCC SIMH/AAP612 each pass.
  KCC AAP completes after 45407331 steps; exact SIMH step comparisons
  at 15M and 30M match AAP, confirming the prior budget was insufficient.
  The KCC AAP runner uses a measured 50M step/360s cap; assertions
  unchanged. Current full and direct-only text readers pass on both
  compilers and emulators, including prior counted-output tests in
  the full variant. The superseded composite and old comparison
  fixtures are retired. Native records and alias fixtures are now
  canonical and pass both compilers on SIMH/AAP. The canonical
  two-pool heap model passes ten profile/compiler/emulator cells
  using the private corrected GCC. The previously installed compiler
  misfolded address subtraction (including O0). The current installed
  cc1 (f9c50a0bbb874759c71bea47817942fd77f43b9c54a5ec2602cda2fe97aa0f55)
  passes all 48 original address-subtraction and eight frame-address
  reload cells. Replaying the heap model with this installation remains
  separate; the earlier ten-cell result used the private candidate.
  The trim-only fixture was retired (unused API removed, all 32
  earlier growth assertions retained in the old grow fixture).
  Next port the independent growth, pressure and boundary fixtures
  for current one-word headers, reserve and history configuration.
  Do not simply weaken BRK expectations or skip history assertions.

- The GCC aggregate and BLT regression sources now have canonical names.
  The shared aggregate driver passes four SIMH/AAP cells, and the BLT
  runner passes all 16 PDP-6/KA10/KI10/KS10 and optimization cells using
  the current installed compiler. The canonical stdio console ABI test
  passes all eight CPU/optimization cells and actual archive linkage
  with source-built integer formatter and console archives, using the
  installed compiler. Explicit paired P10_STDIO_LIBDIR and
  P10_STDIO_INCLUDEDIR select these candidate artifacts. Default installed
  runtime gate still refuses the absent canonical header/archive set.
  The private source-matched GCC prefix now contains the canonical ten
  native and six raw72 archives and matching headers. The default
  console ABI path passes there without candidate environment knobs;
  buffer/integer 32 cells and optional archive 40 dual-emulator cells
  (including 20 negative links) pass. A second private prefix now has
  the matching KCC build, canonical D-format helper modules, and eight
  KCC freestanding archives. All five common archives match GCC;
  all sixteen GCC archives remain unchanged. Six registered runtime
  suites pass under their canonical IDs, plus eight native KCC math
  and eight float-formatter SIMH cells. Complete live installation
  and fresh DAIMOS guest replay remain open. No fallback names for
  stale archives.

- Retired DSH campaigns are deleted; retain remaining standalone tests
  and their dependencies. Do not maintain separate obsolete-source archives. Obsolete
  profile generations and the completed scratch-threshold host adapter
  are retired.
  Worker capture/background-group and FD ownership host cases pass
  against current production paths. Independent pipeline launch-failure/
  reap probes pass on the isolated 96K PDP-6 release image, not a
  freshly built current source image. Host models
  do not prove blocking pipe behavior. In particular, investigate
  retained writer ownership after a refused CLOSE before capture
  reads to EOF; kernel last-reference release can fail, whereas
  this fixture injects an earlier synthetic close refusal.
  Native integration and live guest qualification remain separate.
- Reconcile the DSH resource contract with approved profile scope:
  DSH_MAX_JOBS is 2 in current source, the old test requires 4.
  V220 explicitly approved two entries for the minimal candidate,
  while standard production policy was to remain unchanged.
  Do not silently relax the historical contract. Conformance and
  variable-heap assignments now use NAME=VALUE; heap, minimal-profile,
  pipeline-isolation and failed-launch/reap probes pass on the
  previous release image. Full conformance, standard builtin/parameter,
  SOURCE, argument-frame and fresh current-image qualification remain.
- Port the D6LZ-specific compressed EXEC producer and TSFS lifecycle
  tests to the current block codec, preserving independent wrapper,
  execution and transient allocation checks.
- Reconcile the Stage-1 size gate with current hardware constraints.
  DSK measures 373 words versus the old 352-word development cap;
  no cap was increased. The obsolete historical eight-word saving
  comparison is not part of the current native decoder entry point.
- Port the no-mutable-compression negative test to the current
  three-word DXR ABI and four-argument EXEC loader. PURE shared lifecycle
  fixtures use canonical archive paths. The original host inplace model
  now passes with a sorted MM/arena proof and the shared native provider
  publication fixture; the native inplace and backing tests pass too.
  All eight stale reservation label definitions and five further scope
  label definitions were repaired; stack and RUN finalization gates pass.
  Prefix host/native and mount26 attach/PURE I/O are repaired. The native
  disk-swap fixture uses the three-word DXR, actual fixed block decoder,
  real MM allocator/pin/free/owner leaves and the current mount identity.
  DROP availability now follows DECTAPE.MD's mandatory one-word durable
  DTFS policy (118 cases and all six original negative controls pass).
  The shared current DXR fixture uses TEXT,,STACK, keeping its distinct
  historical TX2 loader case. All 14 previously unexecuted source-selector
  consumers now pass. MM precommit and persistent recovery had stale
  arena/core bounds and missing second-owner provider identity. Both
  corrected native suites pass with their original assertions and exact
  negative-control exits; the two drivers share pure-precommit-mutants.py.
  Canonical paths and Make targets are in use. Physical guest replay of
  the renamed recovery suites remains open.
- The old MM host-model migration is complete for the original MM/swap
  regression cases; make mm-core now invokes nine source-linked native
  and slot-policy targets. Its 50 boot/arena and 46 relocation assertion
  sites and 26 scheduler sites remain covered. The current native swap
  fixture uses the actual bitmap allocator, reclaim, VM destructor,
  scheduler and nonfatal CONT paths: multi-victim fragmentation, overlap
  slide without swap, exact nonresident scheduler winner and READY_ONCE,
  swapped CONT, resident/nonresident destruction after refusal, runtime
  KINIT table construction and reserve/first-fit accounting all pass.
  Mount 1 and 26 pass. Staged VM retirement uses actual storage-mode
  lookup and retains the no-double-free negative control. The original
  host test remains byte-identical as historical reference; mm.c is no
  longer needed by mm-core. The native runners still model physical
  storage/provider endpoints; full KINIT/MINIT, physical media, guest
  scheduler/RT and two-owner exchange qualification are separate.
  Complete the full guest scheduler tests and historical matched-source
  runqueue interleave replay. Both native no-partner swap suites pass
  with the authoritative storage map, 64-tick expiry and all six original
  negative controls. DEVICE first/mid-sector loss halts exactly at the
  BACKSTORE leaf; returned-error rollback is independently covered.
  Forced repeatability is not bounded physical permanent-failure recovery.
- Requalify the D6FS HDD single/multimember/recovery guest suites with
  source-matched media tools and the current block-codec boot artifacts.
- Repair the existing F07 provider-order injector for current source.

## v1814: CAT/MAKE guest acceptance after source-only consolidation

- [ ] Source-linked CAT S6REC host tests and native MAKE frame tests
  passed at v1814. The DSH image-limit dependency is maintained in
  DAIMOS/TODO_USERSPACE.MD. Run current-source native MAKE options/goal tests
  and CAT long-record file/terminal tests in a booted 256K DAIMOS.

Updated 2026-12-09 V105. Only unresolved OS-testkit work belongs here.
Completed v1062-v1064 checkpoint notes are preserved in Git history;
older verification observations are retained in `STATUS.MD` and the
historical status archive. Do not treat a dated 2026-09-30 run as a
current complete regression result.

## Native toolchain integration after re-home (2026-11-19)

- [ ] Validate each suite's prerequisites and expected output against
  current staged KCC/DAS/DLINK sources; fix stale expectations rather
  than weakening actual assertions.

- [ ] Run the 25 relocated guest-native KCC/DAS/DLINK suites individually
  with their prerequisite staged builds and check their original oracles.
  Static fixture and dispatch validation is not guest execution evidence.

## P1 - complete DAIMOS regression acceptance

- [ ] Obtain a clean, source-fingerprinted **full** `make regression`
  result covering host checks, direct PDP-6 OS target tests,
  KINIT/KCORE/MRES size/boot, process/TTY/IPC, scheduler, MM, storage,
  D6FS/TSFS/DTFS, DSH and root/login paths.
- [ ] Independently reassess the 2026-09-30 pre-DSH failure: the last
  recorded serial run reached compressed boot-source and root classes,
  then timed out in the auto-root all-media case. Recheck against the
  current DAIMOS revision before claiming this is still the blocker;
  do not raise timeout limits to hide a real fault.
- Do not restore retired startup-snapshot or SYSINFO interfaces solely
  to increase the test count. Qualify actual current MonitorFS interfaces.

## P1 - INIT configuration and runtime policies

DAIMOS owns administrator policy in INIT, not KINIT. Add acceptance for:

- [ ] Additional/nonessential mounts from `/CONFIG/FSTAB`.
- [ ] Swap reservation selection and activation.
- [ ] LOGSTORE reservation and service selection/activation.
- [ ] Failure handling that leaves the OS bootable and diagnosable.

Hardware discovery/root selection remains the stage-one/KINIT contract;
these administrative decisions must not be moved into the kernel.

## P1 - verify OS test registrations and ownership

- [ ] Audit **indirect and dynamically dispatched** DAIMOS OS scripts,
  update their active registrations, and verify actual runtime
  execution where necessary. The 150-file static migration does not
  prove the full OS test suite has executed.
- [ ] Recheck historical compiler/toolchain-in-guest integration reports
  before interpreting their old paths as current OS test ownership.
  Guest-native compiler integration tests now belong here (v4 return),
  while standalone compiler assertions remain in PDP10.

The authoritative transfer is
`tests/validation/TESTKIT-SCOPE-MIGRATION-20261117-v3.tsv`, with the
readable explanation in the adjacent v3 Markdown document. Earlier
v1/v2 snapshots are available through Git history.

## P2 - harness and documentation

- [ ] Improve CTY input/line-terminator injection when the SIMH console
  reliably delivers the required sequence. This is useful additional
  coverage but does not block v0.9 if DCS0/GE0 login is green.
- [ ] Reconfirm the current DTFS persistence probe inventory before
  publishing numeric totals. DSH-specific test inventory is tracked
  in DAIMOS/TODO_USERSPACE.MD.
- [ ] Keep README.MD for stable usage and ownership, STATUS.MD for the
  latest verified checks, and this file for open work. Preserve older
  detailed checkpoint history in its dated archive, not in the active
  README/TODO.

## Per-utility acceptance

- [ ] For every native utility, retain individually identifiable automated
  regression coverage of the agreed interface, defaults, errors, native
  word/record semantics, applicable I/O and permissions, and resource limits.
  Reuse common drivers and existing accepted tests. Follow the individual
  utility cycle in DAIMOS/TODO_USERSPACE.MD; no bulk parallel porting.
- [ ] Qualify the final self-hosting release image using the external
  testkit, including source/Makefile completeness and clean native rebuild.
  Test code and host-only build tooling are not shipped in the image.

## Acceptance discipline

No compiler/assembler test duplication in the OS suite. Do not hide
required failures with XFAILs, broad skips, longer timeouts or kernel
workarounds. The only release-grade result is a full, provenance-matched
DAIMOS OS acceptance sweep; isolated host/ownership checks are not a
substitute. Tools and compiler fixes belong in their production source
repos, with their tests in `pdp10-testkit`.

## DSH current acceptance dependencies

- [ ] Keep V103 runtime pressure witness, exact V102 source/replay
  identities and actual no-reload observer; extend to full occupancy,
  native KCC, standard/tape and source-matched regular build. DSH
  implementation/size gates owned by DAIMOS/TODO_USERSPACE.MD, not repeated here.
- [ ] Fix the EDCORE v4 PS report parser for COMM containing spaces;
  use the V103 independent gate as the reference. Preserve the actual
  process identity and numeric columns; no weakened memory assertion.

KINIT production-source ADJSP exclusion remains owned here; accepted
v1 evidence is in tests/validation/daimos-kinit-pdp6-stack-codegen-v1.md.
