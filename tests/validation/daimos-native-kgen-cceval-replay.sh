#!/bin/sh
# Replay the exact completed native KIR without compiling its source again.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${KCC_RECOVERED_FIXTURES:?}" "${KCC_ORIGINAL_BUILD:?}" "${KCC_RESUME_RUNTIME:?}" "${KGEN_REPLAY_WORDS:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
export DAIMOS_HARNESS_FAIL_FAST=1
repo=$(CDPATH= cd -- "$(dirname "$0")/../.." && pwd -P)
work=$(mktemp -d "$TMPDIR/daimos-native-kgen-cceval-replay.XXXXXX")
echo "$work"
trap 'printf "Artifacts retained: %s\n" "$work"' EXIT
# Baseline uses the original generator; an explicit candidate replaces it.
if [ -n "${KGEN_REPLAY_DXR:-}" ]; then
    sha256sum "$KGEN_REPLAY_WORDS" "$KGEN_REPLAY_DXR" > "$work/input.sha256"
    DCS_PORT=${DCS_PORT:-33159}
    GE_PORT=${GE_PORT:-47159}
else
    sha256sum "$KGEN_REPLAY_WORDS" > "$work/input.sha256"
    DCS_PORT=${DCS_PORT:-33157}
    GE_PORT=${GE_PORT:-47157}
fi
export KGEN_REPLAY_WORDS KGEN_REPLAY_DXR DCS_PORT GE_PORT
python3 "$repo/tests/validation/daimos-native-kcc-resume-media.py" \
    "$KCC_ORIGINAL_BUILD" "$KCC_RECOVERED_FIXTURES" "$work" "$KCC_RESUME_RUNTIME" > "$work/prepare.log" 2>&1 || { tail -12 "$work/prepare.log"; exit 1; }
cat > "$work/probes" <<'PROBES'
probe native-kgen-cceval
command /OPTION/BASE/LIBEXEC/KCC/KGEN -R=/CONFIG/CCEVAL.KP2 /CONFIG/CCEVAL.KIR; ECHO STATUS:$?
line ^STATUS:0$
not_contains Internal error
timeout 3600
end
probe native-kgen-cceval-stat
command STAT /CONFIG/CCEVAL.KP2; ECHO STATUS:$?
line ^STATUS:0$
end
PROBES
# Save final executive state and recent instructions on a simulator stop.
# No logical-PC breakpoint is needed; Ctrl-E terminates only this replay.
sed -e '/^go 020$/i set cpu history=8192' -e '/^exit$/i show cpu history=512' \
    "$work/boot/resume-build.ini" > "$work/boot/kgen-replay.ini"
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror -o "$work/tcp-run" "$repo/tools/tcp-run.c"
sh "$repo/tools/daimos-simh-harness.sh" --daimos-repo "$DAIMOS_REPO" --dofile "$work/boot/kgen-replay.ini" --pty-run "$KCC_ORIGINAL_BUILD/pty" --tcp-run "$work/tcp-run" --dcs-port "$DCS_PORT" --login ROOT --boot-timeout 120 --probes "$work/probes" --work-dir "$work/run" --markdown-report "$work/report.md"
