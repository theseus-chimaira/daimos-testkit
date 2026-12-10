#!/bin/sh
# Reproduce the exact V287 closed C-source experiment, not a general verifier.
set -eu
: "${PDP10_PREFIX:?}" "${P10SUPER:?}" "${P10SUPER_SOURCE:?}"
: "${DAIMOS_TREE:?}" "${USERLAND_BUILD:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/p10super-source-test-v294.XXXXXX")
echo "V294 evidence: $w"
root=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
: "${DSH_TEST_BASE:=$root}"
python3 "$DSH_TEST_BASE/daimos-p10super-source-binding-20261210-v292.py" "$DAIMOS_TREE" "$USERLAND_BUILD" "$w/binding"
python3 "$P10SUPER_SOURCE" --closed-c-domain --p10super "$P10SUPER" --das "$PDP10_PREFIX/bin/das" "$w/binding" "$w/emitted"
# This exact fixture is V287, where the link is closed without libgcc.
p10fold -m 2 -P "$w/base.fold" $(cat "$w/binding/dsh-link-order") > "$w/base-fold.log"
dlink --strip-unused --daimos-uuo-relax -b 020 --fold-plan "$w/base.fold" -o "$w/base.dxr" -M "$w/base.map" $(cat "$w/binding/dsh-link-order")
cmp "$USERLAND_BUILD/dsh.dxr" "$w/base.dxr"
cmp "$USERLAND_BUILD/dsh.map" "$w/base.map"
p10fold -m 2 -P "$w/emitted/dsh.fold" $(cat "$w/emitted/objects.list") > "$w/emitted/fold.log"
dlink --strip-unused --daimos-uuo-relax -b 020 --fold-plan "$w/emitted/dsh.fold" -o "$w/emitted/dsh.dxr" -M "$w/emitted/dsh.map" $(cat "$w/emitted/objects.list")
python3 - "$w" <<'PY'
import sys,struct
from pathlib import Path
w=Path(sys.argv[1]);a=struct.unpack_from('<3Q',(w/'base.dxr').read_bytes());b=struct.unpack_from('<3Q',(w/'emitted/dsh.dxr').read_bytes());assert a[0]==b[0] and a[1]-b[1]==2<<18 and a[2]-b[2]==2<<18
assert len((w/'emitted/guarded.plan').read_text().splitlines())==2
print('V294 exact linked image -2 words; relocation table offset moves by2; BSS/entry/flags unchanged')
PY
# A stale/mutated source marker mapping must fail closed.
cp -r "$w/binding" "$w/bad-binding"
python3 - "$w/bad-binding" <<'PY'
import sys
from pathlib import Path
w=Path(sys.argv[1]);p=w/'marker-binding.tsv';out=[];found=False
for row in p.read_text().splitlines():
    fields=row.split('\t')
    if Path(fields[1]).name=='dsh_heap.dobj':
        q=w/'bad.labels';s=Path(fields[4]).read_text();assert 'p10audit_v292_l000012' in s;q.write_text(s.replace('p10audit_v292_l000012','p10audit_v292_l000013',1));fields[4]=str(q);found=True
    out.append('\t'.join(fields))
assert found;p.write_text('\n'.join(out)+'\n')
PY
if python3 "$P10SUPER_SOURCE" --closed-c-domain --p10super "$P10SUPER" --das "$PDP10_PREFIX/bin/das" "$w/bad-binding" "$w/rejected" > "$w/rejected.log" 2>&1; then
    echo 'V294 stale binding incorrectly admitted' >&2; exit 1
fi
test ! -f "$w/rejected/objects.list"
echo 'V294 closed-source rewrite and stale binding rejection PASS'
