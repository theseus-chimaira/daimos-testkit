#!/bin/sh
set -eu
s6_test_source=$(CDPATH= cd -- "$(dirname "$0")/../fixtures/native-c-reference" && pwd)/dsh_s6_test.c
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-compact-argv-test-v25.XXXXXX")
echo "Compact argv evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for dir in boot core drivers fs mm modules proc storage; do
    incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"
done
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror $incs "$base/daimos-dsh-compact-argv-20261207-v25.c" "$s6_test_source" "$base/daimos-dsh-compact-argv-reference-20261207-v25.c" -o "$w/host"
"$w/host"
echo 'Compact argv host: PASS'
"$DSH_GCC" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $incs -S "$base/daimos-dsh-compact-argv-20261207-v25.c" -o "$w/probe.s"
printf '.bss\n.globl __test_exit\n__test_exit: .block 1\n' > "$w/exit.s"
for variant in portable native; do
    flags=
    set --
    if [ "$variant" = native ]; then flags=-DDSH_NATIVE_S6; set -- "$DAIMOS_REPO/userland/dsh/dsh_s6_pdp6.s" "$base/daimos-dsh-compact-argv-reference-20261207-v25.s"; else
        "$DSH_GCC" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $incs -S "$base/daimos-dsh-compact-argv-reference-20261207-v25.c" -o "$w/ref.s"
        set -- "$w/ref.s"
    fi
    "$DSH_GCC" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $flags $incs -S "$s6_test_source" -o "$w/s6-$variant.s"
    for emu in simh aap; do
        mode=step
        probe="$w/probe.s"
        if [ "$emu" = simh ]; then mode=go; else
            probe="$w/probe-aap.s"
            "$DSH_GCC" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 -DDSH_TEST_AAP_BOUNDARIES $incs -S "$base/daimos-dsh-compact-argv-20261207-v25.c" -o "$probe"
        fi
        p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode "$mode" --step-limit 30000000 --timeout 180 --workdir "$w/$variant-$emu" --name dsh_compact_argv_v25 --expect __test_exit=0 "$base/daimos-test-crt0.s" "$w/exit.s" "$probe" "$w/s6-$variant.s" "$@" > "$w/$variant-$emu.log" 2>&1 || { tail -45 "$w/$variant-$emu.log"; exit 1; }
        echo "DSH $variant primitives GCC $emu: PASS"
    done
done
