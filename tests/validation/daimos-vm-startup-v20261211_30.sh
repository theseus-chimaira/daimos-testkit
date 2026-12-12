#!/bin/sh
# Link the production startup and copy leaves; only the XIP provider is controlled.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
k="$DAIMOS_REPO/system/kernel"
w=$(mktemp -d "$TMPDIR/vm-startup-v20261211_30.XXXXXX")
trap 'rm -rf "$w"' EXIT HUP INT TERM
{
 printf '.text\n.globl vm_space_startup\n'
 sed -n '/^vm_xip_owns_v20261210_18:$/,/^\/\*\*/p' "$k/proc/vm_pdp6.s" | sed '$d'
 sed -n '/^vm_space_startup:$/,/^\/\*\*$/p' "$k/proc/vm_pdp6.s" | sed '$d'
 sed -n '/^fs_copy_words:$/,/^        \.globl  fs_move_words$/p' "$k/fs/fs_mres.s" | sed '$d'
} > "$w/prod.s"
for cpu in pdp6 ka10; do
 "$PDP10_PREFIX/bin/p10run" --machine "$cpu" --mode deposit --exec-mode step --start 1000 --step-limit 120000 --timeout 20 --workdir "$w/$cpu" --name "vm-startup-$cpu-v30" --expect __test_exit=0 "$self/daimos-test-crt0-v1.s" "$w/prod.s" "$k/core/ret.s" "$self/daimos-vm-startup-v20261211_30.s"
done
