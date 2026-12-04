#!/bin/sh
# Exact packed ASCII7 source and original/candidate DAS, with no rebuild.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${KCC_ORIGINAL_BUILD:?}" "${KCC_RESUME_RUNTIME:?}" "${KCC_RESUME_BOOT_V1:?}" "${KCC_ASSIGNMENT_CANDIDATE_V1:?}" "${KCC_RECOVERED_FIXTURES:?}" "${DAS_PATH_REPLAY_V1:?}" "${KCC_RESUME_DAS_V1:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
export DAIMOS_HARNESS_FAIL_FAST=1 KCC_RESUME_BOOT_V1 KCC_RESUME_DAS_V1 DAS_PATH_REPLAY_V1
repo=$(CDPATH= cd -- "$(dirname "$0")/../.." && pwd -P)
work=$(mktemp -d "$TMPDIR/daimos-das-private-path-replay-v1.XXXXXX")
echo "$work"
trap 'echo "Evidence: $work"' EXIT
DCS_PORT=${DCS_PORT:-33189} GE_PORT=${GE_PORT:-47189} python3 "$repo/tests/validation/daimos-native-kcc-resume-assignment-v1.py" "$KCC_ORIGINAL_BUILD" "$KCC_RECOVERED_FIXTURES" "$work" "$KCC_RESUME_RUNTIME" "$KCC_ASSIGNMENT_CANDIDATE_V1" > "$work/prepare.log" 2>&1 || { tail -12 "$work/prepare.log"; exit 1; }
cat > "$work/probes" <<'PROBES'
probe actual-long-object-v1
command DAS -A -F -C -O /CONFIG/CCKIRWRITE-PARSE.DOBJ /CONFIG/CCKIRWRITE-PARSE.S; ECHO STATUS:$?
line ^STATUS:0$
timeout 3600
end
probe actual-long-object-compare-v1
command CMP /CONFIG/CCKIRWRITE-PARSE.DOBJ /CONFIG/REFERENCE.DOBJ; ECHO STATUS:$?
line ^STATUS:0$
timeout 600
end
PROBES
sh "$repo/tools/daimos-simh-harness-v4.sh" --daimos-repo "$DAIMOS_REPO" --dofile "$work/boot/resume-assignment-v1.ini" --pty-run "$KCC_ORIGINAL_BUILD/pty" --login ROOT --boot-timeout 120 --probes "$work/probes" --work-dir "$work/run" --markdown-report "$work/report.md"
