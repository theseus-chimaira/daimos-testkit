#!/bin/sh
# Test the exact source-bound single conversion helpers in both integer ABIs.
set -eu
: "${PDP10_PREFIX:?}" "${V64_WORK:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
export V64_LINKER="$PDP10_PREFIX/bin/dlink"
work=$(mktemp -d "$TMPDIR/libgcc-v64-test.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
cat > "$work/link-v64.py" <<'PY'
#!/usr/bin/env python3
import os,sys,pathlib
args=sys.argv[1:]
assert args[-1].endswith('/libgcc.a')
assert args[-2].endswith(('/libc.a','/libp10c-v2.a'))
args[-2:]=pathlib.Path(os.environ['V64_MEMBERS']).read_text().splitlines()
os.execv(os.environ['V64_LINKER'],[os.environ['V64_LINKER'],*args])
PY
chmod +x "$work/link-v64.py"
for multilib in pdp6 pdp6-raw72; do
    d="$V64_WORK/$multilib"
    case $multilib in *raw72) set -- --gcc-extra -mlong-long-72bit;; *) set --;; esac
    for variant in reference candidate; do
        export V64_MEMBERS="$d/$variant.list"
        for cpu in pdp6 ka10; do
            name="libgcc-v64-sf-$multilib-$variant-$cpu"
            dest="$d/test-$variant-$cpu"
            PDP10_DLINK="$work/link-v64.py" "$PDP10_PREFIX/bin/p10run" --machine "$cpu" --mode deposit --exec-mode step --start 1000 --step-limit 1000000 --timeout 20 --workdir "$dest" --name "$name" --expect __test_exit=0 "$@" "$self/../validation/daimos-test-crt0-v1.s" "$d/check.s"
            cmp "$dest/$name.dxr" "$d/fixture-$variant.dxr"
        done
    done
done
