#!/bin/sh
# Extract the exact emitted output functions, not a rewritten test model.
set -eu
: "${PDP10_PREFIX:?}" "${V50_WORK:?}" "${V50_REFERENCE_U:?}" "${V50_REFERENCE_DOBJ:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
validation="$self/../validation"
work=$(mktemp -d "$TMPDIR/zero-reuse-v50-test.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
"$PDP10_PREFIX/bin/pdp10-dec-none-gcc" -std=gnu99 -Os -fno-builtin -march=pdp6 -mcpu=pdp6 -S "$self/daimos-p10super-zero-reuse-20261211-v50.c" -o "$work/test.s"
for variant in historical zero reuse-reference reuse; do
    case "$variant" in
        historical) u=$V50_REFERENCE_U; d=$V50_REFERENCE_DOBJ;;
        zero) u=$V50_WORK/u-v50.s; d=$V50_WORK/dobj-v50.s;;
        reuse-reference) u=$V50_REFERENCE_U; d=$V50_WORK/dobj-compiled-reference.s;;
        reuse) u=$V50_WORK/u-v50.s; d=$V50_WORK/dobj-compiled-reuse.s;;
    esac
    { printf '.abi native71\n.text\n.globl u_puts\n'; sed -n '/^u_puts:$/,/^[[:space:]]*\.globl[[:space:]]*u_crlf$/p' "$u" | sed '$d'; } > "$work/u.s"
    { printf '.abi native71\n.text\n.globl nd_put_name\n'; sed -n '/^nd_put_name:$/,/^[[:space:]]*\.globl[[:space:]]*nd_put_uint$/p' "$d" | sed '$d'; } > "$work/d.s"
    for cpu in pdp6 ka10; do
        "$PDP10_PREFIX/bin/p10run" --machine "$cpu" --mode deposit --exec-mode step \
          --start 1000 --step-limit 8000000 --timeout 40 --workdir "$work/$variant-$cpu" \
          --name "zero-reuse-v50-$variant-$cpu" --expect __test_exit=0 \
          "$validation/daimos-test-crt0-v1.s" "$work/test.s" "$work/u.s" "$work/d.s"
    done
done
