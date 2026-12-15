#!/bin/sh
set -eu
native_ref=$(CDPATH= cd -- "$(dirname "$0")/../fixtures/native-c-reference" && pwd)
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH=$PDP10_PREFIX/bin:$PATH
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/s6-getopt-test-v127.XXXXXX")
echo "SIXBIT option scanner evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
lib=$DAIMOS_REPO/userland/libc
incs="-I$lib -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
cc -std=c99 -O2 -Wall -Wextra -Werror $incs "$base/daimos-s6-getopt-20261208-v127.c" "$native_ref/s6_getopt.c" -o "$w/host"
"$w/host"
echo 'host scanner 23 cases PASS'
for compiler in gcc kcc; do
    if [ "$compiler" = gcc ]; then cc=$PDP10_PREFIX/bin/pdp10-dec-none-gcc; flags='-std=gnu99 -Os -march=pdp6 -mcpu=pdp6'; else cc=kcc; flags='-Pgnu99 -O -x=pdp6 -m=gas'; fi
    "$cc" $flags $incs -S "$base/daimos-s6-getopt-20261208-v127.c" -o "$w/test-$compiler.s"
    "$cc" $flags $incs -S "$native_ref/s6_getopt.c" -o "$w/lib-$compiler.s"
    for variant in c asm; do
        impl=$lib/s6_getopt.s
        [ "$variant" != c ] || impl=$w/lib-$compiler.s
        for emu in simh aap; do
            name=$compiler-$variant-$emu
            p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode step --step-limit 5000000 --timeout 40 --workdir "$w/$name" --name s6_getopt_v127 --expect __test_exit=0 "$base/daimos-test-crt0.s" "$w/test-$compiler.s" "$impl" > "$w/$name.log" 2>&1 || { tail -30 "$w/$name.log"; exit 1; }
            echo "$compiler $variant $emu scanner 23 cases PASS"
        done
    done
done
