#!/bin/sh
# Compiled PDP-6 C attach with actual v1562 assembly gate, no model logic.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
work=$(mktemp -d "$TMPDIR/daimos-dtfs-pure-native-v1563.XXXXXX")
if [ "${V1563_KEEP_WORK:-0}" != 1 ]; then
    trap 'rm -rf "$work"' EXIT HUP INT TERM
fi
includes="-I$PDP10_PREFIX/include"
for d in boot core drivers fs ipc mm modules proc storage; do
    includes="$includes -I$DAIMOS_REPO/system/kernel/$d"
done

python3 - "$DAIMOS_REPO" "$work" <<'PY'
from pathlib import Path
import sys

repo, work = (Path(x) for x in sys.argv[1:])
vfs = (repo / 'system/kernel/fs/vfs.s').read_text()
start = vfs.index('vfs_dtfs_owner_admit_v1562:\n')
end = vfs.index('; v1562: acquire a temporary', start)
gate = '.text\n.globl vfs_dtfs_owner_admit_v1562\n' + vfs[start:end]
(work / 'gate-v1563.s').write_text(gate)
assert gate.count('trne    3,0020000') == 1
(work / 'gate-unsafe-v1563.s').write_text(
    gate.replace('trne    3,0020000', 'trnn    3,0020000', 1))

def node(provider=5, mount=1, kind=2, index=0o12345):
    return ((provider << 30) | ((mount * 64 + kind) << 18) | index)

def sched(state=1, bit=0):
    return (state << 33) | (0o24 << 18) | bit

# vnode, root, media, has-uarea, sched, cred, record-before,
# expected result, record-after, credential-after, sched-after, text, flags.
cases = []
def case(label, state=1, has_uarea=0, staged_bit=0, cred=0,
         media=0o100003, root=None, expected=0, provider=5,
         mount=1, text=0o700, flags=1, index=0o12345, kind=None):
    if root is None:
        root = node(provider=provider, mount=mount, kind=1, index=0)
    if kind is None:
        kind = 1 + (provider & 1)
    before = 0o1234567
    slot = mount - 1
    packed = index | ((slot & 15) << 18) | ((text if flags & 1 else 0) << 22)
    after = packed if expected == 0 else before
    aftercred = cred
    if has_uarea and expected == 0:
        aftercred = (cred & ~(15 << 27)) | (provider << 28) | ((slot & 16) << 23)
    afterstage = staged_bit
    if state == 1 and expected == 0:
        afterstage = (staged_bit & ~0o35) | (provider << 2) | ((slot & 16) >> 4)
    fields = [node(provider=provider, mount=mount, kind=kind, index=index), root, media, has_uarea, sched(state, staged_bit),
              cred, before, expected, after, aftercred,
              sched(state, afterstage), text, flags]
    cases.append((label, fields))

case('SIDL without uarea admitted')
case('SIDL with uarea admitted', has_uarea=1)
case('SIDL with stale staged bit cleared', has_uarea=1,
     staged_bit=1, cred=0o001000000000)
case('SRUN with stable uarea admitted', state=2, has_uarea=1)
case('SRUN retains runnable link', state=2, has_uarea=1, staged_bit=1)
case('quiescent SIDL no uarea refused', media=0o120003, expected=-1)
case('quiescent SIDL with uarea refused', media=0o120003,
     has_uarea=1, staged_bit=1, cred=0o001000000000,
     expected=-1)
case('quiescent SRUN with uarea refused', media=0o120003,
     state=2, has_uarea=1, expected=-1)
for provider in (4,5,6,7):
    case('provider identity SIDL with rollback bit', provider=provider,
         staged_bit=0o37, has_uarea=1, cred=0o017234567123)
    case('provider identity SRUN retains queue link', provider=provider,
         state=2, has_uarea=1, staged_bit=0o37, cred=0o017234567123)
for state, has_uarea in ((1,0),(1,1),(2,1)):
    case('D6FS quiescent executable refused', provider=6,
         state=state, has_uarea=has_uarea, media=0o20000, expected=-1)
case('retired mount refused', root=0, expected=-1)
case('reused provider refused', root=node(provider=6, kind=1,
     index=0), expected=-1)
case('reused public mount ID refused', root=node(mount=2, kind=1,
     index=0), expected=-1)

# Exercise the highest supported public mount and full-width record fields.
for provider in (4,5,6,7):
    case('mount26 max PURE', provider=provider, mount=26,
         text=0o37777, flags=1, index=0o777777, has_uarea=1,
         staged_bit=0o77, cred=0o777777777777)
    case('mount26 staged non-PURE', provider=provider, mount=26,
         text=0o40000, flags=0, staged_bit=0o77)
    case('mount10 clears old high mount bit', provider=provider,
         mount=10, flags=0, has_uarea=1, staged_bit=0o77,
         cred=0o777777777777)
case('mount27 refused', mount=27, expected=-1)
case('mount zero refused', mount=0, expected=-1)
case('invalid flags refused', flags=4, expected=-1)
case('retired mutable flag refused', flags=2, expected=-1)
case('retired combined flag refused', flags=3, expected=-1)
case('PURE text too large refused', text=0o40000, expected=-1)
case('invalid local kind refused', kind=1, expected=-1)
case('RUN without uarea refused', state=2, expected=-1)
case('mount26 quiescent refuses PURE', mount=26, flags=1,
     has_uarea=1, media=0o120003, expected=-1)

lines = ['.data\n.globl cases_v1563\n.globl case_count_v1563\n',
         '.equ case_count_v1563,0%o\n' % len(cases),
         'cases_v1563:\n']
for label, fields in cases:
    assert len(fields) == 13
    lines.append('        ; %s\n' % label)
    lines.extend('        .word %s\n' %
                 ('-1' if value == -1 else '0%012o' % value)
                 for value in fields)
(work / 'cases-v1563.s').write_text(''.join(lines))
source = (repo / 'system/kernel/proc/proc_pure_attach.c').read_text()
assert source.count('vfs_dtfs_owner_admit_v1562(backing) != 0') == 1
(work / 'attach-unsafe-v1563.c').write_text(source.replace(
    'vfs_dtfs_owner_admit_v1562(backing) != 0',
    'vfs_dtfs_owner_admit_v1562(backing) == 0', 1))
print('v1563: %d source-linked native attachment cases, 2 mutants' %
      len(cases))
PY

# Use the production attach body with the fixture's existing metadata.
if test -f "$DAIMOS_REPO/system/kernel/proc/proc_swap_resident_v20261210_1.s"; then
    python3 - "$DAIMOS_REPO/system/kernel/proc/proc_swap_resident_v20261210_1.s" "$work" <<'PYASM'
from pathlib import Path
import sys
s=Path(sys.argv[1]).read_text()
w=Path(sys.argv[2])
a=s.index('proc_swap_attach:\n')
b=s.index('        .bss',a)
frag='.text\n.globl proc_swap_attach\n'+s[a:b]
(w/'attach-v1563.s').write_text(frag)
assert frag.count('jumpn   5,kret_neg1') == 1
(w/'attach-unsafe-v1563.s').write_text(frag.replace('jumpn   5,kret_neg1','jumpe   5,kret_neg1',1))
PYASM
else
# shellcheck disable=SC2086
"$PDP10_PREFIX/bin/kcc" -Pgnu99 -O -x=pdp6 -m=gas $includes \
    -S "$DAIMOS_REPO/system/kernel/proc/proc_pure_attach.c" \
    -o "$work/attach-v1563.s"
# shellcheck disable=SC2086
"$PDP10_PREFIX/bin/kcc" -Pgnu99 -O -x=pdp6 -m=gas $includes \
    -S "$work/attach-unsafe-v1563.c" -o "$work/attach-unsafe-v1563.s"

fi

run_case() {
    label=$1
    attach=$2
    gate=$3
    "$PDP10_PREFIX/bin/p10run" --machine pdp6 --mode deposit \
        --exec-mode step --start 1000 --step-limit 450000 --timeout 20 \
        --workdir "$work/run-$label" --name "dtfs-attach-$label-v1563" \
        --expect '__test_exit=0' \
        "$self/daimos-test-crt0-v1.s" \
        "$self/daimos-dtfs-pure-native-v1563.s" \
        "$work/cases-v1563.s" "$attach" "$gate" "$DAIMOS_REPO/system/kernel/core/ret.s" \
        > "$work/$label.log" 2>&1
}
if ! run_case baseline "$work/attach-v1563.s" "$work/gate-v1563.s"; then
    tail -80 "$work/baseline.log" >&2
    echo 'FAIL v1563: real resident attach and VFS gate' >&2
    exit 1
fi
echo 'PASS v1563: real PDP-6 resident attach and VFS barrier'
if run_case reversed-attach "$work/attach-unsafe-v1563.s" \
    "$work/gate-v1563.s"; then
    echo 'FAIL v1563: accepted unsafe reversed attachment gate' >&2
    exit 1
fi
grep -q 'FAIL: __test_exit:' "$work/reversed-attach.log" || exit 1
echo 'PASS v1563: rejected reversed attachment gate'
if run_case reversed-media "$work/attach-v1563.s" \
    "$work/gate-unsafe-v1563.s"; then
    echo 'FAIL v1563: accepted unsafe media bit test' >&2
    exit 1
fi
grep -q 'FAIL: __test_exit:' "$work/reversed-media.log" || exit 1
echo 'PASS v1563: rejected reversed media bit test'
