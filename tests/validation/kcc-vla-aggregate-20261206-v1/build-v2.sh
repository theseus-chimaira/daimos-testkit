#!/bin/sh
# Compile and link independent old/new aggregate ABI probes.
set -eu
: "${DAIMOS_REPO:?}" "${DAS_ROOT:?}" "${PDP10_PREFIX:?}" "${OLD_KCC:?}" "${NEW_KCC:?}" "${FIXTURES:?new output directory}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
mkdir "$FIXTURES"
for unit in crt0 syscall syscall_helpers; do
    "$DAS_ROOT/das" -F -C -O "$FIXTURES/$unit.dobj" "$DAIMOS_REPO/userland/libc/$unit.s"
done
for version in old new; do
    compiler=$OLD_KCC
    [ "$version" = old ] || compiler=$NEW_KCC
    for mode in O n; do
        base="$FIXTURES/$version-$mode"
        "$compiler" -Pgnu99 -"$mode" -x=pdp6 -m=gas -S "$here/aggregate-v2.c" -o "$base.s"
        "$DAS_ROOT/das" -F -C -O "$base.dobj" "$base.s"
        "$PDP10_PREFIX/bin/dlink" -b 020 -o "$base.dxr" "$FIXTURES/crt0.dobj" "$base.dobj" "$FIXTURES/syscall.dobj" "$FIXTURES/syscall_helpers.dobj"
    done
done
