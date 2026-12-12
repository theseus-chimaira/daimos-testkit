#!/bin/sh
# Native low-memory disk bootstrap, no dependency on DSH or a full root image.
# Test real freshly built INIT and real writable D6FS media. Never reuse DIRTY
# media from a previous breakpoint. Legacy geometry remains a separate case.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
work=${DAIMOS_KINIT_OVERLAP_WORK_V20261210_5:-$(mktemp -d "$TMPDIR/kinit-overlap-test-v20261210_5.XXXXXX")}
mkdir -p "$work"
passed=0
trap 'if test "$passed" = 1; then echo "Evidence: $work"; else echo "Failed-test evidence: $work" >&2; fi' EXIT
init="$work/fresh-init/userland/init.dxr"
make -s -C "$DAIMOS_REPO/userland" BUILD_ROOT="$work/fresh-init" \
    PDP10_PREFIX="$PDP10_PREFIX" COMPILER=gcc "$init" > "$work/init-build.log" 2>&1
for mode in watermark legacy; do
    case "$mode" in
        watermark) overlap=1; mark=1; core=0100000; kw=32; base=016000; header=000000016000 ;;
        legacy) overlap=0; mark=0; core=0200000; kw=64; base=030000; header=000000000000 ;;
    esac
    b="$work/$mode"
    mkdir -p "$b"
    make -s -C "$DAIMOS_REPO/system/boot/pdp6" BUILD="$b" \
        PDP10_PREFIX="$PDP10_PREFIX" DAIMOS_MACHINE=pdp6 COMPILER=gcc \
        BOOT_PROFILE=lowmem ROOT=disk BOOT=dsk \
        KINIT_OVERLAP_BOOT_V20261210_5="$overlap" KINIT_STACK_WATERMARK="$mark" \
        BOOT_CORE_WORDS="$core" KINIT_STACK_RESERVE_WORDS=0400 \
        "$b/kinit.lowmem.words" "$b/stage1-dsk.pt" > "$work/$mode-build.log" 2>&1
    sym() { awk -v sym="$1" '$1 == sym {print $2; exit}' "$b/kinit.map"; }
    image=$(sym __kinit_image_start)
    end=$(sym __kinit_image_end)
    proc=$(sym proc_boot_init)
    user=$(sym vm_enter_initial_user)
    test "$((0$image))" = "$((base))"
    test "$((0$end + 0400))" -le "$((core))"
    test "$(sed -n '3p' "$b/kinit.lowmem.words")" = "$header"
    if test "$overlap" = 1; then
        test "$((0$(sym __kcore_load_begin)))" -lt "$((0$(sym __kcore_low_end)))"
    fi
    disk=$(mktemp -d "$b/clean-disk-v20261210_5.XXXXXX")
    mkdsk -n 4 -m clean -p "$b/kinit.lowmem.words" -o "$disk" \
        --d6fs-layout --logstore-blocks 0400 --badmap-blocks 0 \
        --swap-tail-blocks 0400 --spare-blocks 0 \
        --member-sectors 0130000,0130000,0130000,0130000 > "$b/disk.log" 2>&1
    mkd6fs -n 4 -d "$disk" -D /SYSTEM:0555 \
        -f "/SYSTEM/INIT:$init:555:dxr" >> "$b/disk.log" 2>&1
    logstore -n 4 -d "$disk" --init >> "$b/disk.log" 2>&1
    cat > "$b/test-v20261210_5.ini" <<SIMH
set cpu ${kw}k
deposit SW 1
set pclk enabled
set pclk REALTIME
set ptr enabled
set dsk enabled
set dp enabled
set dct enabled
set dr enabled
set dcs enabled
set dcs lines=8
set ge enabled
set ge ascii
set dpy HEADLESS
set dpy enabled
deposit 020 710600000060
deposit 021 710740000010
deposit 022 254000000021
deposit 023 710440000026
deposit 024 710740000010
deposit 025 254000000024
deposit 026 000000000000
deposit 027 254000000021
attach -q ptr $b/stage1-dsk.pt
deposit ptr time 1
attach -q dsk0 $disk/dsk0.dsk
attach -q dsk1 $disk/dsk1.dsk
attach -q dsk2 $disk/dsk2.dsk
attach -q dsk3 $disk/dsk3.dsk
break $proc
go 020
nobreak $proc
break $user
continue
SIMH
    if test "$mark" = 1; then
        water=$(sym kinit_stack_highwater)
        printf 'examine %s\n' "$water" >> "$b/test-v20261210_5.ini"
    fi
    cat >> "$b/test-v20261210_5.ini" <<SIMH
nobreak $user
expect "INIT V1" echo INIT-banner-v20261210_5
continue
exit
SIMH
    TERM=dumb timeout -k 2s 40s "$PDP10_PREFIX/bin/pdp6" "$b/test-v20261210_5.ini" > "$b/test-v20261210_5.log" 2>&1 || { tail -60 "$b/test-v20261210_5.log" >&2; exit 1; }
    log="$b/test-v20261210_5.log"
    grep -Eq "^MEM[[:space:]]+${kw} K" "$log"
    grep -Fq "Breakpoint, PC: $proc " "$log"
    grep -Fq "Breakpoint, PC: $user " "$log"
    grep -Eq '^D6FS[[:space:]]+LOADED' "$log"
    grep -Fq 'INIT V1' "$log"
    if grep -Eq 'Unknown command|Invalid argument' "$log"; then cat "$log" >&2; exit 1; fi
    if test "$mark" = 1; then
        used=$(awk -v addr="$water" 'BEGIN {sub(/^0+/, "", addr)} {a=$1; sub(/^0+/, "", a); if (a == addr ":") {print $2; exit}}' "$log")
        case "$used" in ''|*[!0-7]*) echo 'missing stack watermark' >&2; exit 1 ;; esac
        test "$((0$used))" -gt 0
        test "$((0$used))" -lt "$((0400))"
        printf 'KINIT stack high-water: %s octal (%d words)\n' "$used" "$((0$used))"
    fi
    printf '%s: %sK real Stage1, D6FS, kernel handoff and INIT V1 PASS; image end %s\n' "$mode" "$kw" "$end"
done
passed=1
