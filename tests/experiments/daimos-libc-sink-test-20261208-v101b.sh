#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-sink-test-v101b.XXXXXX")
echo "Sink evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$w -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
for v in old new; do
    src="$DAIMOS_REPO/userland/libc/u.c"
    [ "$v" != new ] || src="$base/daimos-libc-sink-20261208-v101b.c"
    sed '/^#ifndef U_LIBC_NATIVE_OUTPUT/,$d' "$src" > "$w/sink-v101.inc"
    for cc in gcc kcc; do
        if [ "$cc" = gcc ]; then c="$DSH_GCC"; flags='-std=gnu99 -Os -march=pdp6 -mcpu=pdp6'; else c=kcc; flags='-Pgnu99 -O -x=pdp6 -m=gas'; fi
        "$c" $flags $incs -S "$base/daimos-libc-sink-test-20261208-v101.c" -o "$w/$cc-$v.s"
        for emu in simh aap; do
            mode=go; [ "$emu" != aap ] || mode=step
            dir="$w/$cc-$v-$emu"
            p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode "$mode" --step-limit 15000000 --start 1000 --timeout 120 --workdir "$dir" --name sink_v101b --expect __test_exit=0 "$base/../validation/daimos-test-crt0-v1.s" "$w/$cc-$v.s" > "$dir.log" 2>&1 || { tail -30 "$dir.log"; exit 1; }
            echo "$cc $v $emu PASS"
            if [ "$emu" = aap ]; then grep '^P10RUN_STOP_V1' "$dir/sink_v101b.report.txt"; fi
        done
    done
done
