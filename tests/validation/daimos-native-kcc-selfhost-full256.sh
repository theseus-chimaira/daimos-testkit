#!/bin/sh
# Rebuild the native KCC on a fresh full 256K PDP-6 disk/drum guest.
# Build twice, installing and verifying generation 1 before generation 2.
# No host compiler is used for the MAKE NATIVE recipes inside the guest.
set -eu
: "${DAIMOS_REPO:?}"
: "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
repo=$(CDPATH= cd -- "$(dirname "$0")/../.." && pwd -P)
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/daimos-native-kcc-selfhost-full256.XXXXXX")
echo "Evidence: $work"
DCS_PORT=${DCS_PORT:-32983}
GE_PORT=${GE_PORT:-46983}
trap 'printf "Artifacts retained: %s\n" "$work"' EXIT
timeout=${KCC_SELFHOST_TIMEOUT:-43200}
case "$timeout" in ''|*[!0-9]*) exit 2;; esac
[ "$timeout" -gt 0 ]
bootstrap=${KCC_BOOT_BUILD:-$PDP10_PREFIX/lib/kcc/bootstrap}
git -C "$DAIMOS_REPO" rev-parse HEAD > "$work/daimos.rev"
git -C "$DAIMOS_REPO" diff > "$work/daimos.diff"
git -C "${DAS_REPO:-$HOME/git/das}" diff > "$work/das.diff"
git -C "${KCC_REPO:-$HOME/git/kcc}" rev-parse HEAD > "$work/kcc.rev"
git -C "${KCC_REPO:-$HOME/git/kcc}" diff > "$work/kcc.diff"
sha256sum "$bootstrap"/*.dxr > "$work/bootstrap.sha256"
for tool in pty-run tcp-run; do
    "${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror \
        -o "$work/$tool" "$repo/tools/$tool.c"
done
# Build only the formatter and its sibling checker: the requested reserve
# must work even when the installed mkd6fs predates this option.
make -C "$DAIMOS_REPO/tools/host" BUILD_ROOT="$work/host" \
    "$work/host/tools/host/mkd6fs" "$work/host/tools/host/d6fsck" \
    > "$work/formatter.log" 2>&1 || { tail -30 "$work/formatter.log"; exit 1; }
make -C "$DAIMOS_REPO/system/boot/pdp6" image \
    BUILD="$work/boot" BUILD_ROOT="$work/system" BOOT_PROFILE=full ROOT=disk \
    BOOT_CORE_WORDS=01000000 SIMH_CPU_KWORDS=256 PROC_STACK_WATERMARK=1 \
    MKD6FS="$work/host/tools/host/mkd6fs" D6FS_EXTRA_ARGS="--free-fcbs 2048" \
    KCC_BOOT_BUILD="$bootstrap" \
    KCC_REPO="${KCC_REPO:-$HOME/git/kcc}" \
    DAS_REPO="${DAS_REPO:-$HOME/git/das}" \
    DAIMOS_TOOLS_REPO="${DAIMOS_TOOLS_REPO:-$HOME/git/daimos-tools}" \
    > "$work/build.log" 2>&1 || { tail -60 "$work/build.log"; exit 1; }
sh "$repo/tests/lib/daimos-simh-headless.sh" "$work/boot/boot.ini" \
    "$work/boot/headless.ini" "$DCS_PORT" "$GE_PORT"
grep -q '^set cpu 256k$' "$work/boot/headless.ini"
for i in 0 1 2 3; do
    grep -q "^attach -q dsk$i " "$work/boot/headless.ini"
    grep -q "^attach -q dr$i " "$work/boot/headless.ini"
done
cat > "$work/probes" <<EOF
probe native-selfhost
command MAKE -C /OPTION/SOURCE/KCC NATIVE; ECHO STATUS:\$?
line ^STATUS:0$
not_contains RECIPE FAILED
not_contains DON'T KNOW HOW TO MAKE
not_contains Internal error
timeout $timeout
end
probe native-phase-artifacts
command LS /OPTION/SOURCE/KCC/BUILD
line ^F KCC\\.DXR$
line ^F KCPP\\.DXR$
line ^F KPARSE\\.DXR$
line ^F KGEN\\.DXR$
line ^F KOPT\\.DXR$
timeout 60
end
EOF
sh "$repo/tests/validation/daimos-native-kcc-generation2-probes.sh" \
    "$work/probes" "$timeout"
# Use the actual staged guest makefile, not a possibly changed checkout.
s6text --decode "$work/boot/kcc-source/DAIMOS.MK" "$work/daimos-staged.mk"
python3 "$repo/tests/validation/daimos-native-kcc-assembly-probes.py" \
    "$work/daimos-staged.mk" "$work/probes" \
    > "$work/assembly-inventory.log"
python3 "$repo/tests/validation/daimos-native-kcc-probe-limits.py" "$DAIMOS_REPO" "$work/probes"
"$repo/tools/daimos-simh-harness.sh" \
    --daimos-repo "$DAIMOS_REPO" --dofile "$work/boot/headless.ini" \
    --pty-run "$work/pty-run" --tcp-run "$work/tcp-run" \
    --dcs-port "$DCS_PORT" --login ROOT --boot-timeout 120 \
    --probes "$work/probes" --work-dir "$work/run" \
    --markdown-report "$work/report.md"
grep -Eq '^MEM[[:space:]]+256 K' "$work/run/simh.log"
grep -Eq '^DSK270[[:space:]]+OK' "$work/run/simh.log"
grep -Eq '^DRM236[[:space:]]+OK' "$work/run/simh.log"
echo 'daimos-native-kcc-selfhost-full256: PASS'
