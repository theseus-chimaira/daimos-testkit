#!/bin/sh
# Native two-pool occupancy model of the current production allocator.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-heap-model.XXXXXXXX")
echo "Heap occupancy model evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for dir in boot core drivers fs mm modules proc storage; do
    incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"
done
for compiler in gcc kcc; do
    case "$compiler" in
        gcc) cc=${PDP10_GCC:-$PDP10_PREFIX/bin/pdp10-dec-none-gcc}; flags='-std=gnu99 -Os -march=pdp6 -mcpu=pdp6';;
        kcc) cc=$PDP10_PREFIX/bin/kcc; flags='-Pgnu99 -O -x=pdp6 -m=gas';;
    esac
    for profile in standard history minimal; do
        # The existing profile policy admits GCC only for minimal.
        [ "$compiler:$profile" != kcc:minimal ] || continue
        case "$profile" in
            standard) defs='-DDSH_MINIMAL_PROFILE=0 -DDSH_ENABLE_HISTORY=0';;
            history) defs='-DDSH_MINIMAL_PROFILE=0 -DDSH_ENABLE_HISTORY=1';;
            minimal) defs='-DDSH_MINIMAL_PROFILE=1 -DDSH_ENABLE_HISTORY=0';;
        esac
        cell=$compiler-$profile
        "$cc" $flags $defs $incs -S "$base/daimos-dsh-heap-model.c" -o "$w/$cell.s"
        for emu in simh aap; do
            name=$cell-$emu
            p10run --machine pdp6 --emulator "$emu" --mode deposit \
                --exec-mode step --step-limit 15000000 --timeout 120 \
                --workdir "$w/$name" --name heap_model --expect __test_exit=0 \
                --examine heap_peak_words --examine heap_refusals \
                "$base/daimos-test-crt0.s" "$w/$cell.s" \
                >"$w/$name.log" 2>&1 || { tail -30 "$w/$name.log"; exit 1; }
            echo "$name: 640 mixed operations and reserve/BRK checks PASS"
        done
    done
done
