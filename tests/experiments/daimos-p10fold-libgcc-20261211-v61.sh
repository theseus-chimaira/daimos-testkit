#!/bin/sh
# Replay only the PDP-6 libgcc members selected by the normal archive link.
set -eu
: "${PDP10_PREFIX:?}" "${V61_WORK:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
export V61_LINKER="$PDP10_PREFIX/bin/dlink"
export V61_MEMBERS="$V61_WORK/fixture-members.list" V61_PLAN="$V61_WORK/fixture.fold"
work=$(mktemp -d "$TMPDIR/libgcc-v61-test.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
cat > "$work/link-v61.py" <<'PY'
#!/usr/bin/env python3
import os,sys,pathlib
args=sys.argv[1:]
assert args[-1].endswith('/libgcc.a') and args[-2].endswith('/libc.a')
args[-2:]=pathlib.Path(os.environ['V61_MEMBERS']).read_text().splitlines()
if os.environ['V61_VARIANT']=='folded':
    args=['--fold-plan',os.environ['V61_PLAN']]+args
os.execv(os.environ['V61_LINKER'],[os.environ['V61_LINKER'],*args])
PY
chmod +x "$work/link-v61.py"
"$PDP10_PREFIX/bin/pdp10-dec-none-gcc" -std=gnu99 -Os -fno-builtin -march=pdp6 -mcpu=pdp6 -S "$self/daimos-p10fold-libgcc-20261211-v61.c" -o "$work/check-v61.s"
for variant in explicit folded; do
    export V61_VARIANT=$variant
    for cpu in pdp6 ka10; do
        name="libgcc-v61-$variant-$cpu"
        dest="$V61_WORK/$variant-$cpu"
        PDP10_DLINK="$work/link-v61.py" "$PDP10_PREFIX/bin/p10run" --machine "$cpu" --mode deposit --exec-mode step --start 1000 --step-limit 1000000 --timeout 20 --workdir "$dest" --name "$name" --expect __test_exit=0 "$self/../validation/daimos-test-crt0-v1.s" "$work/check-v61.s"
        cmp "$dest/$name.dxr" "$V61_WORK/fixture-$variant.dxr"
    done
done
