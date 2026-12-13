#!/bin/sh
# V300 reuses the established V132 independent native ABI caller.
set -eu
: "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-shared-frames-v300.XXXXXX")
echo "V300 frame evidence: $w"
k=${PDP10_TESTKIT:-$HOME/git/pdp10-testkit}
share=${P10FRAME_V300:-${DAIMOS_REPO:-$HOME/git/DAIMOS}/tools/host/p10frame-share-v300.py}
gcc=$PDP10_PREFIX/bin/pdp10-dec-none-gcc
cp "$k/tests/semantic/regression/gcc-pdp6-pop-frame-v132.c" "$w/original.c"
python3 - "$w" "$k" <<'PY'
from pathlib import Path
import runpy,sys
w,k=map(Path,sys.argv[1:]);sys.dont_write_bytecode=True
v132=runpy.run_path(str(k/'tools/test-gcc-pdp6-pop-frame-v132.py'))
(w/'caller.s').write_text(v132['caller']())
# Exercise all four contiguous saved-register shapes using the original
# caller's expected return values, sentinel ACs and full SP comparison.
s=['extern void clobber_v132(void);','volatile unsigned inputs_v132[8]={1,2,4,8,16,32,64,128};']
for i in range(1,5):
    n=i+3;s+=['unsigned frame%d_v132(void)'%i,'{']
    for j in range(n):s+=['    unsigned v%d=inputs_v132[%d];'%(j,j)]
    s+=['    clobber_v132();','    return '+' ^ '.join('v%d'%j for j in range(n))+' ^ %d;'%(((1<<n)-1)^((1<<i)-1)),'}']
(w/'all.c').write_text('\n'.join(s)+'\n')
PY
for fixture in original all; do
    "$gcc" -march=pdp6 -mcpu=pdp6 -Os -S "$w/$fixture.c" -o "$w/$fixture-base.s"
    python3 - "$share" "$w" "$fixture" <<'PY'
from pathlib import Path
import runpy,sys
p,w,name=sys.argv[1:];w=Path(w);sys.dont_write_bytecode=True
m=runpy.run_path(p);s=(w/(name+'-base.s')).read_text();t,edits=m['rewrite'](s,'both')
assert {e[5] for e in edits}==({4} if name=='original' else {4,5,6,7})
(w/(name+'-shared.s')).write_text(t);(w/'helpers.s').write_text(m['helper']('both'))
PY
    for v in base shared; do
        set -- "$w/$fixture-$v.s"; [ "$v" != shared ] || set -- "$@" "$w/helpers.s"
        for emu in simh aap; do
            dir="$w/$fixture-$v-$emu"
            p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode step --step-limit 1000000 --timeout 40 --workdir "$dir" --name frames-v300 --expect __test_exit=0 --expect fail_id=0 "$k/support/crt0-upstream-v1.s" "$w/caller.s" "$@" > "$dir.log" 2>&1 || { tail -30 "$dir.log"; exit 1; }
            echo "$fixture $v $emu PASS"
        done
    done
done
