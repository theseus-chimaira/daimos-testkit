#!/bin/sh
# Real PDP-6 native I/O and shared OVLPACK core, exact host reference.
set -eu
case "${1:-}" in
    '') host_only=no ;;
    --host-only) host_only=yes ;;
    *) echo "usage: $0 [--host-only]" >&2; exit 2 ;;
esac
: "$DAIMOS_REPO"
: "$PDP10_PREFIX"
TMPDIR=$(printenv TMPDIR || :)
test -n "$TMPDIR" || TMPDIR="$HOME/tmp"
DAIMOS_TOOLS_REPO=$(printenv DAIMOS_TOOLS_REPO || :)
test -n "$DAIMOS_TOOLS_REPO" || DAIMOS_TOOLS_REPO="$HOME/git/daimos-tools"
DCS_PORT=$(printenv DCS_PORT || :)
test -n "$DCS_PORT" || DCS_PORT=32957
GE_PORT=$(printenv GE_PORT || :)
test -n "$GE_PORT" || GE_PORT=46957
export TMPDIR PATH="$PDP10_PREFIX/bin:$PATH"
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
testkit=$(CDPATH= cd -- "$here/../../.." && pwd)
w=$(mktemp -d "$TMPDIR/ovlpack-native-core.XXXXXX")
echo "Evidence: $w"
p="$PDP10_PREFIX/bin"
tools="$DAIMOS_TOOLS_REPO"
cc -std=c99 -O2 -Wall -Wextra -Werror -o "$w/ovlpack" \
    "$tools/ovlpack.c" "$tools/ovlpack-core.c" "$tools/ovlhash.c" "$tools/dobj.c"
for n in resident first second; do
    "$p/das" -C -O "$w/$n.dobj" "$here/$n.s"
done
"$w/ovlpack" --placeholder "$w/placeholder.s" --count 2
"$p/das" -C -O "$w/placeholder.dobj" "$w/placeholder.s"
"$p/dlink" -b 020 -o "$w/pre.dxr" -M "$w/pre.map" "$w/resident.dobj" "$w/placeholder.dobj"
"$w/ovlpack" --capacity 256 --live-tail 0:32 --stream-order 1,0 \
    --resident-map "$w/pre.map" --resident-image "$w/pre.dxr" \
    --dlink "$p/dlink" --out "$w/reference" "$w/first.dobj" "$w/second.dobj"
"$p/das" -C -O "$w/manifest.dobj" "$w/reference/manifest.s"
"$p/dlink" -b 020 -o "$w/final.dxr" -M "$w/final.map" "$w/resident.dobj" "$w/manifest.dobj"
"$w/ovlpack" --live-tail 0:32 --stream-order 1,0 --verify-bundle "$w/reference/DOVL" \
    --resident-map "$w/pre.map" --resident-image "$w/pre.dxr" \
    --final-map "$w/final.map" --final-image "$w/final.dxr"
if [ "$host_only" = yes ]; then
    echo 'PASS: hosted OVLPACK bundle construction and relink verification'
    exit 0
fi
python3 - "$w" <<'PY'
from pathlib import Path
import struct
import sys
w = Path(sys.argv[1])
raw = (w/'pre.map').read_bytes()
symbols = dict(line.split() for line in raw.decode('ascii').splitlines())
(w/'layout.h').write_text('#define TEST_MARK 0%sUL\n#define TEST_BASE 0%sUL\n' %
    (symbols['overlay_manifest'], symbols['overlay_window']))
(w/'mapseed').write_bytes(b''.join(struct.pack('<Q', b) for b in raw))
raw = bytearray((w/'reference/DOVL').read_bytes())
raw[-8] ^= 1
(w/'bad.dovl').write_bytes(raw)
PY
make -s -j2 -C "$tools" native-ovlpack-core PDP10_PREFIX="$PDP10_PREFIX" \
    DAIMOS_REPO="$DAIMOS_REPO" NATIVE_BUILD_DIR="$w/native" > "$w/core-build.log" 2>&1
inc="-I$DAIMOS_REPO/userland/libc -I$DAIMOS_REPO/userland/toolchain -I$tools -I$w -I$PDP10_PREFIX/include"
for dir in "$DAIMOS_REPO"/system/kernel/*; do
    test ! -d "$dir" || inc="$inc -I$dir"
done
for name in test dobj u; do
    case "$name" in
      test) source="$here/test.c";;
      dobj) source="$DAIMOS_REPO/userland/toolchain/dobj.c";;
      u) source="$DAIMOS_REPO/userland/libc/u.c";;
    esac
    "$p/kcc" -Pgnu99 -O -x=pdp6 -m=gas -DOVLPACK_NATIVE $inc \
        -S "$source" -o "$w/$name.s"
    "$p/das" -F -C -O "$w/$name.dobj" "$w/$name.s"
done
for name in crt0 syscall syscall_helpers; do
    "$p/das" -F -C -O "$w/$name.dobj" "$DAIMOS_REPO/userland/libc/$name.s"
done
"$p/dlink" --daimos-uuo-relax -b 020 -o "$w/test.dxr" -M "$w/test.map" \
    "$w/crt0.dobj" "$w/syscall.dobj" "$w/syscall_helpers.dobj" \
    "$w/test.dobj" "$w/native/ovlpack-core.dobj" "$w/native/ovlpack_io.dobj" \
    "$w/native/ovlhash.dobj" "$w/dobj.dobj" "$w/u.dobj"
"$p/dxrcheck" "$w/test.dxr"
build="$w/build"
make -s -j2 -C "$DAIMOS_REPO/system/boot/pdp6" image \
    BUILD="$build" BUILD_ROOT="$w/system" BOOT_PROFILE=full ROOT=disk \
    COMPILER=gcc BOOT_CORE_WORDS=01000000 SIMH_CPU_KWORDS=256 \
    "PDP10_OVLPACK=$w/ovlpack" \
    "D6FS_EXTRA_ARGS=-f /CONFIG/CORE:$w/test.dxr:555:dxr -f /CONFIG/PRE.DXR:$w/pre.dxr:444:binwords -f /CONFIG/FINAL.DXR:$w/final.dxr:444:binwords -f /CONFIG/FIRST.DXR:$w/reference/overlay-0.dxr:444:binwords -f /CONFIG/SECOND.DXR:$w/reference/overlay-1.dxr:444:binwords -f /CONFIG/MAPSEED:$w/mapseed:444:binwords -f /CONFIG/BAD.DOVL:$w/bad.dovl:444:binwords" \
    > "$w/build.log" 2>&1 || { tail -40 "$w/build.log"; exit 1; }
"$p/d6fsck" -n 4 -d "$build/disk" > "$w/preflight.log"
"$testkit/tests/lib/daimos-simh-headless.sh" "$build/boot.ini" "$w/boot.ini" "$DCS_PORT" "$GE_PORT"
for tool in pty-run tcp-run; do
    cc -std=c99 -O2 -Wall -Wextra -Werror -o "$w/$tool" "$testkit/tools/$tool.c"
done
cat > "$w/probes" <<'PROBES'
probe ovlpack-native-core
command /CONFIG/CORE; ECHO RC:$?
contains OVLPACK CORE PASS
contains RC:0
not_contains UUO
timeout 180
end
probe orderly-halt
command HALT
terminal eof
end
PROBES
"$testkit/tools/daimos-simh-harness.sh" \
    --daimos-repo "$DAIMOS_REPO" --dofile "$w/boot.ini" \
    --pty-run "$w/pty-run" --tcp-run "$w/tcp-run" \
    --dcs-port "$DCS_PORT" --login ROOT --probes "$w/probes" \
    --work-dir "$w/run" --markdown-report "$w/report.md" \
    --boot-timeout 120 --timeout 180
"$p/d6fsck" -n 4 -d "$build/disk" > "$w/postflight.log"
cc -std=c99 -O2 -Wall -Wextra -Werror -I"${PDP10_TOOLS_REPO:-$DAIMOS_REPO/../daimos-tools}" \
    "$testkit/tools/d6fs-extract-path.c" -o "$w/extract"
"$w/extract" "$build/disk" /CONFIG/CORE.DOVL "$w/guest.dovl"
cmp "$w/reference/DOVL" "$w/guest.dovl"
echo 'PASS: shared native OVLPACK core, exact DOVL, checksum refusal, CLEAN'
