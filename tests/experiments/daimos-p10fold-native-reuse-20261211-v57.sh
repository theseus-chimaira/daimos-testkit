#!/bin/sh
# Link the exact V57 DOBJ inputs in the standalone CPU fixture.
set -eu
: "${PDP10_PREFIX:?}" "${V57_WORK:?}" "${DAIMOS_REPO:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
validation="$self/../validation"
root=$DAIMOS_REPO
incs="-I$root/userland/toolchain -I$root/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$root/system/kernel/$d"; done
work=$(mktemp -d "$TMPDIR/p10fold-native-v57-test.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
export V57_INPUTS="$work/inputs" V57_LINKER="$PDP10_PREFIX/bin/dlink"
# Omit production main, CRT and syscall veneers; the fixture provides these.
grep -E '/(gcc_startup|u|active-dobj-reuse-v53|stdlib|memcpy|memset-v1|strlen-v1|strcmp-v1|strcpy-v2)\.dobj$' "$V57_WORK/dlink.list" > "$V57_INPUTS"
cat > "$work/link-v57.py" <<'PY'
#!/usr/bin/env python3
import os,sys,pathlib
args=sys.argv[1:]
inputs=pathlib.Path(os.environ['V57_INPUTS']).read_text().splitlines()
if os.environ['V57_VARIANT']!='reference':
    args=['--fold-plan',os.environ['V57_PLAN']]+args
args[-1:-1]=inputs
os.execv(os.environ['V57_LINKER'],[os.environ['V57_LINKER'],*args])
PY
chmod +x "$work/link-v57.py"
"$PDP10_PREFIX/bin/pdp10-dec-none-gcc" -std=gnu99 -Os -fno-builtin -march=pdp6 -mcpu=pdp6 $incs -S "$self/daimos-p10fold-native-reuse-20261211-v57.c" -o "$work/check.s"
for variant in reference greedy exact; do
    export V57_VARIANT=$variant
    case "$variant" in reference|greedy) export V57_PLAN="$V57_WORK/dlink-1.fold";; exact) export V57_PLAN="$V57_WORK/dlink-1.exact";; esac
    for cpu in pdp6 ka10; do
        PDP10_DLINK="$work/link-v57.py" "$PDP10_PREFIX/bin/p10run" --machine "$cpu" --mode deposit --exec-mode step --start 1000 --step-limit 1000000 --timeout 20 --workdir "$work/$variant-$cpu" --name "native-reuse-v57-$variant-$cpu" --expect __test_exit=0 "$validation/daimos-test-crt0-v1.s" "$work/check.s"
    done
done
