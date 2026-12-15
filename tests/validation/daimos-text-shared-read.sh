#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
DSH_GCC=${DSH_GCC:-$PDP10_PREFIX/bin/pdp10-dec-none-gcc}
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/text-shared-read.XXXXXX")
echo "Shared reader evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
for cc in gcc kcc; do
    if [ "$cc" = gcc ]; then c="$DSH_GCC"; flags='-std=gnu99 -Os -march=pdp6 -mcpu=pdp6'; else c=kcc; flags='-Pgnu99 -O -x=pdp6 -m=gas'; fi
    # The direct implementation exports only the shared descriptor API.
    # The full implementation additionally covers buffered/counted reads.
    for variant in full direct; do
        define=
        source=text.c
        if [ "$variant" = direct ]; then
            define=-DTEXT_DIRECT_ONLY
            source=text_direct.c
        fi
        "$c" $flags $define $incs -S "$base/daimos-text-shared-read.c" -o "$w/$cc-$variant-test.s"
        "$c" $flags -DU_LIBC_PACKED_ONLY $incs -S "$DAIMOS_REPO/userland/libc/$source" -o "$w/$cc-$variant-text.s"
        for emu in simh aap; do
            mode=go; [ "$emu" != aap ] || mode=step
            name=$cc-$variant-$emu
            p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode "$mode" --step-limit 15000000 --timeout 120 --workdir "$w/$name" --name shared_read --expect __test_exit=0 "$base/daimos-test-crt0.s" "$w/$cc-$variant-test.s" "$w/$cc-$variant-text.s" > "$w/$name.log" 2>&1 || { tail -30 "$w/$name.log"; exit 1; }
            echo "$name PASS"
        done
    done
done
