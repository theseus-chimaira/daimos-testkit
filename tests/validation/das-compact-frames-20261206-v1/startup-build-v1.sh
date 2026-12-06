#!/bin/sh
# Build the independent RUN/environment stress helper and its oracle media.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${PDP10_KCC:?}" "${DAS_ROOT:?}" "${REFERENCE_FIXTURES:?}" "${FIXTURES:?new directory}"
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir "$FIXTURES"
cp "$REFERENCE_FIXTURES/FORWARD.S" "$REFERENCE_FIXTURES/FORWARD.DOBJ" "$FIXTURES/"
"$PDP10_KCC" -Pgnu99 -O -x=pdp6 -m=gas \
    -I"$DAIMOS_REPO/userland/libc" -I"$DAIMOS_REPO/system/kernel/proc" \
    -I"$DAIMOS_REPO/system/kernel/core" -I"$DAIMOS_REPO/system/kernel/fs" \
    -I"$DAIMOS_REPO/system/kernel/mm" -I"$DAIMOS_REPO/system/kernel/boot" \
    -I"$DAIMOS_REPO/system/kernel/modules" -I"$DAIMOS_REPO/system/kernel/storage" \
    -I"$DAIMOS_REPO/system/kernel/drivers" -I"$PDP10_PREFIX/include" \
    -S "$here/startup-v1.c" -o "$FIXTURES/startup.s"
for unit in crt0 syscall syscall_helpers; do
    "$DAS_ROOT/das" -F -C -O "$FIXTURES/$unit.dobj" "$DAIMOS_REPO/userland/libc/$unit.s"
done
"$DAS_ROOT/das" -F -C -O "$FIXTURES/startup.dobj" "$FIXTURES/startup.s"
"$PDP10_PREFIX/bin/dlink" -b 020 -o "$FIXTURES/startup.dxr" "$FIXTURES/crt0.dobj" "$FIXTURES/startup.dobj" "$FIXTURES/syscall.dobj" "$FIXTURES/syscall_helpers.dobj"
