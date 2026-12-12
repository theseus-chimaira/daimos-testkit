#!/bin/sh
# Source-linked native PROCINFO, including a known old-code failure.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/procinfo-brk-v107.XXXXXX")
echo "PROCINFO evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
ret=$DAIMOS_REPO/system/kernel/core/ret.s
src=$w/procinfo.s
sed 's/mfs_procinfo_v20261211_32/sys_procinfo/g' "$DAIMOS_REPO/system/kernel/proc/syscall_procinfo_v20261211_32.s" > "$src"
for pair in pdp6:simh pdp6:aap ka10:simh; do
    machine=${pair%:*}; emu=${pair#*:}; mode=go
    [ "$emu" != aap ] || mode=step
    p10run --machine "$machine" --emulator "$emu" --mode deposit \
        --exec-mode "$mode" --step-limit 15000000 --start 1000 --timeout 30 \
        --workdir "$w/$machine-$emu" --name procinfo-v107 --expect __test_exit=0 \
        "$base/daimos-test-crt0-v1.s" "$ret" "$src" \
        "$base/daimos-procinfo-brk-20261208-v107.s"
done
git -C "$DAIMOS_REPO" show eeaabe7c:system/kernel/proc/syscall_info.s > "$w/old.s"
p10run --machine pdp6 --emulator simh --mode deposit --exec-mode go \
    --start 1000 --timeout 30 --workdir "$w/old" --name procinfo-v107-old \
    --expect __test_exit=2 "$base/daimos-test-crt0-v1.s" "$ret" "$w/old.s" \
    "$base/daimos-procinfo-brk-20261208-v107.s"
echo 'PASS actual PROCINFO MRES body and old-code BRK negative control'
