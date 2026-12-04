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
work=${KCC_SELFHOST_PREBOOT_V3:-}
if [ -z "$work" ]; then
    work=$(mktemp -d "$TMPDIR/daimos-native-kcc-selfhost-full256-v3.XXXXXX")
else
    test -f "$work/boot/kcore.dxr"
    test -f "$work/boot/headless-v1.ini"
    test ! -e "$work/run"
fi
trap 'printf "Artifacts retained: %s\n" "$work"' EXIT
timeout=${KCC_SELFHOST_TIMEOUT_V3:-43200}
case "$timeout" in ''|*[!0-9]*) exit 2;; esac
[ "$timeout" -gt 0 ]
if [ -z "${KCC_SELFHOST_PREBOOT_V3:-}" ]; then
bootstrap=${KCC_BOOT_BUILD:-$PDP10_PREFIX/lib/kcc/bootstrap}
git -C "$DAIMOS_REPO" rev-parse HEAD > "$work/daimos.rev"
git -C "$DAIMOS_REPO" diff > "$work/daimos.diff"
git -C "${DAS_REPO:-$HOME/git/das}" diff > "$work/das.diff"
git -C "${KCC_REPO:-$HOME/git/kcc}" rev-parse HEAD > "$work/kcc.rev"
git -C "${KCC_REPO:-$HOME/git/kcc}" diff > "$work/kcc.diff"
sha256sum "$bootstrap"/*.dxr > "$work/bootstrap.sha256"
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror \
    -o "$work/pty" "$repo/tools/pty-run-v1.c"
# Build only the formatter and its sibling checker: the requested reserve
# must work even when the installed mkd6fs predates this option.
make -C "$DAIMOS_REPO/tools/host" BUILD_ROOT="$work/host-v1" \
    "$work/host-v1/tools/host/mkd6fs" "$work/host-v1/tools/host/d6fsck" \
    > "$work/formatter-v1.log" 2>&1 || { tail -30 "$work/formatter-v1.log"; exit 1; }
make -C "$DAIMOS_REPO/system/boot/pdp6" image \
    BUILD="$work/boot" BOOT_PROFILE=full ROOT=disk \
    BOOT_CORE_WORDS=01000000 SIMH_CPU_KWORDS=256 PROC_STACK_WATERMARK=1 \
    MKD6FS="$work/host-v1/tools/host/mkd6fs" D6FS_EXTRA_ARGS="--free-fcbs 2048" \
    KCC_BOOT_BUILD="$bootstrap" \
    KCC_REPO="${KCC_REPO:-$HOME/git/kcc}" \
    DAS_REPO="${DAS_REPO:-$HOME/git/das}" \
    DAIMOS_TOOLS_REPO="${DAIMOS_TOOLS_REPO:-$HOME/git/daimos-tools}" \
    > "$work/build.log" 2>&1 || { tail -60 "$work/build.log"; exit 1; }
sh "$repo/tests/lib/daimos-simh-headless.sh" "$work/boot/boot.ini" \
    "$work/boot/headless-v1.ini" "${DCS_PORT:-32983}" "${GE_PORT:-46983}"
fi
grep -q '^set cpu 256k$' "$work/boot/headless-v1.ini"
for i in 0 1 2 3; do
    grep -q "^attach -q dsk$i " "$work/boot/headless-v1.ini"
    grep -q "^attach -q dr$i " "$work/boot/headless-v1.ini"
done
# Record new maximum written kernel-stack depths (only new maxima trap).
# The production scanner reaches MOVEM only when AC3 exceeds the old maximum.
map="$work/boot/kcore.map"
trace="$work/boot/stack-trace-v1.ini"
python3 - "$map" "$work/boot/headless-v1.ini" "$trace" "$work/boot/kcore.dxr" <<'TRACE'
import sys
from pathlib import Path
symbols = {}
for line in Path(sys.argv[1]).read_text().splitlines():
    fields = line.split()
    if len(fields) >= 2:
        try:
            symbols[fields[0]] = int(fields[1], 8)
        except ValueError:
            pass
# The linker exports the counter but not the local branch label. Locate
# the unique adjacent CAMLE/MOVEM pair in the linked DXR image instead.
import struct
sp = symbols['proc_stack_highwater']
words = [v[0] for v in struct.iter_unpack('<Q', Path(sys.argv[4]).read_bytes())]
size = words[1] >> 18
image = words[3:3+size]
assert len(image) == size
camle = (0o313 << 27) | (3 << 23) | sp
movem = (0o202 << 27) | (3 << 23) | sp
matches = [i for i in range(1, size) if image[i-1] == camle and image[i] == movem]
assert len(matches) == 1, 'unique watermark update instruction not found'
pc = matches[0] + 0o62  # KCORE_BASE in PDP-6 boot Makefile
print('Stack trace: PC=%06o counter=%06o' % (pc, sp))
ini = Path(sys.argv[2]).read_text()
assert '\ngo 020\n' in ini, 'boot start missing'
ini = ini.replace('\ngo 020\n',
    '\nbreak %o;examine 3;examine %o;go\ngo 020\n' % (pc, sp), 1)
Path(sys.argv[3]).write_text(ini)
TRACE
cat > "$work/probes" <<EOF
probe native-selfhost-v2
command MAKE -C /OPTION/SOURCE/KCC NATIVE; ECHO STATUS:\$?
line ^STATUS:0$
not_contains RECIPE FAILED
not_contains DON'T KNOW HOW TO MAKE
not_contains Internal error
timeout $timeout
end
probe native-phase-artifacts-v2
command LS /OPTION/SOURCE/KCC/BUILD
line ^F KCC\\.DXR$
line ^F KCPP\\.DXR$
line ^F KPARSE\\.DXR$
line ^F KGEN\\.DXR$
line ^F KOPT\\.DXR$
timeout 60
end
EOF
sh "$repo/tests/validation/daimos-native-kcc-generation2-probes-v1.sh" \
    "$work/probes" "$timeout"
# Use the actual staged guest makefile, not a possibly changed checkout.
s6text --decode "$work/boot/kcc-source-v2/DAIMOS.MK" "$work/daimos-staged-v1.mk"
python3 "$repo/tests/validation/daimos-native-kcc-assembly-probes-v1.py" \
    "$work/daimos-staged-v1.mk" "$work/probes" \
    > "$work/assembly-inventory.log"
"$repo/tools/daimos-simh-harness-v4.sh" \
    --daimos-repo "$DAIMOS_REPO" --dofile "$trace" \
    --pty-run "$work/pty" --login ROOT --boot-timeout 120 \
    --probes "$work/probes" --work-dir "$work/run" \
    --markdown-report "$work/report.md"
grep -Eq '^MEM[[:space:]]+256 K' "$work/run/simh.log"
grep -Eq '^DSK270[[:space:]]+OK' "$work/run/simh.log"
grep -Eq '^DRM236[[:space:]]+OK' "$work/run/simh.log"
echo 'daimos-native-kcc-selfhost-full256-v3: PASS'
