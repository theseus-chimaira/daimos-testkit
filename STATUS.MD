## 2026-12-13 - Consolidated main actual make boot V1

Fresh GCC V2214 full PDP-6 96KW and lowmem KA10 64KW minimal DSH images.
Actual make boot via existing PTY/DCS harness, 9/9 per CPU. HEADLESS
scope generation corrected; no test-only simulator INI rewrite. CAT/CMP
stack 86/95 PDP-6, 87/97 KA10; both DSH logical VM 12288. HALT and
postflight D6FS CLEAN on both. Evidence HOME/tmp/
daimos-release-v20261213-1.Kxut2G. Versioned probes retained below
in tests/validation/daimos-main-boot-20261213-v1.

## 2026-12-13 - Host source parity V2 and system checks

35 shared host sources and three SIXMD library sources match. Host
SIXMD 88 descriptors, 105 lookups, 35 profile controls; native decoder
and bundle 8/8 (GCC/KCC SIMH/AAP). DSH semantic host PASS. Staged host
install transfer and 88 P10RUN backend cases PASS. Fresh PDP-6 96KW
minimal GCC image, seven DCS probes including automatic CAT/CMP stack
fields, D6FS CLEAN. PROCINFO canonical packed BRK fixture including short
span: PDP-6 SIMH/AAP and KA10 SIMH, old-code negative control PASS.
KA10 KCC DSH links after restoring shared output and memset helpers,
full image rejected by shell limit (19667 > 15360 words). No full
KA10 boot claimed. Evidence HOME/tmp/host-runner-sync-v20261213-1.a44ohy.

## 2026-12-12 - System consolidation V1

Canonical minimal PDP-6 96KW image: seven live checks PASS; D6FS CLEAN.
Canonical headers: 21 negative controls; 88 cross-backend regression cases
PASS. EXEC V200 rollback 8/8; V1719 owner/rollback regression PASS.
V16 physical MEMINFO: PDP-6 SIMH/AAP and KA10 SIMH PASS.
Native KCC source compile/LS/HALT PASS. P10FOLD I/O skip and V35 selection,
P10SUPER V291/V293 admission regressions PASS. No comprehensive replay of
all retained historical suites. Evidence HOME/tmp/system-consolidation-20261212-v1.oeaTCHgz.

## 2026-12-12 V20261212-3: compact CAT/CMP stream builds PASS

Same matched 96KW PDP-6 GCC kernel/V385 DSH. CMP host38/38 and native
44/44; CAT host26 command/edge cases plus112 alignment cases, legacy
V1814 and V369 sink lifetime PASS, native26/26 per compiler, profile
19/19. All guest disks CLEAN; exact expected output words. Observer
signatures matched only their intended images among111 plain DXRs.
GCC CMP/CAT image974/982, BSS25/24, VM2048; KCC1298/1319 BSS24/24,
VM3072. No heap growth. CMP equal1320 words13757/17308 samples;
CAT GCC raw/6/NE3557/11566/132191, KCC3829/14900/165499.
Existing native/profile drivers reused with V3 DXRs; no new kernel or
observer changes. Evidence HOME/tmp/stream-opt-v20261212-3.eJ573U.

## 2026-12-12 V20261212-2: CMP native word comparison PASS

Host CMP36/36, existing native tools23/23, GCC and KCC native CMP19/19
each on matched 96KW PDP-6 fixture; complete guest suite44/44 CLEAN.
Shared unsigned numeric parser extraction gives14/14 byte-identical
affected native DXRs. V28 read-only observer: old/GCC/KCC logical
VM2048/3072/4096, stack118/149/154, heap growth0; equal1320-word
comparison15364/17478/21624 sampled user instructions. Initial V1
GCC/KCC20365/28722 improved by bounded signed countdown in V2.
Tests in tests/host/cmp-v20261212-1 and tests/validation/cmp-v20261212-1.
Owner-associated transient extra4096 words not attributed to CMP RAM.

## 2026-12-12 V20261212-2: CAT resource profile PASS

Matched 96KW PDP-6 SIMH fixture, old GCC and new GCC/KCC CAT. All
19 probes pass, including seven exact output word comparisons and
cleanup; CLEAN shutdown. V28 read-only observer extended for ordinary
DXR2 word-pair binding. Peak logical VM3072 GCC/4096 KCC, stack
135/143 maximum for new builds, no heap growth or invalid samples.
Raw GCC3567 vs old12387 sampled user instructions. Initial profile
filled the 4096-word MEMFS; corrected driver removes each result.
Instruction count is not elapsed time. Owner-associated peak includes
unattributed extra4096 words, documented separately. Reproduce with
test-cat-profile-v20261212-2 and explicit matched fixture/images/observer.

## 2026-12-12 V20261212-1: CAT native word/S6REC PASS

New source-linked host CAT command suite passes 21/21 cases; the original
V1814 streaming groups also pass. GCC and KCC CAT DXRs pass validation
and each passes 21/21 focused PDP-6 SIMH guest probes on the qualified
GCC kernel/V385 DSH fixture, with exact raw and formatted word comparisons,
actual DSH pipeline, 1000-character record, error redirection and CLEAN
D6FS shutdown. The fixture name CATV1 is not an installed alias. Run
test-cat-v20261212-1 and test-cat-native-v20261212-1 (explicit CAT_DXR,
CAT_FIXTURE_BUILD, CAT_DSH_DXR). Resource profile completed in V2 above.

## V20261210.10: retired mutable-memory compression fixtures

Compression-only suites and their active registrations are removed.
The V9 legacy TX2 compatibility check remains; RAW PURE, disk swap,
D6 file/boot codecs and generic stack diagnostics remain independent.
Historical comparison experiments require matching older revisions.

# DAIMOS testkit - current verified status

## 2026-12-01: standalone phase-suite ownership corrected

Moved 133 compiler-only files (48 historical test entrypoints) into
pdp10-testkit. No C/ASM/header fixture bytes changed. The actual DAIMOS
ABI and runtime integration suites stay here, with the shared compiler
phase import adjusted to its authoritative owner. Native dispatch still
passes its static 25-suite, 71-fixture audit; no fresh native guest boot
is claimed. Cross-repository ownership passes. The moved KIR v65b
suite passed its historical 196 stream identities, 22 standalone
PDP-6 runs, and seven malformed input rejections. See
pdp10-doc/TOOLCHAIN/PDP10-TESTKIT-INVENTORY-OWNERSHIP-20261201-V1.MD.

## 2026-11-23 v1824: production D6 block host/reference identity PASS

The recovered detached v1452 host codec comparison was adapted to
the current KCORE/Stage-1 corpus. The actual production C host
compressor and strict decoder are compiled from DAIMOS source; the
independent v1421 Python encoder must produce identical words. All
31 current boot DXRs, the real DSH DXR and eight deterministic
stress streams (94,276 decoded source words) matched exactly, and
seven malformed/trailing streams were rejected. The v1458 native
component suite separately passed six valid fixed-core decodes,
five malformed core cases, the VFS matrix and all five Stage-1
native assemblies. Host equivalence is not a fresh guest cold boot.
See `tests/validation/d6codec-host-reference-v1824/README-v1824.md`.

## 2026-11-23 v1821: D6CODEC fixed-low-core symbol check consolidated

The detached v1459 `link-v1459.py` map assertion verifies an
additional invariant beyond the existing byte-exact five-Stage-1/
KCORE comparison: the shared decoder starts at 000060, occupies
exactly 53 words, its VFS/buffer adapters are outside that region,
and the retired v1452 symbols are absent. The v1821 test recovers
this check against a source-matched KCORE build map and rejects five
mutated symbol maps. This is a linked-map test, not a fresh device
cold boot or proof of otherwise open DTC/MTC boot regressions. Run
`make test-d6codec-lowcore-map-v1821` after building DAIMOS.

## 2026-11-23 v1820: native manual inventory from live manifests

The recovered v1073 manual audit used an obsolete host MKSWAP
formatter path and expected a native KCC manual in a retired source
location. The new v1820 check compares public+standalone DXR build
targets to the current `PUBLIC_MANUAL_NAMES`, validates actual SIXMD
pages and installed optional assembler utility pages, and checks that
native MKSWAP is still planned rather than advertised as installed.
It does not claim coverage for external compiler packaging or for the
retired host MKSWAP utility. Run `make test-native-manual-coverage-v1820`.

## 2026-11-23 v1819: BCACHE LOW allocator assertion restored

The pre-existing native BCACHE allocation test still asserted
`MM_ALLOC_HIGH`, while production since v1636 requests LOW. Its
pre-correction source-linked baseline failed. The fixture now verifies
the actual production LOW preference and retains its 0201-word slab,
owner-6, fetch and reclaim checks. A new native PDP-6 negative control
reverts only the current LOW argument to the old HIGH argument: the
original production test passes and the unsafe mutant is rejected by
the guest exit oracle. Run `make test-bcache-low-placement-v1819`.
This focused kernel-cache test does not provide fresh six-process
physical PURE evidence or full guest memory-layout acceptance.

## 2026-11-23 v1818: historical DTFS write ABI test consolidated

The recovered v206 raw DTC write-register probe used an obsolete
`bcache_reclaim`-in-write ABI. Its assertion is now source-linked to
the current production `dtfs_dtc_write` and `bcache_invalidate_all`.
The real PDP-6 simulator baseline passed the exact UNIT/BLOCK/BUFFER
contract after a deliberately clobbering intent gate. Two mutations
(reintroducing write-time reclaim; corrupting AC2 in invalidation)
reached the native oracle and were rejected. This is a focused
source-linked unit test, not whole-guest DTFS/media acceptance. Run
`make test-dtfs-write-abi-v1818`. The two original v206 files are
preserved in a verified backup before their detached worktree cleanup.

## 2026-11-22 v1815: physical STOP/foreign-TERM evidence replay PASS

The recovered v1682 STOP/foreign-TERM verifier requires the real APR
growth event in addition to the existing preserved physical owner,
scheduler, saved user-PC and MM source checks. Replaying the accepted
48K GENERAL and STRICT v1682 original console evidence passed both
original oracles, while ten mutations of original physical B words
and event witnesses were rejected (five per profile). This is a
bounded replay of preserved physical evidence, not a fresh guest run
or release acceptance. See
`tests/validation/pure-stop-foreign-v1682/README-NEGATIVES-V1815.md`.

## 2026-11-22 v1814: CAT/MAKE source consolidation host PASS

The source-linked CAT regression passed exact native S6REC forwarding
for zero, 7, 258, 259 and 1000 characters, mock short word reads/
writes, long terminal output, EOF and malformed records. The CAT-only
archive object avoids 91 words of shared `libc/text.c` code growth.
The native KCC/DAS MAKE frame comparator passed: octal `01113`
(587 words) before -> `0172` (122 words) after, saving 465 stack
words; TEXT 7876 -> 7748, BSS stays 839. Both native CAT and MAKE
DXRs linked. A fresh source-matched native MAKE guest boot attempt
stopped at DSH 036133 > 036000 before simulator runtime. The v1814
run did not establish guest acceptance. Test and evidence details:
`tests/host/cat-make-consolidation-v1814/README-v1814.md`.

## 2026-11-22 v1812: source-linked host toolchain correctness PASS

`make test-toolchain-extern-expiry-v1812` passed with the current
DAIMOS host sources and the standalone pdp10-tools dirty candidates.
Actual DAS DOBJ1 fixtures exercise unused EXTERN declarations, missing
referenced definitions, selective DARC archive extraction, and both
right- and left-half symbol relocations. Direct P10RUN source evaluation
rejects SIMH step/time expiry with an initialized zero status, while
accepting the completed-zero control. The old DLINK and P10RUN sources
failed their respective negative controls. This is host acceptance,
not native guest execution or full DAIMOS regression acceptance. See
`tests/host/toolchain-extern-expiry-v1812/README-v1812.md`.
The opt-in native PDP-6 simulator test also PASSED: the unchanged v014
guest completed successfully in GO mode, while a one-step limit
produced `Step expired` and was rejected. This runs a bare-machine
guest, not a native DLINK program under DAIMOS.
Running the same actual forced-one-step guest against the original
P10RUN source reproduced the false PASS as a negative control.

Updated: 2026-11-19. This file records **verified** testkit ownership
and focused checks only; it does **not** certify a full DAIMOS release
or regression sweep.

## Ownership and migration

The compiler/assembler and OS repositories have separate active owners
under the 2026-11-19 v4 native return:

- `pdp10-testkit`: standalone GCC, KCC, DAS, DLINK, compiler ABI,
  codegen, optimizer and PDP-6/PDP-10 ISA tests.
- `daimos-testkit`: DAIMOS boot, KCORE/MRES/KINIT, DSH, devices,
  storage/filesystems, processes, syscalls and runtime acceptance,
  including all 25 boot-backed native toolchain integration suites.

The 2026-11-17 v3 transfer reconciles 150 original source identities:
127 compiler/assembler identities moved or deduplicated into PDP10
(99 relocated, 28 already owned) and 23 OS tests/helpers moved here.
The later v4 return restores 71 guest-native script/fixture files
from PDP10 to DAIMOS, removes their 25 manual PDP10 registrations, and
registers them as explicitly selected native integration suites here.
Cross-repository ownership and static dispatch checks pass. **No guest
compiler or full DAIMOS regression suite was executed during v4.**

## Focused verification (2026-11-19)

- All 25 native test roots are registered in DAIMOS with 71 restored files.
- Shell and Python static checks and the source/fixture hash audit pass.
- The PDP10 cross-boundary audit and both dispatch tests pass without
  launching SIMH, KCC, DAS or a guest operating system.
- The 25 native runtime oracles remain unverified pending staged builds.

## Earlier focused verification (2026-11-17)

- The shared cross-repository source/fixture/ownership guard passed.
- Eight relocated bounded DAIMOS host validations passed.
- The isolated DAIMOS recursive `RM -R` and retired assembler RM checks
  passed after separating them from KCC MAKE suffix assertions.
- `pdp10-testkit` registered host verification passed 20/20, including
  ownership, source-integrity and historical-document path checks.
  No compiler/assembler source,
  kernel or simulator implementation was changed as part of the move.
- Both testkits' v3 transfer manifests match byte-for-byte.

**Not executed:** a fresh full `make regression` DAIMOS sweep, the
operator-selected boot/media/native DAS guest suite, and the deferred
indirect/dynamic OS script-call audit. See `TODO.MD` for open items;
passing the static guard does not imply runtime tests passed.

## Historical results

The former 208 KB running status chronology, including the last
2026-11-09 KCC/KIR1 observations and earlier runtime tests, is retained
at `tests/validation/history/DAIMOS-TESTKIT-STATUS-THROUGH-20261109-v1.md`.
The text there is a historical source snapshot; its compiler paths
and test ownership are not current. See the versioned v3 migration
report in `tests/validation/` for the active paths.

## Production source documentation audit (2026-11-17)

Five dated D6FS/DTFS reports had relative `tools/host/` references
which could be mistaken for testkit-owned source files. They now use
`$DAIMOS_REPO/tools/host/d6fsck.c` or
`$DAIMOS_REPO/tools/host/mkdtfs.c`. Both production files were located
in the separate DAIMOS source repository. These are documentation
corrections only; no D6FS/DTFS native runtime result was rerun.
PDP10's independent historical-source crosswalk and Markdown path
audit are described in
`../pdp10-testkit/docs/PDP10-HISTORICAL-DOC-PATH-AUDIT-20261117-v1.md`.

Consolidated OS evidence: [OS acceptance](tests/validation/OS-ACCEPTANCE-RESULTS-V15.MD).
Historical reports are preserved in the local pre-consolidation Git archive.
