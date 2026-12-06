#!/bin/sh
# Boot a private guest, install the probe and its word-file bundle only.
set -eu
: "${DAIMOS_REPO:?}"
: "${DAS_ROOT:?}"
: "${PDP10_PREFIX:?}"
: "${WORK:?build-v1.sh evidence directory}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
root="$WORK/guest-v1"
mkdir "$root"
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -o "$root/pty" \
    "$here/../../../tools/pty-run-v1.c"
cat >"$root/probes.txt" <<'PROBES'
probe das-overlay-v1
command /CONFIG/DOVLTEST; ECHO STATUS:$?
contains DAS CHILD OVERLAY V1 PASS
contains STATUS:0
end
PROBES
make -C "$DAIMOS_REPO/system/boot/pdp6" image \
    BUILD="$root/build" PDP10_PREFIX="$PDP10_PREFIX" DAS_REPO="$DAS_ROOT" \
    DAIMOS_TOOLS_REPO="${DAIMOS_TOOLS_REPO:-$DAIMOS_REPO/../daimos-tools}" \
    KCC_REPO="${KCC_REPO:-$DAIMOS_REPO/../kcc}" SIMH_CPU_KWORDS=256 \
    SIMH_DCS0_PORT="$((23000+$$%7000))" SIMH_GE0_PORT="$((43000+$$%7000))" \
    D6FS_EXTRA_ARGS="-f /CONFIG/DOVLTEST:$WORK/resident-v1.dxr:555:dxr -f /CONFIG/DOVL01:$WORK/bundle-v1/DOVL01:444:binwords" \
    >"$root/build.log" 2>&1 || { tail -60 "$root/build.log"; exit 1; }
TERM=dumb SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy \
    "$here/../../../tools/daimos-simh-harness-v4.sh" \
    --daimos-repo "$DAIMOS_REPO" --dofile "$root/build/boot.ini" \
    --pty-run "$root/pty" --login ROOT --probes "$root/probes.txt" \
    --work-dir "$root/run" --markdown-report "$root/report.md"
