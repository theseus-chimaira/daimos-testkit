#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
k="$DAIMOS_REPO/system/kernel/proc"
work=$(mktemp -d "$TMPDIR/swap-reload-v20261210_4.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
{
    printf '.text\n.globl proc_swap_unpack_backing\n.equ PROC_SWAP_TEXT_SHIFT,026\n.equ PROC_SWAP_TEXT_MASK,037777\n.equ PROC_SWAP_MOUNT_SHIFT,022\n.equ EXEC_DXR_F_COMPRESSED,0100000\n.equ EXEC_USER_ORIGIN,020\n'
    sed -n '/^proc_swap_unpack_backing:$/,/^; PURE disk reload is implemented/p' "$k/proc_pure_backing_pdp6.s" | sed '$d'
    cat "$k/proc_swap_reload_v20261210_3.s"
} > "$work/reload.s"
"$PDP10_PREFIX/bin/p10run" --machine pdp6 --mode deposit --exec-mode step \
    --start 1000 --step-limit 50000 --timeout 20 --workdir "$work/run" \
    --name swap-reload-v20261210_4 --expect __test_exit=0 \
    "$here/daimos-test-crt0-v1.s" "$work/reload.s" \
    "$here/daimos-swap-reload-v20261210_4.s" > "$work/log" 2>&1 || { tail -50 "$work/log" >&2; exit 1; }
echo 'Native disk-swap PURE reload: plain, compressed dispatch, short reads, codec refusal, owner refusal PASS'
