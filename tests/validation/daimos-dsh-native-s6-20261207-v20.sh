#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-native-s6-test-v20.XXXXXX")
echo "Packed native primitive evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for dir in boot core drivers fs mm modules proc storage; do
    incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"
done
"$DSH_GCC" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $incs -S "$base/daimos-dsh-native-s6-20261207-v20.c" -o "$w/probe.s"
printf '.bss\n.globl __test_exit\n__test_exit: .block 1\n' > "$w/exit.s"
for variant in portable native; do
    flags=
    set --
    if [ "$variant" = native ]; then flags=-DDSH_NATIVE_S6; set -- "$DAIMOS_REPO/userland/dsh/dsh_s6_pdp6_v20.s"; fi
    "$DSH_GCC" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $flags $incs -S "$DAIMOS_REPO/userland/dsh/dsh_s6.c" -o "$w/s6-$variant.s"
    for emu in simh aap; do
        mode=step
        [ "$emu" != simh ] || mode=go
        p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode "$mode" --step-limit 4000000 --timeout 90 --workdir "$w/$variant-$emu" --name dsh_native_s6_v20 --expect __test_exit=0 "$base/daimos-test-crt0-v1.s" "$w/exit.s" "$w/probe.s" "$w/s6-$variant.s" "$@" > "$w/$variant-$emu.log" 2>&1 || { tail -45 "$w/$variant-$emu.log"; exit 1; }
        echo "DSH $variant primitives GCC $emu: PASS"
    done
done
