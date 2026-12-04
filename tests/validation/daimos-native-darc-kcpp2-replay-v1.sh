#!/bin/sh
# Replay exact native compiler objects and compare archive against host reference.
set -eu
: "${DAIMOS_REPO:?}"
: "${PDP10_PREFIX:?}"
: "${DARC_FIXTURES_V1:?directory containing recovered objects and host archive}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
repo=$(CDPATH= cd -- "$(dirname "$0")/../.." && pwd -P)
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/daimos-native-darc-kcpp2-replay-v1.XXXXXX")
trap 'printf "Artifacts retained: %s\n" "$work"' EXIT
mkdir "$work/fixtures"
args=
for f in CCOUT-CPP.DOBJ CCPP.DOBJ CCPPOUT.DOBJ CCSYM-CPP.DOBJ; do
    cp "$DARC_FIXTURES_V1/$f.words" "$work/fixtures/$f"
    args="$args -f /CONFIG/$f:$work/fixtures/$f:644:binwords"
done
cp "$DARC_FIXTURES_V1/KCPP2-host-v1.darc" "$work/fixtures/REF.DARC"
args="$args -f /CONFIG/REF.DARC:$work/fixtures/REF.DARC:644:binwords"
sha256sum "$work/fixtures/"* > "$work/fixtures.sha256"
git -C "$DAIMOS_REPO" diff > "$work/daimos.diff"
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror -o "$work/pty" "$repo/tools/pty-run-v1.c"
make -C "$DAIMOS_REPO/system/boot/pdp6" image \
    BUILD="$work/boot" BOOT_PROFILE=full ROOT=disk \
    BOOT_CORE_WORDS=01000000 SIMH_CPU_KWORDS=256 \
    KCC_BOOT_BUILD="${KCC_BOOT_BUILD:-$PDP10_PREFIX/lib/kcc/bootstrap}" \
    D6FS_EXTRA_ARGS="$args" > "$work/build.log" 2>&1 || { tail -60 "$work/build.log"; exit 1; }
sh "$repo/tests/lib/daimos-simh-headless.sh" "$work/boot/boot.ini" "$work/boot/headless-v1.ini" "${DCS_PORT:-33125}" "${GE_PORT:-47125}"
cat > "$work/probes" <<'PROBES'
probe native-archive-v1
command CD /CONFIG AND DARC -O KCPP2.DARC CCOUT-CPP.DOBJ CCPP.DOBJ CCPPOUT.DOBJ CCSYM-CPP.DOBJ; ECHO STATUS:$?
line ^STATUS:0$
timeout 7200
end
probe native-archive-identity-v1
command CD /CONFIG AND CMP REF.DARC KCPP2.DARC; ECHO STATUS:$?
line ^STATUS:0$
timeout 600
end
PROBES
"$repo/tools/daimos-simh-harness-v4.sh" --daimos-repo "$DAIMOS_REPO" \
    --dofile "$work/boot/headless-v1.ini" --pty-run "$work/pty" --login ROOT \
    --boot-timeout 120 --probes "$work/probes" --work-dir "$work/run" \
    --markdown-report "$work/report.md"
