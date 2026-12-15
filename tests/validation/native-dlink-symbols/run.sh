#!/bin/sh
# Native fixed-address symbol export, DOBJ re-import and optional capacity replay.
set -eu
: "$DAIMOS_REPO"
: "$PDP10_PREFIX"
mode=${1:-symbols}
case "$mode" in symbols|capacity) ;; *) echo "usage: $0 [symbols|capacity]" >&2; exit 2;; esac
[ "$#" -le 1 ] || exit 2
TMPDIR=${TMPDIR:-$HOME/tmp}
PDP10_OVLPACK=${PDP10_OVLPACK:-$PDP10_PREFIX/bin/ovlpack}
DCS_PORT=${DCS_PORT:-32917}
GE_PORT=${GE_PORT:-46917}
export TMPDIR
mkdir -p "$TMPDIR"
export PATH="$PDP10_PREFIX/bin:$PATH"
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
testkit=$(CDPATH= cd -- "$here/../../.." && pwd)
work=$(mktemp -d "$TMPDIR/native-dlink-guest.XXXXXX")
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
# Use the same host assembler/linker and boot path for the capacity cases.
extra="-f /CONFIG/LD:$work/target/userland/dlink.dxr:555:dxr -f /CONFIG/R.OBJ:$work/resident.dobj:444:binwords -f /CONFIG/O.OBJ:$work/overlay.dobj:444:binwords"
if [ "$mode" = capacity ]; then
    fixture="$work/kcpp-inputs"
    mkdir -p "$fixture"
    tar -xzf "$here/kcpp-link-inputs.tar.gz" -C "$fixture"
    inputs='CRT0.DOBJ BOOT.DOBJ SYS.DOBJ HELP.DOBJ DAIMOS-DRIVER.DOBJ KCPP1.DARC KCPP2.DARC KCPP3.DARC LIBC.DARC'
    # Compare against a fresh host link in the current DXR format. The
    # historical DXR is retained unmodified as evidence, not executed.
    (cd "$fixture"; "$p/dlink" --daimos-uuo-relax --stack-words 1024 \
        -b 020 -o "$work/reference-kcpp.dxr" $inputs)
    # The canonical reference differs from the original solely in the
    # right half of header word 2 (STACK_WORDS = 1024). Keep the original
    # expected image and the exact canonical expected identity independent
    # of the live host linker, not just a host/native agreement test.
    printf '%s  %s\n' \
        6af4885f94f62b36e35dc0dcf04526b87ca4a7ac467c85bdcf8657b2eefa7953 "$fixture/KCPP.DXR" \
        9332fa5fd5e81d9e3eebe57d7e30ca865ea9f44c29002f54c31c3bb7e5cd68d6 "$work/reference-kcpp.dxr" | sha256sum -c -
    extra="$extra -D /CONFIG/LINKTEST:0777"
    for name in $inputs; do
        extra="$extra -f /CONFIG/LINKTEST/$name:$fixture/$name:444:binwords"
    done
    extra="$extra -f /CONFIG/LINKTEST/HOST.DXR:$work/reference-kcpp.dxr:444:binwords"
    # Preserve the original 512/513 global definition and 16/17 archive
    # boundary fixtures. The archives contain distinct, unused members.
    for count in 512 513; do
        awk -v n="$count" 'BEGIN { print ".text"; for (i=0;i<n;i++) printf ".globl G%03d\nG%03d:\n",i,i; print "halt" }' > "$work/defs$count.s"
        "$p/das" -C -O "$work/D$count" "$work/defs$count.s"
        extra="$extra -f /CONFIG/LINKTEST/D$count:$work/D$count:444:binwords"
    done
    i=0
    while [ "$i" -lt 17 ]; do
        name=$(printf 'A%02d' "$i")
        printf '.text\n.globl %s\n%s: halt\n' "$name" "$name" > "$work/$name.s"
        "$p/das" -C -O "$work/$name.dobj" "$work/$name.s"
        "$p/darc" -o "$work/$name" "$work/$name.dobj"
        extra="$extra -f /CONFIG/LINKTEST/$name:$work/$name:444:binwords"
        i=$((i + 1))
    done
fi
make -s -j2 -C "$DAIMOS_REPO/system/boot/pdp6" image \
    BUILD="$build" BUILD_ROOT="$work/system" \
    BOOT_PROFILE=full ROOT=disk COMPILER=gcc \
    BOOT_CORE_WORDS=01000000 SIMH_CPU_KWORDS=256 \
    "PDP10_OVLPACK=$PDP10_OVLPACK" \
    "D6FS_EXTRA_ARGS=$extra" \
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
PROBES
if [ "$mode" = capacity ]; then
    cat >> "$work/probes" <<'PROBES'
probe native-link-cwd
command CD /CONFIG/LINKTEST; ECHO STATUS:$?
line ^STATUS:0$
end
probe native-link-defs512
command /CONFIG/LD -B 020 -O T512 D512; ECHO STATUS:$?
line ^STATUS:0$
timeout 900
end
probe native-link-defs513
command /CONFIG/LD -B 020 -O T513 D513; ECHO STATUS:$?
line ^STATUS:1$
timeout 900
end
probe native-link-archives16
command /CONFIG/LD -B 020 -O T16 D512 A00 A01 A02 A03 A04 A05 A06 A07 A08 A09 A10 A11 A12 A13 A14 A15; ECHO STATUS:$?
line ^STATUS:0$
timeout 900
end
probe native-link-archives17
command /CONFIG/LD -B 020 -O T17 D512 A00 A01 A02 A03 A04 A05 A06 A07 A08 A09 A10 A11 A12 A13 A14 A15 A16; ECHO STATUS:$?
line ^STATUS:1$
timeout 900
end
probe native-link-kcpp
command /CONFIG/LD --DAIMOS-UUO-RELAX -B 020 -O KCPP.DXR CRT0.DOBJ BOOT.DOBJ SYS.DOBJ HELP.DOBJ DAIMOS-DRIVER.DOBJ KCPP1.DARC KCPP2.DARC KCPP3.DARC LIBC.DARC; ECHO STATUS:$?
line ^STATUS:0$
not_contains DLINK:
timeout 7200
end
probe native-link-kcpp-stat
command STAT KCPP.DXR; ECHO STATUS:$?
line ^STATUS:0$
end
probe native-link-kcpp-cmp
command CMP HOST.DXR KCPP.DXR; ECHO STATUS:$?
line ^STATUS:0$
timeout 600
end
PROBES
fi
cat >> "$work/probes" <<'PROBES'
probe orderly-halt
command HALT
terminal eof
end
PROBES
if [ "$mode" = capacity ]; then
    # The existing lexical checker accepts the unquoted native command set.
    python3 "$testkit/tests/validation/daimos-native-kcc-probe-limits.py" "$DAIMOS_REPO" "$work/probes"
fi
"$testkit/tools/daimos-simh-harness.sh" \
    --daimos-repo "$DAIMOS_REPO" --dofile "$work/boot.ini" \
    --pty-run "$work/pty-run" --tcp-run "$work/tcp-run" \
    --dcs-port "$DCS_PORT" --login ROOT --probes "$work/probes" \
    --work-dir "$work/run" --markdown-report "$work/report.md" \
    --boot-timeout 120 --timeout 90
"$p/d6fsck" -n 4 -d "$build/disk" > "$work/postflight.log"
cc -std=c99 -O2 -Wall -Wextra -Werror \
    -I"${PDP10_TOOLS_REPO:-$DAIMOS_REPO/../daimos-tools}" "$testkit/tools/d6fs-extract-path.c" \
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
if [ "$mode" = capacity ]; then
    "$work/extract" "$build/disk" /CONFIG/LINKTEST/KCPP.DXR "$work/guest-kcpp.dxr"
    cmp "$work/reference-kcpp.dxr" "$work/guest-kcpp.dxr"
    echo 'PASS: native DLINK capacity boundaries and exact current KCPP image'
fi
