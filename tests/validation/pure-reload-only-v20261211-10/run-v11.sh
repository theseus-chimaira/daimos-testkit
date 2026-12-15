#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}"
PDP10_PREFIX=${PDP10_PREFIX:-$HOME/cross}
export TMPDIR="${TMPDIR:-$HOME/tmp}" PDP10_PREFIX
export PATH="$PDP10_PREFIX/bin:$PATH"
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
base=$(dirname "$here")
src="$DAIMOS_REPO/system/kernel"
work=$(mktemp -d "$TMPDIR/pure-reload-native-v20261211-11.XXXXXX")
echo "Evidence: $work"
inc="-I$src/proc -I$src/core -I$src/mm -I$src/fs -I$src/storage -I$src/modules -I$src/drivers -I$PDP10_PREFIX/include -I$base/pure-ram-lifecycle -I$base/pure-ram-registryfree -I$base/pure-ram-inplace -I$base/pure-ram-prefix"
flag=-DDAIMOS_TEST_RELOAD_V11=1
python3 - "$src/proc/proc_pure_ram.c" "$work/reload-availability.h" <<'PYHELPER'
from pathlib import Path
import sys
s=Path(sys.argv[1]).read_text()
a=s.index('extern kword_t *dtfs_media_base')
b=s.index('\nint\nproc_pure_ram_drop_v1381',a)
Path(sys.argv[2]).write_text(s[a:b])
PYHELPER
inc="$inc -I$work"
{
    printf '#define DAIMOS_TEST_PURE_ROLLBACK_V1395 1\n'
    cat "$base/pure-ram-prefix/test-prefix.c" "$here/test-v10.c"
} > "$work/test.c"
for compiler in kcc gcc; do
    case "$compiler" in
      kcc) cc="$PDP10_PREFIX/bin/kcc"; opts="-Pgnu99 -O -x=pdp6 -m=gas";;
      gcc) cc="$PDP10_PREFIX/bin/pdp10-dec-none-gcc"; opts="-std=gnu99 -Os -march=pdp6 -mcpu=pdp6";;
    esac
    out="$work/$compiler"
    mkdir -p "$out"
    "$cc" $opts $inc $flag -DDAIMOS_SWAPLESS_PURE_RAM=1 -S "$src/proc/proc_pure_ram.c" -o "$out/drop.s"
    "$cc" $opts $inc -DDAIMOS_SWAPLESS_PREFIX=1 -S "$src/proc/proc_pure_restore.c" -o "$out/prefix.s"
    "$cc" $opts $inc $flag -DDAIMOS_PURE_FULL=1 -S "$src/proc/proc_pure_ram_restore.c" -o "$out/full.s"
    "$cc" $opts $inc $flag -S "$here/reload-v11.c" -o "$out/zero.s"
    "$cc" $opts $inc $flag -S "$work/test.c" -o "$out/test.s"
    # Same native fixture CRT and real MM range/rebase and mode ASM.
    p10run --machine pdp6 --mode deposit --exec-mode go --start 1000 \
        --timeout 30 --workdir "$out/guest" --name pure-reload-only-v11 \
        --expect __test_exit=0 "$base/daimos-test-crt0.s" \
        "$out/drop.s" "$out/prefix.s" "$out/full.s" "$out/zero.s" \
        "$src/mm/mm_pure_rebase.s" "$src/mm/mm_pure_expand.s" \
        "$src/proc/proc_storage_runtime.s" "$src/drivers/device_state.s" \
        "$out/test.s"
    echo "$compiler: reload-only lifecycle PASS"
done
