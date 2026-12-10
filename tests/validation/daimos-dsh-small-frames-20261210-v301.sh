#!/bin/sh
# V301: reuse the independent V132 ABI caller, not a new verifier.
set -eu
: "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-small-frames-v301.XXXXXX")
echo "V301 frame evidence: $w"
k=${PDP10_TESTKIT:-$HOME/git/pdp10-testkit}
share=${P10FRAME_V301:-$HOME/git/daimos-tools/research/p10super-v301/frame-extend-v301.py}
gcc=$PDP10_PREFIX/bin/pdp10-dec-none-gcc
python3 - "$w" "$k" <<'PY'
from pathlib import Path
import runpy,sys
w,k=map(Path,sys.argv[1:]);sys.dont_write_bytecode=True
(w/'caller.s').write_text(runpy.run_path(str(k/'tools/test-gcc-pdp6-pop-frame-v132.py'))['caller']())
PY
for opt in Os O2; do
    "$gcc" -march=pdp6 -mcpu=pdp6 -"$opt" -S "$k/tests/semantic/regression/gcc-pdp6-pop-frame-v132.c" -o "$w/$opt-base.s"
    python3 - "$share" "$w" "$opt" <<'PY'
from pathlib import Path
import runpy,sys
p,w,opt=sys.argv[1:];w=Path(w);sys.dont_write_bytecode=True
m=runpy.run_path(p);s=(w/(opt+'-base.s')).read_text();t,edits=m['rewrite'](s,'all')
want={('push',1),('push',2),('push',3)} if opt=='Os' else {('fixed',2),('fixed',3)}
assert want.issubset({(e[4],e[5]) for e in edits})
(w/(opt+'-shared.s')).write_text(t);(w/'helpers.s').write_text(m['helper']('all'))
PY
    for v in base shared; do
        set -- "$w/$opt-$v.s"; [ "$v" != shared ] || set -- "$@" "$w/helpers.s"
        for emu in simh aap; do
            dir="$w/$opt-$v-$emu"
            p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode step --step-limit 1000000 --timeout 40 --workdir "$dir" --name frames-v301 --expect __test_exit=0 --expect fail_id=0 "$k/support/crt0-upstream-v1.s" "$w/caller.s" "$@" > "$dir.log" 2>&1 || { tail -30 "$dir.log"; exit 1; }
            echo "$opt $v $emu PASS"
        done
    done
done
