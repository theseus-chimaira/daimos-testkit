#!/bin/sh
# Observe native KCC process exit without modifying compiler or kernel code.
set -eu
: "${DAIMOS_REPO:?}"
: "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
repo=$(CDPATH= cd -- "$(dirname "$0")/../.." && pwd -P)
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/daimos-native-kcc-ccpp-exit-trace-v1.XXXXXX")
trap 'printf "Artifacts retained: %s\n" "$work"' EXIT
bootstrap=${KCC_BOOT_BUILD:-$PDP10_PREFIX/lib/kcc/bootstrap}
sha256sum "$bootstrap"/*.dxr > "$work/bootstrap.sha256"
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror \
    -o "$work/pty" "$repo/tools/pty-run-v1.c"
make -C "$DAIMOS_REPO/system/boot/pdp6" image \
    BUILD="$work/boot" BOOT_PROFILE=full ROOT=disk \
    BOOT_CORE_WORDS=01000000 SIMH_CPU_KWORDS=256 \
    KCC_BOOT_BUILD="$bootstrap" \
    > "$work/build.log" 2>&1 || { tail -60 "$work/build.log"; exit 1; }
sh "$repo/tests/lib/daimos-simh-headless.sh" "$work/boot/boot.ini" \
    "$work/boot/headless-v1.ini" "${DCS_PORT:-32993}" "${GE_PORT:-46993}"
map="$work/boot/kcore.map"
symbol()
{
    awk -v sym="$1" '$1 == sym { print $2; found=1; exit }
         END { if (!found) exit 1 }' "$map"
}
slot=$(symbol proc_current_slot)
ptr=$(symbol proc_current_ptr)
usp=$(symbol mach_user_sp)
ret=$(symbol mach_syscall_save)
apr=$(symbol vm_pdp6_apr)
badword=$(symbol mach_invalid_uuo_word)
badpc=$(symbol mach_invalid_uuo_pc)
trace="$work/boot/exit-trace-v1.ini"
sed '/^go 020$/,$d' "$work/boot/headless-v1.ini" > "$trace"
for sym in proc_exit_current proc_fatal_close_current_v879; do
    pc=$(symbol "$sym")
    printf 'break %s;examine %s;examine 1;examine 17;examine %s;examine %s;examine %s;examine %s;examine %s;examine %s;examine %s;go\n' \
        "$pc" "$pc" "$slot" "$ptr" "$usp" "$ret" "$apr" "$badword" "$badpc" >> "$trace"
done
printf '%s\n' 'go 020' 'exit' >> "$trace"
cat > "$work/probes" <<'PROBES'
probe trace-cwd-v1
command CD /OPTION/SOURCE/KCC; ECHO STATUS:$?
line ^STATUS:0$
end
probe trace-kcpp-v1
command KCC -KPT -R=/CONFIG/TRACE-V1.KPT -X=PDP6 -PGNU99 -M=GAS -DHOST_DAIMOS=1 -DHOST_UNIX=0 -I/OPTION/SOURCE/KCC/SELF/INCLUDE -I/OPTION/SOURCE/KCC/ABI CCPP.C; ECHO STATUS:$?
line ^STATUS:0$
timeout 1800
end
probe trace-kpt-stat-v1
command STAT /CONFIG/TRACE-V1.KPT; ECHO STATUS:$?
line ^STATUS:0$
end
PROBES
"$repo/tools/daimos-simh-harness-v4.sh" \
    --daimos-repo "$DAIMOS_REPO" --dofile "$trace" \
    --pty-run "$work/pty" --login ROOT --boot-timeout 120 \
    --probes "$work/probes" --work-dir "$work/run" \
    --markdown-report "$work/report.md"
