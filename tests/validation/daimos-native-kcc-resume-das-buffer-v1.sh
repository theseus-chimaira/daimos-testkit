#!/bin/sh
# Recover the native self-build after the DAS2 literal/output alias fix.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${KCC_ORIGINAL_BUILD:?}" "${KCC_RESUME_RUNTIME:?}" "${KCC_RESUME_BOOT_V1:?}" "${KCC_ASSIGNMENT_CANDIDATE_V1:?}" "${KCC_RECOVERED_FIXTURES:?}" "${KCC_DOBJ_AUDIT_V1:?}" "${KCC_DAS_VERIFIED_REPLAY_V1:?}" "${KCPP_BOOT_REFERENCES_V1:?}" "${KCC_RESUME_DAS_V1:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
export DAIMOS_HARNESS_FAIL_FAST=1 KCC_RESUME_BOOT_V1 KCC_RESUME_DAS_V1
repo=$(CDPATH= cd -- "$(dirname "$0")/../.." && pwd -P)
work=$(mktemp -d "$TMPDIR/daimos-native-kcc-resume-das-buffer-v1.XXXXXX")
echo "$work"
trap 'echo "Evidence: $work"' EXIT
old=$KCC_DAS_VERIFIED_REPLAY_V1
grep -q '^PASS[[:space:]]actual-long-object-v1[[:space:]]' "$old/run/results.tsv"
grep -q '^PASS[[:space:]]actual-long-object-compare-v1[[:space:]]' "$old/run/results.tsv"
! grep -q '^FAIL' "$old/run/results.tsv"
python3 "$repo/tests/validation/daimos-native-kcc-resume-das-buffer-v1.py" "$KCC_RECOVERED_FIXTURES" "$KCC_DOBJ_AUDIT_V1" "$old/verified-v1" "$KCPP_BOOT_REFERENCES_V1" "$work" > "$work/recovery.log" 2>&1 || { tail -15 "$work/recovery.log"; exit 1; }
export KCC_DOBJ_REF_V1=$work/reference-v1
DCS_PORT=${DCS_PORT:-33193} GE_PORT=${GE_PORT:-47193} python3 "$repo/tests/validation/daimos-native-kcc-resume-assignment-v1.py" "$KCC_ORIGINAL_BUILD" "$work/fixtures" "$work" "$KCC_RESUME_RUNTIME" "$KCC_ASSIGNMENT_CANDIDATE_V1" > "$work/prepare.log" 2>&1 || { tail -12 "$work/prepare.log"; exit 1; }
sh "$repo/tests/validation/daimos-native-kcc-generation2-probes-v1.sh" "$work/probes" 43200
s6text --decode "$KCC_ASSIGNMENT_CANDIDATE_V1/staged-v1/DAIMOS.MK" "$work/daimos-staged-v1.mk"
python3 "$repo/tests/validation/daimos-native-kcc-assembly-probes-v1.py" "$work/daimos-staged-v1.mk" "$work/probes"
python3 "$repo/tests/validation/daimos-native-kcc-probe-limits-v1.py" "$DAIMOS_REPO" "$work/probes"
sh "$repo/tools/daimos-simh-harness-v4.sh" --daimos-repo "$DAIMOS_REPO" --dofile "$work/boot/resume-assignment-v1.ini" --pty-run "$KCC_ORIGINAL_BUILD/pty" --login ROOT --boot-timeout 120 --probes "$work/probes" --work-dir "$work/run" --markdown-report "$work/report.md"
