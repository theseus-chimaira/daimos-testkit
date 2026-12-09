#!/bin/sh
# Same prebuilt kernel, fresh private media; exact V1 and V2 pressure controls.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${EXEC_V119_BUILD:?}" "${EXEC_V119_SIMH:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH=$PDP10_PREFIX/bin:$PATH
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/exec-pressure-matrix-v119.XXXXXX")
echo "EXEC matrix evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
case ${1:-v1} in
v1) version=1; source=$base/daimos-exec-pressure-v201.c; extra=;;
v2) version=2; source=$base/daimos-exec-mask-pressure-20261208-v117.c; extra=;;
*) exit 2;;
esac
case ${2:-large} in
large|legacy) pad=yes;;
plain) pad=no; extra=-DTEST_V119_PLAIN=1;;
*) exit 2;;
esac
if [ "$pad" = no ]; then
    # Force pressure with a larger parent and the *uncompressed* 32K BSS
    # target. The resident kernel is included in the impossibility proof.
    python3 - "$source" "$w/plain.c" <<'PY'
import sys
from pathlib import Path
s=Path(sys.argv[1]).read_text().replace('"../test_sixbit.h"','"test_sixbit.h"').replace('0400000UL','0650000UL',1).replace('#define V201_CHILD_MINIMUM 0402000UL','#define V201_CHILD_MINIMUM 0100000UL').replace('process.words + V201_CHILD_MINIMUM <= memory.total_words','process.words + V201_CHILD_MINIMUM + memory.resident_words <= memory.total_words')
Path(sys.argv[2]).write_text(s)
PY
    source=$w/plain.c
fi
incs="-I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include -I$base/.."
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
cc=$PDP10_PREFIX/bin/pdp10-dec-none-gcc
for part in crt0 syscall; do das -C -F -O "$w/$part.dobj" "$DAIMOS_REPO/userland/libc/$part.s"; done
libgcc=$("$cc" -print-libgcc-file-name)
for stage in 0 1; do
    "$cc" -std=c99 -Os $incs -DTEST_V201_STAGE="$stage" $extra -S "$source" -o "$w/stage$stage.s"
    das -C -F -O "$w/stage$stage.dobj" "$w/stage$stage.s"
    dlink -b 020 -o "$w/stage$stage.dxr" -M "$w/stage$stage.map" "$w/crt0.dobj" "$w/syscall.dobj" "$w/stage$stage.dobj" "$libgcc"
done
target=$w/stage1.dxr
if [ "$pad" = yes ]; then
    cc -std=c99 -O2 -Wall -Wextra "$base/daimos-exec-pressure-pad-v201.c" -o "$w/pad"
    "$w/pad" "$target" "$w/padded.dxr"
    if [ "$2" = legacy ]; then
        d6lz -x "$w/padded.dxr" "$w/large.dxr"
    else
        "$EXEC_V119_BUILD/d6block-v1464" -x "$w/padded.dxr" "$w/large.dxr"
    fi
    target=$w/large.dxr
fi
b=$EXEC_V119_BUILD
cat > "$w/repack.mk" <<'MAKE'
.PHONY: exec-repack-v119
exec-repack-v119:
	$(MKDSK) -n 4 -m clean -p $(IMAGE_BOOT_WORDS) -o $(DISK_DIR) --d6fs-layout --logstore-blocks $(D6FS_LOGSTORE_BLOCKS) --swap-tail-blocks $(D6FS_SWAP_TAIL_BLOCKS) --spare-blocks $(D6FS_SPARE_BLOCKS) --member-sectors 0130000,0130000,0130000,0130000
	$(MKD6FS) -n 4 -d $(DISK_DIR) $(D6FS_ROOT_ARGS)
	$(LOGSTORE) -n 4 -d $(DISK_DIR) --init
MAKE
make -s -C "$DAIMOS_REPO/system/boot/pdp6" -f Makefile -f "$w/repack.mk" exec-repack-v119 BUILD="$b" BOOT_PROFILE=full ROOT=disk COMPILER=gcc BOOT_CORE_WORDS=01000000 SIMH_CPU_KWORDS=256 PROC_BOOT_USERS=1 DISK_DIR="$w/disk" SYSTEM_INIT_DXR="$w/stage0.dxr" SYSTEM_TSFSPROBE_DXR="$target" > "$w/repack.log" 2>&1
cp -a "$b/drum" "$w/drum"
cp -a "$b/media" "$w/media"
"$base/../lib/daimos-simh-headless.sh" "$b/boot.ini" "$w/headless.ini" "$((30000+($$%10000)))" "$((45000+($$%10000)))"
sed -e "s|$b/disk/|$w/disk/|g" -e "s|$b/drum/|$w/drum/|g" -e "s|$b/media/|$w/media/|g" -e "s|$b/boot.simh.log|$w/boot.simh.log|g" "$w/headless.ini" > "$w/boot.ini"
d6fsck -n 4 -d "$w/disk" > "$w/preflight.log" 2>&1
set +e
(cd "$w" && TERM=dumb timeout -k 2s 25s stdbuf -o0 -e0 "$EXEC_V119_SIMH" boot.ini </dev/null) > "$w/simh.out" 2>&1
rc=$?
set -e
printf 'version=%s mode=%s simh=%s\n' "$version" "$2" "$rc"
grep -v '^EXTRACE ' "$w/simh.out" | tail -15
printf 'Trace records: '; grep -c '^EXTRACE ' "$w/simh.out" || :

# A simulator exit alone is insufficient: require the actual new-image
# witness and HALT, with no error marker. Legacy is diagnostic only.
if [ "$2" != legacy ]; then
    [ "$rc" = 0 ] || exit 1
    grep -v '^EXTRACE ' "$w/simh.out" | tr -d '\r\n' | grep -q '<HE.*HALT' || exit 1
    ! grep -v '^EXTRACE ' "$w/simh.out" | grep -q '!' || exit 1
    echo 'PASS: replacement image and HALT witnessed'
fi
