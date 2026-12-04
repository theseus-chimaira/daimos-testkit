#!/bin/sh
# Replay the exact completed native KIR without compiling its source again.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${KCC_RECOVERED_FIXTURES:?}" "${KCC_ORIGINAL_BUILD:?}" "${KCC_RESUME_RUNTIME:?}" "${KGEN_REPLAY_WORDS_V1:?}" "${KGEN_REPLAY_DXR_V2:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
export DAIMOS_HARNESS_FAIL_FAST=1
repo=$(CDPATH= cd -- "$(dirname "$0")/../.." && pwd -P)
work=$(mktemp -d "$TMPDIR/daimos-native-kgen-cceval-replay-v2.XXXXXX")
echo "$work"
trap 'printf "Artifacts retained: %s\n" "$work"' EXIT
sha256sum "$KGEN_REPLAY_WORDS_V1" > "$work/input.sha256"
DCS_PORT=${DCS_PORT:-33159} GE_PORT=${GE_PORT:-47159} \
    python3 "$repo/tests/validation/daimos-native-kcc-resume-media-v4.py" \
    "$KCC_ORIGINAL_BUILD" "$KCC_RECOVERED_FIXTURES" "$work" "$KCC_RESUME_RUNTIME" > "$work/prepare.log" 2>&1 || { tail -12 "$work/prepare.log"; exit 1; }
cat > "$work/probes" <<'PROBES'
probe native-kgen-cceval-v1
command /OPTION/BASE/LIBEXEC/KCC/KGEN -R=/CONFIG/CCEVAL-V1.KP2 /CONFIG/CCEVAL-V1.KIR; ECHO STATUS:$?
line ^STATUS:0$
not_contains Internal error
timeout 3600
end
probe native-kgen-cceval-stat-v1
command STAT /CONFIG/CCEVAL-V1.KP2; ECHO STATUS:$?
line ^STATUS:0$
end
PROBES
# Save final executive state and recent instructions on a simulator stop.
# No logical-PC breakpoint is needed; Ctrl-E terminates only this replay.
sed -e '/^go 020$/i set cpu history=8192' -e '/^exit$/i show cpu history=512' \
    "$work/boot/resume-build-v4.ini" > "$work/boot/kgen-replay-v2.ini"
sh "$repo/tools/daimos-simh-harness-v4.sh" --daimos-repo "$DAIMOS_REPO" --dofile "$work/boot/kgen-replay-v2.ini" --pty-run "$KCC_ORIGINAL_BUILD/pty" --login ROOT --boot-timeout 120 --probes "$work/probes" --work-dir "$work/run" --markdown-report "$work/report.md"
