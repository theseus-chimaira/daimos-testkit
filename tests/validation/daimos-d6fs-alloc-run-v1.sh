#!/bin/sh
# Execute the actual selector with controlled fragmented media maps.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd -P)
w=$(mktemp -d "$TMPDIR/daimos-d6fs-alloc-run-v1.XXXXXX")
trap 'echo "Evidence: $w"' EXIT
src=${D6FS_ALLOC_SOURCE_V1:-$DAIMOS_REPO/system/kernel/fs/d6fs_runtime.s}
{
    echo '.text'
    sed -n '/^        .globl  d6fs_provider_alloc_run$/,/^; Internal: return 1 if map block/p' "$src"
    sed -n '/^d6fs_restore7:/,/^        .globl  d6fs_reader_commit_cache/p' "$src" | sed '$d'
} > "$w/alloc.s"
for cpu in pdp6 ka10; do
    "$PDP10_PREFIX/bin/p10run" --machine "$cpu" --mode deposit --exec-mode step \
        --start 1000 --step-limit 100000 --timeout 20 --workdir "$w/$cpu" \
        --name d6fs-alloc-run-v1 --expect __test_exit=0 \
        "$self/daimos-test-crt0-v1.s" "$self/daimos-d6fs-alloc-run-v1.s" "$w/alloc.s"
done
