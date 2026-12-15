#!/bin/sh
# Native fixed-address symbol export and ordinary DOBJ re-import.
set -eu
: "$DAIMOS_REPO"
: "$PDP10_PREFIX"
TMPDIR=${TMPDIR:-$HOME/tmp}
PDP10_OVLPACK=${PDP10_OVLPACK:-$PDP10_PREFIX/bin/ovlpack}
DCS_PORT=${DCS_PORT:-32917}
GE_PORT=${GE_PORT:-46917}
export TMPDIR
export PATH="$PDP10_PREFIX/bin:$PATH"
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
testkit=$(CDPATH= cd -- "$here/../../.." && pwd)
work=$(mktemp -d "$TMPDIR/native-dlink-symbols-guest.XXXXXX")
echo "Evidence: $work"
build="$work/build"
p="$PDP10_PREFIX/bin"
# The native compiler/linker toolchain is built from the current source.
make -s -C "$DAIMOS_REPO/userland" -j2 COMPILER=kcc \
    BUILD_ROOT="$work/target" "$work/target/userland/dlink.dxr" \
    > "$work/dlink-build.log" 2>&1 || { tail -30 "$work/dlink-build.log"; exit 1; }
for name in resident absolute overlay; do
    "$p/das" -C -O "$work/$name.dobj" "$here/$name.s"
done
"$p/dlink" -b 020 -o "$work/reference-resident.dxr" "$work/resident.dobj"
"$p/dlink" -b 0400 --pure -o "$work/reference-overlay.dxr" \
    "$work/overlay.dobj" "$work/absolute.dobj"
make -s -j2 -C "$DAIMOS_REPO/system/boot/pdp6" image \
    BUILD="$build" BUILD_ROOT="$work/system" \
    BOOT_PROFILE=full ROOT=disk COMPILER=gcc \
    BOOT_CORE_WORDS=01000000 SIMH_CPU_KWORDS=256 \
    "PDP10_OVLPACK=$PDP10_OVLPACK" \
    "D6FS_EXTRA_ARGS=-f /CONFIG/LD:$work/target/userland/dlink.dxr:555:dxr -f /CONFIG/R.OBJ:$work/resident.dobj:444:binwords -f /CONFIG/O.OBJ:$work/overlay.dobj:444:binwords" \
    > "$work/build.log" 2>&1 || { tail -40 "$work/build.log"; exit 1; }
"$p/d6fsck" -n 4 -d "$build/disk" > "$work/preflight.log"
"$testkit/tests/lib/daimos-simh-headless.sh" \
    "$build/boot.ini" "$work/boot.ini" "$DCS_PORT" "$GE_PORT"
for tool in pty-run tcp-run; do
    cc -std=c99 -O2 -Wall -Wextra -Werror \
        -o "$work/$tool" "$testkit/tools/$tool.c"
done
cat > "$work/probes" <<'PROBES'
probe fixed-symbol-export
command /CONFIG/LD -B 020 -O /CONFIG/R.DXR -E /CONFIG/S.OBJ /CONFIG/R.OBJ; ECHO RC:$?
contains RC:0
not_contains UUO
timeout 90
end
probe reimport-absolute-definitions
command /CONFIG/LD -B 0400 -O /CONFIG/O.DXR --PURE /CONFIG/O.OBJ /CONFIG/S.OBJ; ECHO RC:$?
contains RC:0
not_contains UUO
timeout 90
end
probe reject-relocatable-export
command /CONFIG/LD -O /CONFIG/BAD.DXR -E /CONFIG/BAD.OBJ /CONFIG/R.OBJ; ECHO RC:$?
contains RC:1
end
probe reject-output-collision
command /CONFIG/LD -B 020 -O /CONFIG/S.OBJ -E /CONFIG/S.OBJ /CONFIG/R.OBJ; ECHO RC:$?
contains RC:1
end
probe reject-input-collision
command /CONFIG/LD -B 020 -O /CONFIG/BAD.DXR -E /CONFIG/R.OBJ /CONFIG/R.OBJ; ECHO RC:$?
contains RC:1
end
probe orderly-halt
command HALT
terminal eof
end
PROBES
"$testkit/tools/daimos-simh-harness.sh" \
    --daimos-repo "$DAIMOS_REPO" --dofile "$work/boot.ini" \
    --pty-run "$work/pty-run" --tcp-run "$work/tcp-run" \
    --dcs-port "$DCS_PORT" --login ROOT --probes "$work/probes" \
    --work-dir "$work/run" --markdown-report "$work/report.md" \
    --boot-timeout 120 --timeout 90
"$p/d6fsck" -n 4 -d "$build/disk" > "$work/postflight.log"
cc -std=c99 -O2 -Wall -Wextra -Werror \
    -I"$DAIMOS_REPO/tools/host" "$testkit/tools/d6fs-extract-path.c" \
    -o "$work/extract"
"$work/extract" "$build/disk" /CONFIG/R.DXR "$work/guest-resident.dxr"
"$work/extract" "$build/disk" /CONFIG/S.OBJ "$work/guest-absolute.dobj"
"$work/extract" "$build/disk" /CONFIG/O.DXR "$work/guest-overlay.dxr"
"$work/extract" "$build/disk" /CONFIG/R.OBJ "$work/guest-input.dobj"
cmp "$work/reference-resident.dxr" "$work/guest-resident.dxr"
cmp "$work/absolute.dobj" "$work/guest-absolute.dobj"
cmp "$work/reference-overlay.dxr" "$work/guest-overlay.dxr"
cmp "$work/resident.dobj" "$work/guest-input.dobj"
for path in /CONFIG/BAD.OBJ /CONFIG/BAD.DXR; do
    if "$work/extract" "$build/disk" "$path" "$work/unexpected" > "$work/refusal.log" 2>&1; then
        echo "Unexpected output: $path" >&2
        exit 1
    fi
    grep -F 'path not found' "$work/refusal.log"
done
echo 'PASS: native DLINK fixed-base export and re-import, exact artifacts, refusals, CLEAN'
