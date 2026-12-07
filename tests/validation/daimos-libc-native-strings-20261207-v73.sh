#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/libc-native-strings-tests-v73.XXXXXX")
echo "Native strings evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
lib="$DAIMOS_REPO/userland/libc"
incs="-I$lib -I$PDP10_PREFIX/include"
for dir in boot core drivers fs mm modules proc storage; do
    incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"
done
failed=0
for compiler in gcc kcc; do
    if [ "$compiler" = gcc ]; then
        cc="$DSH_GCC"; flags="-std=gnu99 -fno-builtin -Os -march=pdp6 -mcpu=pdp6"
    else
        cc=kcc; flags="-Pgnu99 -O -x=pdp6 -m=gas"
    fi
    for emu in simh aap; do
        mode=go; extra=""
        if [ "$emu" = aap ]; then
            mode=step; extra=-DSTRING_CURATED
            # The full KCC curated matrix exceeded AAP's wall limit.
            # Keep all 16 alignments and boundary tests in a smaller cell.
            [ "$compiler" != kcc ] || extra=-DSTRING_CURATED_SMALL
        fi
        "$cc" $flags $incs $extra -S "$base/daimos-libc-native-strings-20261207-v73.c" -o "$w/test-$compiler-$emu.s"
        p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode "$mode" --step-limit 150000000 --timeout 120 --workdir "$w/$compiler-$emu" --name libc_native_strings_v73 --expect __test_exit=0 "$base/daimos-test-crt0-v1.s" "$w/test-$compiler-$emu.s" "$lib/strcpy-v2.s" "$lib/strncpy-v2.s" "$lib/strcat-v2.s" "$lib/strncat-v2.s" "$lib/strchr-v1.s" "$lib/strrchr-v1.s" "$lib/strcspn-v1.s" "$lib/strtok-v1.s" > "$w/$compiler-$emu.log" 2>&1 && echo "Native strings $compiler $emu PASS" || { tail -30 "$w/$compiler-$emu.log"; failed=1; }
    done
done
exit "$failed"
