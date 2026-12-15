#!/bin/sh
# Validate the generation-2 transition on a separate guest. Seed BUILD with
# known bootstrap DXRs, not compiler output; this tests the gate, not KCC.
set -eu
: "${DAIMOS_REPO:?}"
: "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
repo=$(CDPATH= cd -- "$(dirname "$0")/../.." && pwd -P)
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/daimos-native-kcc-generation2-gate.XXXXXX")
trap 'printf "Artifacts retained: %s\n" "$work"' EXIT
echo "Evidence: $work"
DCS_PORT=${DCS_PORT:-32987}
GE_PORT=${GE_PORT:-46987}
bootstrap=${KCC_BOOT_BUILD:-$PDP10_PREFIX/lib/kcc/bootstrap}
args='-D /OPTION/SOURCE/KCC/BUILD:0777'
for phase in KCC KCPP KPARSE KGEN KOPT; do
    args="$args -f /OPTION/SOURCE/KCC/BUILD/$phase.DXR:$bootstrap/$phase.dxr:555:dxr"
done
for tool in pty-run tcp-run; do
    "${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror \
        -o "$work/$tool" "$repo/tools/$tool.c"
done
make -C "$DAIMOS_REPO/system/boot/pdp6" image \
    BUILD="$work/boot" BUILD_ROOT="$work/system" BOOT_PROFILE=full ROOT=disk \
    BOOT_CORE_WORDS=01000000 SIMH_CPU_KWORDS=256 \
    KCC_BOOT_BUILD="$bootstrap" D6FS_EXTRA_ARGS="$args" \
    > "$work/build.log" 2>&1 || { tail -60 "$work/build.log"; exit 1; }
sh "$repo/tests/lib/daimos-simh-headless.sh" "$work/boot/boot.ini" \
    "$work/boot/headless-v1.ini" "$DCS_PORT" "$GE_PORT"
: > "$work/full-probes"
sh "$repo/tests/validation/daimos-native-kcc-generation2-probes.sh" \
    "$work/full-probes" 600
# Use the exact shared function definitions; exercise failure before success.
awk '/^probe native-generation2$/{exit} {print}' \
    "$work/full-probes" > "$work/probes"
cat >> "$work/probes" <<'PROBES'
probe generation2-gate-missing-phase
command CD /OPTION/SOURCE/KCC AND MV BUILD/KPARSE.DXR BUILD/KPARSE.SAVE AND OP=INSTALL AND G1PHASES; ECHO STATUS:$?
line ^STATUS:1$
timeout 600
end
probe generation2-gate-restore-phase
command MV BUILD/KPARSE.SAVE BUILD/KPARSE.DXR; ECHO STATUS:$?
line ^STATUS:0$
end
PROBES
# Execute the actual transition but dry-run MAKE; it must see a clean BUILD
# and the absolute compiler path, not accidentally reuse generation 1.
awk '/^probe native-generation2$/{emit=1} /^probe native-generation2-compare-/{exit} emit{print}' \
    "$work/full-probes" | sed 's/MAKE NATIVE NATIVE_KCC=/MAKE -N NATIVE NATIVE_KCC=/' >> "$work/probes"
cat >> "$work/probes" <<'PROBES'
probe generation2-gate-preserved-first
command LS BUILD-G1
line ^F KCC\.DXR$
line ^F KCPP\.DXR$
line ^F KPARSE\.DXR$
line ^F KGEN\.DXR$
line ^F KOPT\.DXR$
end
PROBES
python3 "$repo/tests/validation/daimos-native-kcc-probe-limits.py" "$DAIMOS_REPO" "$work/probes"
"$repo/tools/daimos-simh-harness.sh" \
    --daimos-repo "$DAIMOS_REPO" --dofile "$work/boot/headless-v1.ini" \
    --pty-run "$work/pty-run" --tcp-run "$work/tcp-run" \
    --dcs-port "$DCS_PORT" --login ROOT --boot-timeout 120 \
    --probes "$work/probes" --work-dir "$work/run" \
    --markdown-report "$work/report.md"
echo 'daimos-native-kcc-generation2-gate: PASS (transition only)'
