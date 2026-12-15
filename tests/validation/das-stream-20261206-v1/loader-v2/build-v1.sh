#!/bin/sh
set -eu
: "${DAS_ROOT:?DAS source required}"
: "${DAIMOS_REPO:?DAIMOS source required}"
: "${PDP10_PREFIX:?tool prefix required}"
: "${WORK:?new evidence directory required}"
mkdir "$WORK"
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
das="$PDP10_PREFIX/bin/das"
dlink="$PDP10_PREFIX/bin/dlink"
kcc="$PDP10_PREFIX/bin/kcc"
compile() {
    "$kcc" -Pgnu99 -O -x=pdp6 -m=gas -I"$DAS_ROOT" \
        -I"$DAIMOS_REPO/system/kernel/boot" -I"$DAIMOS_REPO/system/kernel/core" \
        -I"$DAIMOS_REPO/system/kernel/drivers" -I"$DAIMOS_REPO/system/kernel/fs" \
        -I"$DAIMOS_REPO/system/kernel/mm" -I"$DAIMOS_REPO/system/kernel/modules" \
        -I"$DAIMOS_REPO/system/kernel/proc" -I"$DAIMOS_REPO/system/kernel/storage" \
        -I"$DAIMOS_REPO/userland/libc" -I"$PDP10_PREFIX/include" -S "$1" -o "$2"
}
assemble() {
    "$das" -F -C -O "$2" "$1"
}
compile "$here/guest-v1.c" "$WORK/guest-v1.s"
compile "$DAS_ROOT/das_overlay.c" "$WORK/loader-v1.s"
assemble "$DAIMOS_REPO/userland/libc/crt0.s" "$WORK/crt0.dobj"
if [ "${CPU_ONLY:-0}" = 1 ]; then
    assemble "$here/cpu-monitor-v1.s" "$WORK/cpu-monitor-v1.dobj"
    relax=
    set -- "$WORK/cpu-monitor-v1.dobj"
else
    for name in syscall syscall_helpers; do
        assemble "$DAIMOS_REPO/userland/libc/$name.s" "$WORK/$name.dobj"
    done
    relax=--daimos-uuo-relax
    set -- "$WORK/syscall.dobj" "$WORK/syscall_helpers.dobj"
fi
for name in a b; do
    compile "$here/overlay-$name-v1.c" "$WORK/overlay-$name-v1.s"
    printf '\n\t.entry overlay_%s_v1\n' "$name" >>"$WORK/overlay-$name-v1.s"
    assemble "$WORK/overlay-$name-v1.s" "$WORK/overlay-$name-v1.dobj"
done
assemble "$here/overlay-c-v1.s" "$WORK/overlay-c-v1.dobj"
assemble "$WORK/guest-v1.s" "$WORK/guest-v1.dobj"
assemble "$WORK/loader-v1.s" "$WORK/loader-v1.dobj"
link_resident() {
    output=$1
    manifest=$2
    shift 2
    "$dlink" $relax -b 020 -o "$WORK/$output.dxr" \
        -M "$WORK/$output.map" "$WORK/crt0.dobj" "$@" \
        "$WORK/guest-v1.dobj" \
        "$WORK/loader-v1.dobj" "$WORK/$manifest.dobj"
}
"${PDP10_PREFIX:?}/bin/ovlpack" --manifest-symbol das_overlay_manifest --window-symbol das_overlay_window --placeholder "$WORK/placeholder-v1.s" --count 3
assemble "$WORK/placeholder-v1.s" "$WORK/placeholder-v1.dobj"
link_resident resident-pre placeholder-v1 "$@"
"${PDP10_PREFIX:?}/bin/ovlpack" --manifest-symbol das_overlay_manifest --window-symbol das_overlay_window --stream-order 0,1,2 --capacity 7168 \
    --resident-map "$WORK/resident-pre.map" --resident-image "$WORK/resident-pre.dxr" \
    --dlink "$dlink" \
    --out "$WORK/bundle-v1" "$WORK/overlay-a-v1.dobj" "$WORK/overlay-b-v1.dobj" "$WORK/overlay-c-v1.dobj"
assemble "$WORK/bundle-v1/manifest.s" "$WORK/manifest-v1.dobj"
link_resident resident-v1 manifest-v1 "$@"
"${PDP10_PREFIX:?}/bin/ovlpack" --manifest-symbol das_overlay_manifest --window-symbol das_overlay_window --stream-order 0,1,2 --verify-bundle "$WORK/bundle-v1/DOVL" \
    --resident-map "$WORK/resident-pre.map" --resident-image "$WORK/resident-pre.dxr" \
    --final-map "$WORK/resident-v1.map" --final-image "$WORK/resident-v1.dxr"
"$PDP10_PREFIX/bin/dxrcheck" "$WORK/resident-v1.dxr"
