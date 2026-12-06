#!/bin/sh
# Full guest execution with independently generated word-for-word oracles.
set -eu
: "${DAIMOS_REPO:?}"
: "${DAS_ROOT:?}"
: "${PDP10_PREFIX:?}"
: "${WORK:?evidence parent directory}"
: "${OVERLAY_EXE:?verified native overlay executable}"
: "${OVERLAY_BUNDLE:?matching DOVL02 word file}"
: "${FIXTURES:?independent reference inputs and outputs}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
root="$WORK/guest-v1"
output_dir=${DAS_GUEST_OUTPUT_DIR:-/TEMP}
case "$output_dir" in
    /TEMP) extra_dir= ;;
    /WORK) extra_dir="-D /WORK:0777" ;;
    *) echo "unsupported test output directory" >&2; exit 2 ;;
esac
mkdir "$root"
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -o "$root/pty" \
    "$here/../../../tools/pty-run-v1.c"
"$PDP10_PREFIX/bin/kcc" -Pgnu99 -O -x=pdp6 -m=gas \
    -I"$DAIMOS_REPO/system/kernel/boot" -I"$DAIMOS_REPO/system/kernel/core" \
    -I"$DAIMOS_REPO/system/kernel/drivers" -I"$DAIMOS_REPO/system/kernel/fs" \
    -I"$DAIMOS_REPO/system/kernel/mm" -I"$DAIMOS_REPO/system/kernel/modules" \
    -I"$DAIMOS_REPO/system/kernel/proc" -I"$DAIMOS_REPO/system/kernel/storage" \
    -I"$DAIMOS_REPO/userland/libc" -I"$PDP10_PREFIX/include" \
    -S "$here/../das-overlay-assembler-20261206-v1/compare-v1.c" -o "$root/compare.s"
for name in crt0 syscall syscall_helpers; do
    "$PDP10_PREFIX/bin/das" -F -C -O "$root/$name.dobj" "$DAIMOS_REPO/userland/libc/$name.s"
done
"$PDP10_PREFIX/bin/das" -F -C -O "$root/compare.dobj" "$root/compare.s"
"$PDP10_PREFIX/bin/dlink" --daimos-uuo-relax -b 020 -o "$root/compare.dxr" \
    "$root/crt0.dobj" "$root/syscall.dobj" "$root/syscall_helpers.dobj" "$root/compare.dobj"
# Build the two-child launcher with the native compiler and linker.
"$PDP10_PREFIX/bin/kcc" -Pgnu99 -O -x=pdp6 -m=gas \
    -I"$DAIMOS_REPO/system/kernel/boot" -I"$DAIMOS_REPO/system/kernel/core" \
    -I"$DAIMOS_REPO/system/kernel/drivers" -I"$DAIMOS_REPO/system/kernel/fs" \
    -I"$DAIMOS_REPO/system/kernel/mm" -I"$DAIMOS_REPO/system/kernel/proc" \
    -I"$DAIMOS_REPO/system/kernel/storage" -I"$DAIMOS_REPO/userland/libc" \
    -I"$PDP10_PREFIX/include" -S "$here/../das-acceptance-20261206-v1/parallel-v1.c" -o "$root/parallel.s"
"$PDP10_PREFIX/bin/das" -F -C -O "$root/parallel.dobj" "$root/parallel.s"
"$PDP10_PREFIX/bin/dlink" --daimos-uuo-relax -b 020 -o "$root/parallel.dxr" \
    "$root/crt0.dobj" "$root/syscall.dobj" "$root/syscall_helpers.dobj" "$root/parallel.dobj"
files="$extra_dir -f /CONFIG/ASOVL:$OVERLAY_EXE:555:dxr -f /CONFIG/CMPWORDS:$root/compare.dxr:555:dxr -f /CONFIG/PARALLEL:$root/parallel.dxr:555:dxr"
for f in "$FIXTURES/"*.A "$FIXTURES/RESUME.S" "$FIXTURES/RESUMI.S" "$FIXTURES/REPMULT.DXR" "$FIXTURES/RESUME.DXR" "$FIXTURES/DEPTH.DXR" "$FIXTURES/PARALLEL.DXR" "$FIXTURES/SIMPLE.DXR"; do
    files="$files -f /CONFIG/$(basename "$f"):$f:444:binwords"
done
for name in BADOP BADREF COND1 COND4 COND8 COND18 COND19 MAC1 MAC4 MAC8 MAC9 REP1 REP4 REP8 REP9 INC1 INC4 INC8 INC9 MIXED ITER8 REPMULT RESUME RESUM6; do
    files="$files -D /WORK/$name:0777"
done
python3 "$here/../das-acceptance-20261206-v1/probes-v2.py" >"$root/probes.txt"
make -C "$DAIMOS_REPO/system/boot/pdp6" image \
    BUILD="$root/build" PDP10_PREFIX="$PDP10_PREFIX" DAS_REPO="$DAS_ROOT" \
    DAIMOS_TOOLS_REPO="${DAIMOS_TOOLS_REPO:-$HOME/git/daimos-tools}" \
    KCC_REPO="${KCC_REPO:-$HOME/git/kcc}" SIMH_CPU_KWORDS=256 \
    SIMH_DCS0_PORT="$((23000+$$%7000))" SIMH_GE0_PORT="$((43000+$$%7000))" \
    D6FS_EXTRA_ARGS="$files" >"$root/build.log" 2>&1 || { tail -60 "$root/build.log"; exit 1; }
cmp "$root/build/external/das/das.dxr" "$OVERLAY_EXE"
cmp "$root/build/external/das/DOVL02" "$OVERLAY_BUNDLE"
boot="$root/build/boot.ini"
if [ "${TRACE_MM:-0}" = 1 ]; then
    boot="$root/boot-mm-v1.ini"
    python3 "$here/../das-overlay-physical-20261206-v1/trace-boot-v1.py" \
        --build "$root/build" --out "$boot"
fi
TERM=dumb SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy \
    "$here/../../../tools/daimos-simh-harness-v4.sh" \
    --daimos-repo "$DAIMOS_REPO" --dofile "$boot" \
    --pty-run "$root/pty" --login ROOT --probes "$root/probes.txt" \
    --timeout "${GUEST_TIMEOUT:-120}" --work-dir "$root/run" --markdown-report "$root/report.md"
