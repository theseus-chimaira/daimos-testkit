#!/bin/sh
# Test production namespace operations with a failed insertion scan.
set -eu
: "${DAIMOS_REPO:?}"
: "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd -P)
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/daimos-d6fs-scan-error-v1.XXXXXX")
trap 'printf "Artifacts: %s\n" "$work"' EXIT
src=${D6FS_NAMESPACE_SOURCE_V1:-$DAIMOS_REPO/system/kernel/fs/d6fs_provider_namespace_pdp6.s}
{
    echo '.text'
    echo '.globl d6fs_provider_create_object'
    echo '.globl d6fs_provider_rename'
    grep '^        .equ' "$src"
    sed -n '/^d6fs_provider_create_object:/,/^; int d6fs_provider_unlink/p' "$src"
    sed -n '/^d6fs_provider_rename:/,$p' "$src"
} > "$work/namespace.s"
"$PDP10_PREFIX/bin/p10run" --machine pdp6 --mode deposit --exec-mode step \
    --start 1000 --step-limit 100000 --timeout 15 --workdir "$work/run" \
    --name daimos-d6fs-scan-error-v1 --expect __test_exit=0 \
    "$self/daimos-test-crt0-v1.s" "$self/daimos-d6fs-scan-error-v1.s" "$work/namespace.s"
echo 'daimos-d6fs-scan-error-v1: PASS'
