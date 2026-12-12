#!/bin/sh
# Exercise actual selected archive members for each multilib separately.
set -eu
: "${PDP10_PREFIX:?}" "${V63_WORK:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
export V63_LINKER="$PDP10_PREFIX/bin/dlink"
work=$(mktemp -d "$TMPDIR/libgcc-v63-test.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
cat > "$work/link-v63.py" <<'PY'
#!/usr/bin/env python3
import os,sys,pathlib
args=sys.argv[1:]
assert args[-1].endswith('/libgcc.a')
assert args[-2].endswith(('/libc.a','/libp10c-v2.a'))
args[-2:]=pathlib.Path(os.environ['V63_MEMBERS']).read_text().splitlines()
if os.environ['V63_VARIANT']=='folded':
    args=['--fold-plan',os.environ['V63_PLAN']]+args
os.execv(os.environ['V63_LINKER'],[os.environ['V63_LINKER'],*args])
PY
chmod +x "$work/link-v63.py"
for multilib in base pdp6 base-raw72 pdp6-raw72; do
    d="$V63_WORK/$multilib"
    export V63_MEMBERS="$d/fixture-members.list" V63_PLAN="$d/fixture.fold"
    case $multilib in *raw72) set -- --gcc-extra -mlong-long-72bit;; *) set --;; esac
    for variant in explicit folded; do
        export V63_VARIANT=$variant
        for cpu in pdp6 ka10; do
            name="libgcc-v63-$multilib-$variant-$cpu"
            dest="$d/test-$variant-$cpu"
            PDP10_DLINK="$work/link-v63.py" "$PDP10_PREFIX/bin/p10run" --machine "$cpu" --mode deposit --exec-mode step --start 1000 --step-limit 1000000 --timeout 20 --workdir "$dest" --name "$name" --expect __test_exit=0 "$@" "$self/../validation/daimos-test-crt0-v1.s" "$d/check.s"
            cmp "$dest/$name.dxr" "$d/fixture-runner-$variant.dxr"
        done
    done
done
