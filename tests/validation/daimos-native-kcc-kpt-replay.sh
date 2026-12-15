#!/bin/sh
# Replay an exact native KPT stream independently of KCPP. Retain the
# resulting KIR. Optionally replay through the EXEC continuation, or
# reproduce the complete original MAKE recipe on a separate guest.
set -eu
: "${DAIMOS_REPO:?}"
: "${PDP10_PREFIX:?}"
: "${KCC_BOOT_BUILD:?}"
: "${KCC_REPLAY_KPT:?native packed KPT words}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
repo=$(CDPATH= cd -- "$(dirname "$0")/../.." && pwd -P)
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/daimos-native-kcc-kpt-replay.XXXXXX")
echo "Evidence: $work"
trap 'printf "Artifacts retained: %s\n" "$work"' EXIT
cp "$KCC_REPLAY_KPT" "$work/input.words"
sha256sum "$work/input.words" "$KCC_BOOT_BUILD"/*.dxr > "$work/input.sha256"
DCS_PORT=${DCS_PORT:-32995}
GE_PORT=${GE_PORT:-46995}
for tool in pty-run tcp-run; do
    "${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror \
        -o "$work/$tool" "$repo/tools/$tool.c"
done
make -C "$DAIMOS_REPO/system/boot/pdp6" image \
    BUILD="$work/boot" BUILD_ROOT="$work/system" BOOT_PROFILE=full ROOT=disk \
    BOOT_CORE_WORDS=01000000 SIMH_CPU_KWORDS=256 \
    KCC_BOOT_BUILD="$KCC_BOOT_BUILD" \
    D6FS_EXTRA_ARGS="-f /CONFIG/CCPP.KPT:$work/input.words:644:binwords" \
    > "$work/build.log" 2>&1 || { tail -60 "$work/build.log"; exit 1; }
sh "$repo/tests/lib/daimos-simh-headless.sh" "$work/boot/boot.ini" \
    "$work/boot/headless.ini" "$DCS_PORT" "$GE_PORT"
cat > "$work/probes" <<'PROBES'
probe replay-parser
command /OPTION/BASE/LIBEXEC/KCC/KPARSE -T=PDP6 -M=GAS -PGNU99 -R=/CONFIG/CCPP.KIR /CONFIG/CCPP.KPT; ECHO STATUS:$?
line ^STATUS:0$
not_contains Internal error
timeout 3600
end
PROBES
if [ "${KCC_REPLAY_NORMAL_CHAIN:-0}" = 1 ]; then
    cat > "$work/probes" <<'PROBES'
probe replay-normal-chain
command MAKE -C /OPTION/SOURCE/KCC BUILD/CCPP.DOBJ; ECHO STATUS:$?
line ^STATUS:0$
not_contains Internal error
not_contains RECIPE FAILED
timeout 3600
end
PROBES
elif [ "${KCC_REPLAY_CHAIN_KPT:-0}" = 1 ]; then
    # The private KPT copy may be consumed by the ordinary continuation.
    # This selects the same manifest-close path as KCC -S, without
    # repeating preprocessing or changing compiler internals.
    cat > "$work/probes" <<'PROBES'
probe replay-kpt-chain
command /OPTION/BASE/LIBEXEC/KCC/KPARSE -T=PDP6 -M=GAS -PGNU99 -R=/CONFIG/CCPP.KIR -X=/CONFIG/CCPP.KP2 -Y=/CONFIG/CCPP.S /CONFIG/CCPP.KPT; ECHO STATUS:$?
line ^STATUS:0$
not_contains Internal error
timeout 3600
end
PROBES
fi
python3 "$repo/tests/validation/daimos-native-kcc-probe-limits.py" "$DAIMOS_REPO" "$work/probes"
"$repo/tools/daimos-simh-harness.sh" \
    --daimos-repo "$DAIMOS_REPO" --dofile "$work/boot/headless.ini" \
    --pty-run "$work/pty-run" --tcp-run "$work/tcp-run" \
    --dcs-port "$DCS_PORT" --login ROOT --boot-timeout 120 \
    --probes "$work/probes" --work-dir "$work/run" \
    --markdown-report "$work/report.md"
