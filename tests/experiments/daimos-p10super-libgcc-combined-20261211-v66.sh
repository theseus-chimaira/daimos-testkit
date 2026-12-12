#!/bin/sh
# Replay all four combined-link variants against the exact V66 images.
set -eu
: "${PDP10_PREFIX:?}" "${V66_WORK:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
export V66_LINKER="$PDP10_PREFIX/bin/dlink"
work=$(mktemp -d "$TMPDIR/libgcc-v66-test.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
cat > "$work/link-v66.py" <<'PY'
#!/usr/bin/env python3
import os,sys,pathlib
args=sys.argv[1:]
assert args[-1].endswith('/libgcc.a')
assert args[-2].endswith(('/libc.a','/libp10c-v2.a'))
args[-2:]=pathlib.Path(os.environ['V66_MEMBERS']).read_text().splitlines()
if os.environ['V66_MODE']=='folded':
    args=['--fold-plan',os.environ['V66_PLAN']]+args
os.execv(os.environ['V66_LINKER'],[os.environ['V66_LINKER'],*args])
PY
chmod +x "$work/link-v66.py"
for multilib in pdp6 pdp6-raw72; do
    d="$V66_WORK/$multilib"
    case $multilib in *raw72) set -- --gcc-extra -mlong-long-72bit;; *) set --;; esac
    for variant in ${V66_VARIANTS:-reference candidate foldaware}; do
        export V66_MEMBERS="$d/$variant.list" V66_PLAN="$d/$variant.fold"
        for mode in plain folded; do
            export V66_MODE=$mode
            for cpu in pdp6 ka10; do
                name="libgcc-v66-$multilib-$variant-$mode-$cpu"
                dest="$d/test-$variant-$mode-$cpu"
                PDP10_DLINK="$work/link-v66.py" "$PDP10_PREFIX/bin/p10run" --machine "$cpu" --mode deposit --exec-mode step --start 1000 --step-limit 4000000 --timeout 40 --workdir "$dest" --name "$name" --expect __test_exit=0 "$@" "$self/../validation/daimos-test-crt0-v1.s" "$d/convert.s" "$d/add.s" "$d/single.s" "$d/counters.s" "$d/main.s"
                cmp "$dest/$name.dxr" "$d/fixture-$variant-$mode.dxr"
            done
        done
    done
done
