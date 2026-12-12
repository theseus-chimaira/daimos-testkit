#!/bin/sh
# Test the canonical three-word DXR producer/consumer contract.
set -eu
: "${DXR_TOOLS:?matching private canonical tool directory}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dxr-canonical-test-v1.XXXXXX")
trap 'rm -rf "$w"' EXIT HUP INT TERM
cat > "$w/p.s" <<'ASM'
        .text
        .globl main
main:
        setz 1,
        popj 17,
ASM
"$DXR_TOOLS/das" -F -C -O "$w/p.dobj" "$w/p.s"
"$DXR_TOOLS/dlink" -b 020 --stack-words 256 -o "$w/p.dxr" "$w/p.dobj"
"$DXR_TOOLS/dxrcheck" "$w/p.dxr"
"$DXR_TOOLS/dxrconvert" --simh -b 020 "$w/p.dxr" "$w/p.ini"
"$DXR_TOOLS/d6block-v1452" -x "$w/p.dxr" "$w/p.comp"
python3 - "$w" <<'PY'
import pathlib, struct, sys
p=pathlib.Path(sys.argv[1])
def words(n): return [v for v, in struct.iter_unpack('<Q',(p/n).read_bytes())]
def put(n,w): (p/n).write_bytes(b''.join(struct.pack('<Q',v) for v in w))
a=words('p.dxr'); c=words('p.comp'); assert a[2] == (2<<18)|256
assert c[2] == a[2] and c[1] == (a[1]|0o100000)
assert c[-1] == a[-1]
put('old1.dxr',a[:2]+a[3:]);put('old2.dxr',a[:2]+[(2<<18)|0o647022]+a[3:]);put('oldst2.dxr',a[:2]+[(256<<18)|0o636422]+a[3:]);put('zero.dxr',a[:2]+[2<<18]+a[3:]);put('large.dxr',a[:2]+[(2<<18)|1025]+a[3:]);put('badtext.dxr',a[:2]+[(3<<18)|256]+a[3:])
PY
for n in old1 old2 oldst2 zero large badtext; do
    if "$DXR_TOOLS/dxrcheck" "$w/$n.dxr" > "$w/error" 2>&1; then echo "unexpected acceptance: $n" >&2; exit 1; fi
    if "$DXR_TOOLS/dxrconvert" --simh -b 020 "$w/$n.dxr" "$w/invalid.ini" > "$w/error" 2>&1; then echo "unexpected conversion: $n" >&2; exit 1; fi
    if "$DXR_TOOLS/d6block-v1452" -x "$w/$n.dxr" "$w/invalid.comp" > "$w/error" 2>&1; then echo "unexpected compression: $n" >&2; exit 1; fi
done
for n in 0 1025 -1; do
    if "$DXR_TOOLS/dlink" --stack-words "$n" -o "$w/invalid.dxr" "$w/p.dobj" > "$w/error" 2>&1; then echo "unexpected stack size: $n" >&2; exit 1; fi
done
echo 'PASS canonical DXR header and compressed metadata; 21 negative consumer/producer cases'
