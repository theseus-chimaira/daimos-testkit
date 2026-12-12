#!/bin/sh
# Reuse native p10run and the existing V209 descriptor fixture contract.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${PDP10_GCC:?use qualified bitfield compiler}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
version=${1:-384}
case "$version" in 383|384) ;; *) exit 2;; esac
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
work=$(mktemp -d "$TMPDIR/dsh-var-sparse-v$version.XXXXXX")
lib="$DAIMOS_REPO/userland/dsh"
set --
for dir in boot core drivers fs mm modules proc storage; do
    set -- "$@" "-I$DAIMOS_REPO/system/kernel/$dir"
done
"$PDP10_GCC" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 -DDSH_MINIMAL_PROFILE=1 \
    "$@" -I"$lib" -I"$DAIMOS_REPO/userland/libc" -I"$PDP10_PREFIX/include" \
    -S "$here/daimos-dsh-var-sparse-20261211-v$version.c" -o "$work/test.s"
{ printf '.equ DSH_SPARSE_V%s,1\n' "$version"; cat "$lib/dsh_var_pdp6.s"; } > "$work/vars.s"
for emu in simh aap; do
    p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode step \
        --step-limit 15000000 --start 1000 --timeout 90 \
        --workdir "$work/$emu" --name "dsh_sparse_v$version" --expect __test_exit=0 \
        "$here/daimos-test-crt0-v1.s" "$work/test.s" "$work/vars.s" \
        "$lib/dsh_s6_pdp6_v20.s" > "$work/$emu.log" 2>&1 || { cat "$work/$emu.log"; exit 1; }
    cat "$work/$emu.log"
done
printf 'Evidence: %s\n' "$work"
