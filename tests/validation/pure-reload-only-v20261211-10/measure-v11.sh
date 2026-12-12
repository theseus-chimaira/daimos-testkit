#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}"
: "${KCORE_MAP:?}"
PDP10_PREFIX=${PDP10_PREFIX:-$HOME/cross}
export TMPDIR="${TMPDIR:-$HOME/tmp}" PDP10_PREFIX
export PATH="$PDP10_PREFIX/bin:$PATH"
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
src="$DAIMOS_REPO/system/kernel"
work=$(mktemp -d "$TMPDIR/pure-reload-only-v20261211-11.XXXXXX")
echo "Evidence: $work"
python3 - "$src" "$work" <<'PY'
from pathlib import Path
import sys
src, w=map(Path,sys.argv[1:])
s=(src/'proc/proc_pure_ram_v1381.c').read_text()
a=s.index('extern kword_t *dtfs_media_base')
b=s.index('\nint\nproc_pure_ram_drop_v1381',a)
(w/'reload-availability.h').write_text(s[a:b])
s=(src/'mm/mm_pure_rebase_v1381.s').read_text()
a=s.index('        .globl mm_pure_range_v1922')
(w/'geometry.s').write_text('        .text\n        .globl mm_extents\n        .globl mm_extent_count\n'+s[a:])
s=(src/'proc/exec_image_common_v1386.s').read_text()
s=s.replace('        .globl exec_image_prefix_backing_v1386\n','')
a=s.index('        jumpe   013,ei_apply_full_v1386')
b=s.index('ei_apply_full_v1386:',a)
s=s[:a]+'        jumpn   013,ei_apply_bad_v1386\n'+s[b:]
s=s.replace('ei_apply_unsupported_v1386:\n        movni   1,2\n        jrst    ei_apply_return_v1386\n','')
s=s.replace('exec_image_prefix_backing_v1386:\n        setz    0,                     ; bounded by the MM prefix claim\n','')
s=s.replace('        jumpn   013,ei_bridge_apply_v1391\n','')
(w/'image.s').write_text(s)
PY
inc="-I$src/proc -I$src/core -I$src/mm -I$src/fs -I$src/storage -I$src/modules -I$src/drivers -I$PDP10_PREFIX/include -I$work"
das -F -C -O "$work/geometry.dobj" "$work/geometry.s"
das -F -C -O "$work/image.dobj" "$work/image.s"
for compiler in gcc kcc; do
    case "$compiler" in
      gcc) cc=pdp10-dec-none-gcc; opts="-std=gnu99 -Os -march=pdp6 -mcpu=pdp6";;
      kcc) cc=kcc; opts="-Pgnu99 -O -x=pdp6 -m=gas";;
    esac
    "$cc" $opts $inc -S "$here/reload-v11.c" -o "$work/reload-$compiler.s"
    das -F -C -O "$work/reload-$compiler.dobj" "$work/reload-$compiler.s"
    set -- "$work/reload-$compiler.dobj" "$work/geometry.dobj" "$work/image.dobj"
    p10fold -m 20 -P "$work/pure-$compiler.fold" "$@" >/dev/null
    dlink -b 0 -A "$KCORE_MAP" --fold-plan "$work/pure-$compiler.fold" \
      -o "$work/pure-$compiler.dxr" -M "$work/pure-$compiler.map" \
      -R "$work/pure-$compiler.dobj" -N proc_pure_mres_package_v1612 \
      -X proc_pure_mres_reclaim_v1612 -X proc_pure_mres_service_v1612 \
      -X pdp6_pure_detach_v1609 "$@"
    echo "$compiler"
    dxrcheck "$work/pure-$compiler.dxr"
done
