#!/bin/sh
# Existing p10run runner, using the original/candidate source slices.
set -eu
: "${PDP10_PREFIX:?}" "${V46_REFERENCE_ASM:?}" "${V46_CANDIDATE_ASM:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
validation="$self/../validation"
work=$(mktemp -d "$TMPDIR/p10super-branch-test-v46.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
for v in reference candidate; do
    case "$v" in reference) src=$V46_REFERENCE_ASM;; candidate) src=$V46_CANDIDATE_ASM;; esac
    {
        echo '.text'
        sed -n '/^[[:space:]]*\.globl  vfs_unlink$/,/^[[:space:]]*\.globl  vfs_read_words$/p' "$src" | sed '$d'
        sed -n '/^[[:space:]]*\.globl  vfs_write_words$/,/^[[:space:]]*\.globl  vfs_sync$/p' "$src" | sed '$d'
    } > "$work/$v.s"
    for cpu in pdp6 ka10; do
        "$PDP10_PREFIX/bin/p10run" --machine "$cpu" --mode deposit --exec-mode step \
            --start 1000 --step-limit 200000 --timeout 20 --workdir "$work/$v-$cpu" \
            --name "vfs-branch-v46-$v-$cpu" --expect __test_exit=0 \
            "$validation/daimos-test-crt0-v1.s" "$work/$v.s" \
            "$self/daimos-p10super-branch-20261211-v46.s"
    done
done
