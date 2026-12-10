#!/bin/sh
# Rebuild the exact source with each GCC option set, without installation.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
w=$(mktemp -d "$TMPDIR/dsh-peak-options-v278.XXXXXX")
echo "V278 compiler evidence: $w"
sha256sum "$(pdp10-dec-none-gcc -print-prog-name=cc1)" > "$w/compiler.sha256"
for v in base noinline o2 nogcse nosched noreorder o1 noexp noif nostrength nocross nocsefollow; do
 case $v in
 base) opt='-Os';; noinline) opt='-Os -fno-inline';; o2) opt='-O2';;
 nogcse) opt='-Os -fno-gcse';; nosched) opt='-Os -fno-schedule-insns -fno-schedule-insns2';;
 noreorder) opt='-Os -fno-reorder-blocks';; o1) opt='-O1';;
 noexp) opt='-Os -fno-expensive-optimizations';; noif) opt='-Os -fno-if-conversion -fno-if-conversion2';;
 nostrength) opt='-Os -fno-strength-reduce';; nocross) opt='-Os -fno-crossjumping';;
 nocsefollow) opt='-Os -fno-cse-follow-jumps -fno-cse-skip-blocks';;
 esac
 echo "$opt" > "$w/$v.flags"
 (set +e; make -s -j3 -C "$DAIMOS_REPO/userland" COMPILER=gcc DSH_PROFILE=minimal GCCFLAGS="-std=gnu99 $opt -march=pdp6 -mcpu=pdp6" USERLAND_BUILD="$w/$v-build/userland" "$w/$v-build/userland/dsh.dxr" > "$w/$v.log" 2>&1; echo $? > "$w/$v.status")
 echo "=== $v"; cat "$w/$v.status"; tail -3 "$w/$v.log"
done
sha256sum -c "$w/compiler.sha256"
