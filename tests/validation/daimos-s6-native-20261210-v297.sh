#!/bin/sh
# Reuse V127 scanner expectations and the native testkit runner.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/s6-native-v297.XXXXXX")
echo "V297 evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
lib=$DAIMOS_REPO/userland/libc
incs="-I$lib -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
cc -std=c99 -O2 -Wall -Wextra -Werror $incs "$base/daimos-s6-truncate-20261210-v297.c" "$lib/u_s6_truncate_v297.c" -o "$w/host"
"$w/host"
echo 'host C truncation: 408 cases PASS'
for name in getopt truncate; do
    case "$name" in
        getopt) testfile=$base/daimos-s6-getopt-20261208-v127.c; native=$lib/s6_getopt_pdp6_v297.s; reference=$lib/s6_getopt-v1.c; count=23;;
        truncate) testfile=$base/daimos-s6-truncate-20261210-v297.c; native=$lib/u_s6_truncate_pdp6_v297.s; reference=$lib/u_s6_truncate_v297.c; count=408;;
    esac
    gcc=$PDP10_PREFIX/bin/pdp10-dec-none-gcc
    "$gcc" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $incs -S "$testfile" -o "$w/$name-test.s"
    "$gcc" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $incs -S "$reference" -o "$w/$name-ref.s"
    for variant in c asm; do
        impl=$native
        [ "$variant" != c ] || impl=$w/$name-ref.s
        for emu in simh aap; do
            p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode step --step-limit 15000000 --timeout 120 --workdir "$w/$name-$variant-$emu" --name s6_native_v297 --expect __test_exit=0 "$base/daimos-test-crt0-v1.s" "$w/$name-test.s" "$impl" > "$w/$name-$variant-$emu.log" 2>&1 || { tail -30 "$w/$name-$variant-$emu.log"; exit 1; }
            echo "$name $variant $emu: $count cases PASS"
        done
    done
done
