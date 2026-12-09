# DAIMOS testkit - open work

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
