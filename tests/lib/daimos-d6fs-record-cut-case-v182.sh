#!/bin/sh
# Private test disk, CPU HALT after successful write, offline clone repair,
# fresh boot and exact readback. All mounted media are disposable copies.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${EDCORE_PREBUILT_BUILD:?}" "${EDCORE_DSH_OVERRIDE:?}" "${EDCORE_DSH_BUNDLE:?}" "${CUT_WORK:?}" "${TESTKIT:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mode=$1; dcs=$2; ge=$3; reboot_dcs=$4; reboot_ge=$5
case "$mode" in STAGE|FIRST|LAST|ZERO|MAP|SUMMARY) expect=OLD;; PUBLISH) expect=NEW;; *) exit 2;; esac
w=$CUT_WORK; old=$EDCORE_PREBUILT_BUILD; c=$w/case-$mode; mkdir "$c"; mkdir "$c/media"
cp -a "$old/drum" "$c/drum"; cp -a "$old/media/." "$c/media/"
make -s -C "$DAIMOS_REPO/system/boot/pdp6" -f Makefile -f "$w/repack-v182.mk" record-cut-repack-v182 \
 BUILD="$old" BOOT_PROFILE=full ROOT=disk COMPILER=kcc BOOT_CORE_WORDS=0300000 SIMH_CPU_KWORDS=96 DSH_PROFILE=minimal \
 DISK_DIR="$c/disk" IMAGE_BOOT_WORDS="$w/cut-build-v182/kinit.block.words" SYSTEM_DSH_DXR="$EDCORE_DSH_OVERRIDE" \
 D6FS_EXTRA_ARGS="-f /SYSTEM/DSHOVL02:$EDCORE_DSH_BUNDLE:444:binwords -f /CONFIG/REC180W:$w/cut-v182.dxr:555:dxr -f /CONFIG/REC180DATA:$w/seed-v182.bin:666:binwords" > "$c/pack.log" 2>&1
"$PDP10_PREFIX/bin/d6fsck" -n 4 -d "$c/disk" > "$c/preflight.log" 2>&1
sh "$TESTKIT/tests/lib/daimos-simh-headless.sh" "$old/boot.ini" "$c/headless.ini" "$dcs" "$ge"
sed -e "s|$old/disk/|$c/disk/|g" -e "s|$old/drum/|$c/drum/|g" -e "s|$old/media/|$c/media/|g" -e "s|$old/boot.simh.log|$c/boot.simh.log|g" "$c/headless.ini" > "$c/boot.ini"
cat > "$c/cut.probes" <<PROBES
probe record-cut-$mode
command /CONFIG/REC180W $mode
terminal eof
line ^RECORD CUT START$
not_contains RECORD CUT NOT TRIGGERED
not_contains RECORD CUT FAIL
end
PROBES
harness=$TESTKIT/tools/daimos-simh-harness-v4.sh
sh "$harness" --daimos-repo "$DAIMOS_REPO" --dofile "$c/boot.ini" --pty-run "$w/pty-v182" --tcp-run "$w/tcp-v182" --dcs-port "$dcs" --login ROOT --probes "$c/cut.probes" --work-dir "$c/cut-run" --markdown-report "$c/cut.md" --boot-timeout 120 --timeout 40
# DCS terminal does not see simulator's HALT PC; verify the CPU log too.
grep -E 'HALT instruction|\(HALT' "$c/cut-run/simh.log" > "$c/halt.log"
if "$PDP10_PREFIX/bin/d6fsck" -n 4 -d "$c/disk" > "$c/dirty.log" 2>&1; then echo "ERROR: cut left clean disk"; exit 1; fi
grep -F 'selected superblock DIRTY' "$c/dirty.log"
mkdir "$c/recovered-disk"; for f in "$c/disk"/dsk*.dsk; do cp --reflink=auto "$f" "$c/recovered-disk/"; done
sha256sum "$c/disk"/dsk*.dsk > "$c/original.sha256"
"$PDP10_PREFIX/bin/d6fsck" -r -n 4 -d "$c/recovered-disk" > "$c/repair.log" 2>&1
grep -F 'repair verification: clean' "$c/repair.log"
"$PDP10_PREFIX/bin/d6fsck" -n 4 -d "$c/recovered-disk" > "$c/check.log" 2>&1
mkdir "$c/reboot-media"
cp -a "$c/drum" "$c/reboot-media/drum"
cp -a "$c/media" "$c/reboot-media/media"
sed -e "s|$c/disk/|$c/recovered-disk/|g" -e "s|$c/drum/|$c/reboot-media/drum/|g" \
    -e "s|$c/media/|$c/reboot-media/media/|g" -e "s|$c/boot.simh.log|$c/reboot.simh.log|g" "$c/boot.ini" > "$c/reboot-headless.ini"
sh "$TESTKIT/tests/lib/daimos-simh-headless.sh" "$c/reboot-headless.ini" "$c/reboot.ini" "$reboot_dcs" "$reboot_ge"
cat > "$c/reboot.probes" <<PROBES
probe record-reboot-$mode
command /CONFIG/REC180W $expect
line ^RECORD $expect EOF PASS$
end
probe orderly-halt
command HALT
terminal eof
end
PROBES
sh "$harness" --daimos-repo "$DAIMOS_REPO" --dofile "$c/reboot.ini" --pty-run "$w/pty-v182" --tcp-run "$w/tcp-v182" --dcs-port "$reboot_dcs" --login ROOT --probes "$c/reboot.probes" --work-dir "$c/reboot-run" --markdown-report "$c/reboot.md" --boot-timeout 120 --timeout 40
"$PDP10_PREFIX/bin/d6fsck" -n 4 -d "$c/recovered-disk" > "$c/postflight.log" 2>&1
sha256sum -c "$c/original.sha256" > "$c/preserved.log"
echo "RECORD CUT $mode $expect PASS CLEAN"
