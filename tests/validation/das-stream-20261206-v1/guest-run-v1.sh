#!/bin/sh
# Full guest execution with independently generated word-for-word oracles.
set -eu
: "${DAIMOS_REPO:?}"
: "${DAS_ROOT:?}"
: "${PDP10_PREFIX:?}"
: "${WORK:?evidence parent directory}"
: "${EXPECTED_NATIVE:?directory containing the matching native pair}"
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
files="$extra_dir -f /CONFIG/CMPWORDS:$root/compare.dxr:555:dxr"
: >"$root/probes.txt"
set -- 'SIMPLE A DXR' 'MACROS S DXR' 'LITERALS A DOBJ' 'FORWARD S DOBJ' 'WORD36 S DOBJ'
if [ "${SCRATCH_ONLY:-0}" = 1 ]; then
    set -- 'SIMPLE A DXR'
fi
if [ "${EXTRA_SET_CASES:-0}" = 1 ]; then
    set -- "$@" 'SETMIX S DXR' 'SETTEXT S DXR'
fi
for spec do
    set -- $spec
    name=$1
    format=$2
    ext=$3
    opt=
    if [ "$ext" = DOBJ ]; then opt=-C; fi
    files="$files -f /CONFIG/$name.$format:$FIXTURES/$name.$format:444:binwords -f /CONFIG/$name.$ext:$FIXTURES/$name.$ext:444:binwords"
    cat >>"$root/probes.txt" <<PROBE
probe assemble-$name
command /OPTION/BASE/EXEC/DAS -$format $opt -O $output_dir/$name.$ext /CONFIG/$name.$format; ECHO STATUS:\$?
line ^STATUS:0$
end
probe compare-$name
command /CONFIG/CMPWORDS $output_dir/$name.$ext /CONFIG/$name.$ext; ECHO STATUS:\$?
line ^STATUS:0$
end
PROBE
done
if [ "${EXTRA_SCRATCH_CASES:-0}" = 1 ]; then
    [ "$output_dir" = /WORK ]
    sh "$here/../das-scratch-20261206-v1/guest-probes-v1.sh" | sed "s@/CONFIG/ASOVL@/OPTION/BASE/EXEC/DAS@g" >>"$root/probes.txt"
fi
cat >>"$root/probes.txt" <<'PROBES'
probe installed-bundle
command LS /OPTION/BASE/LIBEXEC/DAS; ECHO STATUS:$?
line ^STATUS:0$
contains DOVL01
not_contains DAS1
not_contains DAS2
end
probe public-command
command DAS -A -T /SCRATCH -O /WORK/PUBLIC.DXR /CONFIG/SIMPLE.A; ECHO STATUS:$?
line ^STATUS:0$
end
probe public-compare
command /CONFIG/CMPWORDS /WORK/PUBLIC.DXR /CONFIG/SIMPLE.DXR; ECHO STATUS:$?
line ^STATUS:0$
end
PROBES
files="$files -f /CONFIG/PACKMIX.A:$FIXTURES/PACKMIX.A:444:binwords -f /CONFIG/PACKI.A:$FIXTURES/PACKI.A:444:binwords -f /CONFIG/PACKMIX.DXR:$FIXTURES/PACKMIX.DXR:444:binwords -f /CONFIG/PACKMIX.DOBJ:$FIXTURES/PACKMIX.DOBJ:444:binwords"
cat >>"$root/probes.txt" <<'PROBES'
probe packed-dxr
command DAS -T /SCRATCH -A -O /WORK/PACKMIX.DXR /CONFIG/PACKMIX.A; ECHO STATUS:$?
line ^STATUS:0$
end
probe packed-dxr-compare
command /CONFIG/CMPWORDS /WORK/PACKMIX.DXR /CONFIG/PACKMIX.DXR; ECHO STATUS:$?
line ^STATUS:0$
end
probe packed-dobj
command DAS -T /SCRATCH -A -C -O /WORK/PACKMIX.DOBJ /CONFIG/PACKMIX.A; ECHO STATUS:$?
line ^STATUS:0$
end
probe packed-dobj-compare
command /CONFIG/CMPWORDS /WORK/PACKMIX.DOBJ /CONFIG/PACKMIX.DOBJ; ECHO STATUS:$?
line ^STATUS:0$
end
PROBES
BUNDLE_NAME=${BUNDLE_NAME:-DOVL01}
case "$BUNDLE_NAME" in DOVL01|DOVL02) ;; *) exit 2 ;; esac
if [ "$BUNDLE_NAME" = DOVL02 ]; then
    sed -i 's/contains DOVL01/contains DOVL02/' "$root/probes.txt"
fi
make -C "$DAIMOS_REPO/system/boot/pdp6" image \
    BUILD="$root/build" PDP10_PREFIX="$PDP10_PREFIX" DAS_REPO="$DAS_ROOT" \
    DAIMOS_TOOLS_REPO="${DAIMOS_TOOLS_REPO:-$HOME/git/daimos-tools}" \
    KCC_REPO="${KCC_REPO:-$HOME/git/kcc}" SIMH_CPU_KWORDS=256 \
    SIMH_DCS0_PORT="$((23000+$$%7000))" SIMH_GE0_PORT="$((43000+$$%7000))" \
    D6FS_EXTRA_ARGS="$files" >"$root/build.log" 2>&1 || { tail -60 "$root/build.log"; exit 1; }
cmp "$root/build/external/das/das.dxr" "$EXPECTED_NATIVE/das.dxr"
cmp "$root/build/external/das/$BUNDLE_NAME" "$EXPECTED_NATIVE/$BUNDLE_NAME"
test ! -e "$root/build/external/das/das1.dxr"
test ! -e "$root/build/external/das/das2.dxr"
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
    --timeout 120 --work-dir "$root/run" --markdown-report "$root/report.md"
