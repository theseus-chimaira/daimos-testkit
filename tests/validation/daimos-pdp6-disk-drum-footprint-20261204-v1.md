# PDP-6 disk/drum GCC footprint experiment (2026-12-04, v1)

Status: measured fresh GCC cross-build and link, not boot-verified.
Source commit: DAIMOS 5ddb81d3. Toolchain: PDP10_PREFIX=$HOME/cross.
Memory units are 36-bit words, not bytes.

## Configuration

- CPU: PDP-6; compiler GCC; lowmem boot; disk root with drum enabled.
- Physical core for successful image build: 64K words (`0200000` octal).
- KINIT_BADMAP=0, TAPE_FS_ENABLED=0, PURE MRES disabled.
- Strict MRES packages: CTY, CLK, PCLK, SOFTCLOCK, MONITORFS, TTY,
  DSK, DRM, SWAPV481, BLOCKSET and D6FS. Excludes GE and DCS,
  display, tape and optional paper I/O packages.
- This strict package selection is a link/size experiment, not yet a
  tested runtime hardware configuration. The stock SIMH boot.ini still
  enables extra hardware; running it is not acceptance of strict runtime.

## Results

| Item | Default lowmem disk-root | Strict disk/drum packages |
| --- | ---: | ---: |
| KCORE | 11021 | 11021 |
| MRES sum | 7081 | 6923 |
| KCORE + MRES | 18102 | 17944 |
| Permanent last word/address endpoint | 18151 | 17993 |
| 16K permanent address limit | FAIL | FAIL |

The strict profile saves 158 words by omitting GE and DCS packages.
It still exceeds the last-address requirement (16383) by 1610 words.
MonitorFS 1597, SWAPV481 1849 and D6FS 2423 words are large resident
services; removing them just to force a number would alter the requested
system semantics. Further optimization must be measured and correct.

A stock 32K lowmem disk-root image build (full lowmem package set)
failed with KINIT end `107232` octal above stack-safe `077400` octal
by 7632 words. With BOOT_CORE_WORDS=0200000 and SIMH_CPU_KWORDS=64,
the complete `image` target succeeded. Neither result proves that
the running 64K DAIMOS kernel passes boot and userspace acceptance.

## GCC overlay probe

PDP-6 GCC with `-ffunction-sections -fdata-sections` emits named
`.PSECT .text.<function>/ronly` sections; DAS assembled the probe
into a 7-word-text object with two symbols and one relocation.
This establishes build-tool section generation only. Runtime overlay
relocation, call/return safety, eviction and preemption are unimplemented.

## Reproduce

`DAIMOS_REPO=$HOME/git/DAIMOS PDP10_PREFIX=$HOME/cross \
  sh tests/validation/daimos-pdp6-disk-drum-footprint-v1.sh`

The probe reports nonzero `BUILD_RESULT` when the production permanent
size gate rejects the linked image. This is expected here, and must not
be reinterpreted as a passing production build. Versioned details and
diagnostic Make output reside under `$TMPDIR`.
