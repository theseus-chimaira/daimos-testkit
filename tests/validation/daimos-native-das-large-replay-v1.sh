#!/bin/sh
# Reproduce a large native assembly using its exact packed ASCII7 input.
# No assembler modifications or host substitution in the guest.
set -eu
: "${DAIMOS_REPO:?}"
: "${PDP10_PREFIX:?}"
: "${DAS_REPLAY_A7:?packed 36-bit words in little-endian 64-bit slots}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
repo=$(CDPATH= cd -- "$(dirname "$0")/../.." && pwd -P)
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/daimos-native-das-large-replay-v1.XXXXXX")
trap 'printf "Artifacts retained: %s\n" "$work"' EXIT
cp "$DAS_REPLAY_A7" "$work/input.words"
sha256sum "$work/input.words" > "$work/input.sha256"
git -C "$DAIMOS_REPO" diff > "$work/daimos.diff"
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror \
    -o "$work/pty" "$repo/tools/pty-run-v1.c"
make -C "$DAIMOS_REPO/system/boot/pdp6" image \
    BUILD="$work/boot" BOOT_PROFILE=full ROOT=disk \
    BOOT_CORE_WORDS=01000000 SIMH_CPU_KWORDS=256 \
    KCC_BOOT_BUILD="${KCC_BOOT_BUILD:-$PDP10_PREFIX/lib/kcc/bootstrap}" \
    D6FS_EXTRA_ARGS="-f /CONFIG/CCPP.S:$work/input.words:644:binwords" \
    > "$work/build.log" 2>&1 || { tail -60 "$work/build.log"; exit 1; }
sh "$repo/tests/lib/daimos-simh-headless.sh" "$work/boot/boot.ini" \
    "$work/boot/headless-v1.ini" "${DCS_PORT:-33001}" "${GE_PORT:-47001}"
cat > "$work/probes" <<'PROBES'
probe assemble-large-v1
command DAS -A -F -C -O /CONFIG/CCPP.DOBJ /CONFIG/CCPP.S; ECHO STATUS:$?
line ^STATUS:0$
timeout 7200
end
PROBES
"$repo/tools/daimos-simh-harness-v4.sh" \
    --daimos-repo "$DAIMOS_REPO" --dofile "$work/boot/headless-v1.ini" \
    --pty-run "$work/pty" --login ROOT --boot-timeout 120 \
    --probes "$work/probes" --work-dir "$work/run" \
    --markdown-report "$work/report.md"
