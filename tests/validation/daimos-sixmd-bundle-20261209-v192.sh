#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/sixmd-bundle-tests-v192.XXXXXXXX")
echo "Bundle evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
source=${SIXMD_SOURCE_V192:-$DAIMOS_REPO}; lib="$source/userland/libhelp"
shared="${PDP10_TOOLS_REPO:-$source/../daimos-tools}"
incs="-I$DAIMOS_REPO/userland/libc -I$w -I$lib -I$shared -I$PDP10_PREFIX/include"
for d in "$DAIMOS_REPO/system/kernel/"*; do [ ! -d "$d" ] || incs="$incs -I$d"; done
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror -I"$lib" -I"$shared" "${PDP10_TOOLS_REPO:-$source/../daimos-tools}/sixmd-check.c" "$shared/sixmd-desc.c" -o "$w/check"
python3 "$base/daimos-sixmd-bundle-20261209-v192.py" "$w" "$w/check"
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror $incs "$base/daimos-sixmd-bundle-20261209-v192.c" "$shared/sixmd-desc.c" "$lib/sixmd-bundle.c" -o "$w/host"
"$w/host"
echo 'host lookup PASS'
for compiler in gcc kcc; do
    if [ "$compiler" = gcc ]; then cc="$DSH_GCC"; flags='-std=gnu99 -Os -march=pdp6 -mcpu=pdp6'; else cc=kcc; flags='-Pgnu99 -O -x=pdp6 -m=gas'; fi
    for s in "$base/daimos-sixmd-bundle-20261209-v192.c"; do
        "$cc" $flags $incs -S "$s" -o "$w/$compiler-$(basename "$s" .c).s"
    done
    for emu in simh aap; do
        mode=go; [ "$emu" != aap ] || mode=step
        p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode "$mode" --step-limit 15000000 --timeout 120 --workdir "$w/$compiler-$emu" --name sixmd_bundle_v192 --expect __test_exit=0 "$base/daimos-test-crt0.s" "$w/$compiler-"*.s "$lib/sixmd-desc.s" "$DAIMOS_REPO/userland/libc/s6_digit.s" "$lib/sixmd-bundle.s" > "$w/$compiler-$emu.log" 2>&1 || { tail -30 "$w/$compiler-$emu.log"; exit 1; }
        echo "$compiler $emu PASS"
    done
done
