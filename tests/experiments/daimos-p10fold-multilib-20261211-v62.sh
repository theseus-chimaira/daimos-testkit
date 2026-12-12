#!/bin/sh
# Exercise actual selected archive members for each multilib separately.
set -eu
: "${PDP10_PREFIX:?}" "${V62_WORK:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
export V62_LINKER="$PDP10_PREFIX/bin/dlink"
work=$(mktemp -d "$TMPDIR/libgcc-v62-test.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
cat > "$work/link-v62.py" <<'PY'
#!/usr/bin/env python3
import os,sys,pathlib
args=sys.argv[1:]
assert args[-1].endswith('/libgcc.a')
assert args[-2].endswith(('/libc.a','/libp10c-v2.a'))
args[-2:]=pathlib.Path(os.environ['V62_MEMBERS']).read_text().splitlines()
if os.environ['V62_VARIANT']=='folded':
    args=['--fold-plan',os.environ['V62_PLAN']]+args
os.execv(os.environ['V62_LINKER'],[os.environ['V62_LINKER'],*args])
PY
chmod +x "$work/link-v62.py"
for multilib in base pdp6 base-raw72 pdp6-raw72; do
    d="$V62_WORK/$multilib"
    export V62_MEMBERS="$d/fixture-members.list" V62_PLAN="$d/fixture.fold"
    case $multilib in *raw72) set -- --gcc-extra -mlong-long-72bit;; *) set --;; esac
    for variant in explicit folded; do
        export V62_VARIANT=$variant
        for cpu in pdp6 ka10; do
            name="libgcc-v62-$multilib-$variant-$cpu"
            dest="$d/test-$variant-$cpu"
            PDP10_DLINK="$work/link-v62.py" "$PDP10_PREFIX/bin/p10run" --machine "$cpu" --mode deposit --exec-mode step --start 1000 --step-limit 1000000 --timeout 20 --workdir "$dest" --name "$name" --expect __test_exit=0 "$@" "$self/../validation/daimos-test-crt0-v1.s" "$d/check.s"
            cmp "$dest/$name.dxr" "$d/fixture-$variant.dxr"
        done
    done
done
