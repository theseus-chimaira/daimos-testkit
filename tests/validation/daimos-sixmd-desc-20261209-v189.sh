#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/sixmd-desc-tests-v189.XXXXXXXX")
echo "Descriptor evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
# The private candidate can be tested before source integration.
source=${SIXMD_SOURCE_V189:-$DAIMOS_REPO}
lib="$source/userland/libhelp"
shared="${PDP10_TOOLS_REPO:-$source/../daimos-tools}"
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror -I"$lib" -I"$shared" "${PDP10_TOOLS_REPO:-$source/../daimos-tools}/sixmd-check.c" "$shared/sixmd-desc.c" -o "$w/check"
python3 "$base/daimos-sixmd-desc-20261209-v189.py" "$w" "$w/check"
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror -I"$w" -I"$lib" -I"$shared" "$base/daimos-sixmd-desc-20261209-v189.c" "$shared/sixmd-desc.c" -o "$w/host"
"$w/host"
echo 'host decoder PASS'
for compiler in gcc kcc; do
    if [ "$compiler" = gcc ]; then cc="$DSH_GCC"; flags='-std=gnu99 -Os -march=pdp6 -mcpu=pdp6'; else cc=kcc; flags='-Pgnu99 -O -x=pdp6 -m=gas'; fi
    for s in "$base/daimos-sixmd-desc-20261209-v189.c"; do
        "$cc" $flags -I"$w" -I"$lib" -I"$shared" -S "$s" -o "$w/$compiler-$(basename "$s" .c).s"
    done
    for emu in simh aap; do
        mode=go; [ "$emu" != aap ] || mode=step
        p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode "$mode" --step-limit 15000000 --timeout 120 --workdir "$w/$compiler-$emu" --name sixmd_desc_v189 --expect __test_exit=0 "$base/daimos-test-crt0.s" "$w/$compiler-"*.s "$lib/sixmd-desc.s" "$DAIMOS_REPO/userland/libc/s6_digit.s" > "$w/$compiler-$emu.log" 2>&1 || { tail -30 "$w/$compiler-$emu.log"; exit 1; }
        echo "$compiler $emu PASS"
    done
done
