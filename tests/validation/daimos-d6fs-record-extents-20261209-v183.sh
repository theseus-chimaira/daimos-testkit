#!/bin/sh
# Private fragmented-media fixture, actual guest append, exact offline readback.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${EDCORE_PREBUILT_BUILD:?}" "${EDCORE_DSH_OVERRIDE:?}" "${EDCORE_DSH_BUNDLE:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
root=$(CDPATH= cd -- "$base/../.." && pwd)
w=$(mktemp -d "$TMPDIR/d6fs-record-extents-v183.XXXXXXXX")
echo "Record extent evidence: $w"
for tool in fragment-record-v183 extract-path-v1; do
    "${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror -I"${PDP10_TOOLS_REPO:-$DAIMOS_REPO/../daimos-tools}" "$root/tools/d6fs-$tool.c" -o "$w/$tool"
done
. "$base/../lib/daimos-native-witness-v182.sh"
record_witness_init_v182 "$w" kcc
record_witness_link_v182 "$base/daimos-d6fs-record-extents-20261209-v183.c" extents-v183
python3 - "$w" <<'PY'
from pathlib import Path
import sys
p=Path(sys.argv[1])
(p/'seed.bin').write_bytes(b''.join((0o123456700000+i).to_bytes(8,'little') for i in range(892)))
(p/'blocker.bin').write_bytes((0o765432101234).to_bytes(8,'little'))
PY
old=$EDCORE_PREBUILT_BUILD
cp -a "$old/drum" "$w/drum"; cp -a "$old/media" "$w/media"
make -s -C "$DAIMOS_REPO/system/boot/pdp6" -f Makefile -f "$base/../lib/daimos-d6fs-repack-v183.mk" record-cut-repack-v182 \
 BUILD="$old" BOOT_PROFILE=full ROOT=disk COMPILER=kcc BOOT_CORE_WORDS=0300000 SIMH_CPU_KWORDS=96 DSH_PROFILE=minimal \
 DISK_DIR="$w/disk" SYSTEM_DSH_DXR="$EDCORE_DSH_OVERRIDE" \
 D6FS_EXTRA_ARGS="-f /SYSTEM/DSHOVL:$EDCORE_DSH_BUNDLE:444:binwords -f /CONFIG/REC183W:$w/extents-v183.dxr:555:dxr -f /CONFIG/REC183FULL:$w/seed.bin:666:binwords -f /CONFIG/REC183BLOCK:$w/blocker.bin:666:binwords" > "$w/pack.log" 2>&1
d6fsck -n 4 -d "$w/disk"
"$w/extract-path-v1" "$w/disk" /CONFIG/REC183FULL "$w/seed-before.bin" 2> "$w/seed-index.log"
"$w/extract-path-v1" "$w/disk" /CONFIG/REC183BLOCK "$w/blocker-before.bin" 2> "$w/blocker-index.log"
cmp "$w/seed.bin" "$w/seed-before.bin"; cmp "$w/blocker.bin" "$w/blocker-before.bin"
si=$(sed -n 's|^/CONFIG/REC183FULL: FCB \([0-9][0-9]*\), 892 words$|\1|p' "$w/seed-index.log")
bi=$(sed -n 's|^/CONFIG/REC183BLOCK: FCB \([0-9][0-9]*\), 1 words$|\1|p' "$w/blocker-index.log")
"$w/fragment-record-v183" --disposable-test-image "$w/disk" "$si" "$bi" > "$w/fragment.log"
cat "$w/fragment.log"
d6fsck -n 4 -d "$w/disk"
"$w/extract-path-v1" "$w/disk" /CONFIG/REC183FULL "$w/seed-fragmented.bin"
cmp "$w/seed.bin" "$w/seed-fragmented.bin"
dcs=${RECORD_EXTENT_DCS_PORT:-32971}; ge=${RECORD_EXTENT_GE_PORT:-46971}
sh "$base/../lib/daimos-simh-headless.sh" "$old/boot.ini" "$w/headless.ini" "$dcs" "$ge"
sed -e "s|$old/disk/|$w/disk/|g" -e "s|$old/drum/|$w/drum/|g" -e "s|$old/media/|$w/media/|g" -e "s|$old/boot.simh.log|$w/boot.simh.log|g" "$w/headless.ini" > "$w/boot.ini"
cat > "$w/probes" <<'PROBES'
probe seven-extents
command /CONFIG/REC183W
line ^RECORD EXTENTS PASS$
end
probe orderly-halt
command HALT
terminal eof
end
PROBES
for relay in pty tcp; do
    "${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror "$root/tools/$relay-run-v1.c" -o "$w/$relay"
done
sh "$root/tools/daimos-simh-harness.sh" --daimos-repo "$DAIMOS_REPO" --dofile "$w/boot.ini" --pty-run "$w/pty" --tcp-run "$w/tcp" --dcs-port "$dcs" --login ROOT --probes "$w/probes" --work-dir "$w/run" --markdown-report "$w/report.md" --boot-timeout 120 --timeout 40
d6fsck -n 4 -d "$w/disk"
"$w/extract-path-v1" "$w/disk" /CONFIG/REC183FULL "$w/after.bin"
"$w/fragment-record-v183" --verify-final "$w/disk" "$si" "$bi"
python3 - "$w" <<'PY'
from pathlib import Path
import sys
p=Path(sys.argv[1])
assert (p/'after.bin').read_bytes()==(p/'seed.bin').read_bytes()+b''.join((0o234567000000+i).to_bytes(8,'little') for i in range(35))
print('Host final 927 words exact')
PY
