#!/bin/sh
# Native qsort: the same byte-array/callback cases for both compilers.
set -eu
: "$DAIMOS_REPO" "$PDP10_PREFIX"
if [ -z "$(printenv TMPDIR || :)" ]; then TMPDIR=$HOME/tmp; fi
export TMPDIR
export PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/qsort-pressure.XXXXXXXX")
echo "QSORT evidence: $work"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
ref="$base/../fixtures/native-c-reference/qsort.c"
src="$DAIMOS_REPO/userland/libc/qsort.s"
fixture="$base/daimos-qsort-pressure.c"
cc=$(printenv HOST_CC || printf cc)
printf '.bss\n.globl __test_exit\n__test_exit: .block 1\n' > "$work/exit.s"
for count in 2 3 36 37; do
    "$cc" -std=c99 -O2 -Wall -Wextra -Werror -fno-builtin \
        -Dqsort=daimos_qsort -DQSORT_COUNT="$count" \
        "$fixture" "$ref" -o "$work/host-$count"
    "$work/host-$count"
done
echo 'QSORT C reference: PASS'
for machine in pdp6 ka10; do
    emu=simh
    mode=go
    if [ "$machine" = pdp6 ]; then
        emu=aap
        mode=step
    fi
    for compiler in gcc kcc; do
        caller="$fixture"
        if [ "$compiler" = kcc ]; then
            (
                cd "$work"
                kcc -S -v=nostats -Pgnu99 -O -x="$machine" -m=gas \
                    -R="$machine-kcc" "$fixture"
            )
            caller="$work/$machine-kcc.s"
        fi
        name="$machine-$compiler"
        p10run --machine "$machine" --emulator "$emu" --mode deposit \
            --exec-mode "$mode" --step-limit 20000000 --timeout 180 \
            --workdir "$work/$name" --name "$name" --gcc-extra -Os \
            --expect __test_exit=0 --report "$work/$name.report" \
            "$base/daimos-test-crt0.s" "$work/exit.s" "$caller" "$src" \
            > "$work/$name.log" 2>&1 || { tail -30 "$work/$name.log"; exit 1; }
        echo "QSORT $name: PASS"
    done
done
