#!/bin/sh
# V301: reuse the independent V132 ABI caller, not a new verifier.
set -eu
: "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-small-frames-v301.XXXXXX")
echo "V301 frame evidence: $w"
k=${PDP10_TESTKIT:-$HOME/git/pdp10-testkit}
share=${P10FRAME_V301:-${DAIMOS_REPO:-$HOME/git/DAIMOS}/tools/host/p10frame-extend-v301.py}
gcc=$PDP10_PREFIX/bin/pdp10-dec-none-gcc
python3 - "$w" "$k" <<'PY'
from pathlib import Path
import runpy,sys
w,k=map(Path,sys.argv[1:]);sys.dont_write_bytecode=True
(w/'caller.s').write_text(runpy.run_path(str(k/'tools/test-gcc-pdp6-pop-frame-v132.py'))['caller']())
PY
for opt in Os O2; do
    "$gcc" -march=pdp6 -mcpu=pdp6 -"$opt" -S "$k/tests/semantic/regression/gcc-pdp6-pop-frame-v132.c" -o "$w/$opt-base.s"
done
# Test actual compiler output as well as a stable two-register fixed-slot
# ABI fixture. V2214 may choose a push frame for frame2 even at O2.
python3 - "$w" <<'PYFIX'
from pathlib import Path
import re,sys
w=Path(sys.argv[1]);s=(w/'O2-base.s').read_text()
fixture="""frame2_v132:
\tadd 017,[2,,2]
\tmovem 010,0777777(017)
\tmovem 011,(017)
\tmove 010,inputs_v132
\tmove 011,inputs_v132+1
\tpushj 17,clobber_v132
\txor 010,011
\tmove 1,010
\tmove 010,0777777(017)
\tmove 011,(017)
\tsub 017,[2,,2]
\tpopj 17,

"""
s,n=re.subn(r'^frame2_v132:\n.*?(?=^\s*\.globl\s+frame3_v132)',lambda _:fixture,s,flags=re.M|re.S)
assert n==1
(w/'fixed2-base.s').write_text(s)
PYFIX
for opt in Os O2 fixed2; do
    python3 - "$share" "$w" "$opt" <<'PY'
from pathlib import Path
import runpy,sys
p,w,opt=sys.argv[1:];w=Path(w);sys.dont_write_bytecode=True
m=runpy.run_path(p);s=(w/(opt+'-base.s')).read_text();t,edits=m['rewrite'](s,'all')
shapes={(e[4],e[5]) for e in edits}
if opt=='Os':
    assert {('push',1),('push',2),('push',3)}.issubset(shapes)
elif opt=='fixed2':
    assert {('fixed',2),('fixed',3)}.issubset(shapes)
else:
    assert ('fixed',3) in shapes and (('push',2) in shapes or ('fixed',2) in shapes)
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
