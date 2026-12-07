#!/bin/sh
# Validate selection of the original syscall instruction sequences.
set -eu
: "${DAIMOS_REPO:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-syscalls-v24.XXXXXX")
src=$DAIMOS_REPO/userland/libc/syscall.s
selector=$DAIMOS_REPO/userland/libc/syscall-select-v1.awk
names=$(awk '/^DSH_SYSCALL_NAMES = / {on=1; sub(/^DSH_SYSCALL_NAMES = /, "")} on {sub(/\\$/, ""); printf "%s ",$0; if ($0 ~ /dsys_seek[[:space:]]*$/) exit}' "$DAIMOS_REPO/userland/Makefile" | xargs)
all=$(awk '/^[ \t]*\.globl[ \t]+dsys_/ {print $2}' "$src" | xargs)
awk -v names="$names" -f "$selector" "$src" > "$w/selected.s"
awk -v names="$all" -f "$selector" "$src" > "$w/all.s"
python3 - "$src" "$w/selected.s" "$w/all.s" "$names" <<'PY'
import re,sys
from pathlib import Path

def functions(path):
    found={}
    active=None
    for line in Path(path).read_text().splitlines():
        line=line.split(';',1)[0].strip()
        if not line or line.startswith('.'): continue
        m=re.match(r'(dsys_\w+):\s*(.*)',line)
        if m:
            active=m[1];assert active not in found;found[active]=[];line=m[2]
        if line:
            assert active is not None
            found[active].append(' '.join(line.split()))
    return found
orig=functions(sys.argv[1]);selected=functions(sys.argv[2]);complete=functions(sys.argv[3]);names=sys.argv[4].split()
assert complete==orig
assert selected=={k:orig[k] for k in names}
assert len(selected)==20
print(f'Syscall selection: {len(selected)}/{len(orig)} original veneer bodies exact')
PY
for names in 'dsys_missing' 'dsys_exit dsys_exit' ''; do
    if awk -v names="$names" -f "$selector" "$src" > "$w/bad.s" 2>/dev/null; then
        echo "invalid selection accepted: $names" >&2; exit 1
    fi
done
sed 's/^dsys_exit:/not_a_veneer:/' "$src" > "$w/bad-source.s"
if awk -v names='dsys_exit' -f "$selector" "$w/bad-source.s" > "$w/bad.s" 2>/dev/null; then exit 1; fi
awk '!changed && /popj 17,/ {sub(/popj 17,/, "jrst 0"); changed=1} {print}' "$src" > "$w/bad-source.s"
if awk -v names='dsys_exit' -f "$selector" "$w/bad-source.s" > "$w/bad.s" 2>/dev/null; then exit 1; fi
echo 'Syscall selection negative controls: PASS'
