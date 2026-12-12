#!/bin/sh
# P10FOLD1 JRST records: named entry, fall-through, relocation, policy.
set -eu
: "${PDP10_PREFIX:?}" "${P10FOLD:?}" "${DLINK:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
base=$(CDPATH= cd -- "$(dirname "$0")/../validation" && pwd)
w=$(mktemp -d "$TMPDIR/p10fold-jrst-fixture-v76.XXXXXX")
trap 'rm -rf "$w"' EXIT HUP INT TERM
cd "$w"
cat > anchor-v76.s <<'ASM'
.text
.globl anchor_v76
anchor_v76:
        move 1,value_v76
        addi 1,1
        popj 17,
ASM
cat > value-v76.s <<'ASM'
.data
.globl value_v76
value_v76: .word 041
ASM
cat > donor-v76.s <<'ASM'
.text
.globl donor_v76,donor_tail_v76
donor_v76:
        addi 2,1
donor_tail_v76:
        move 1,value_v76
        addi 1,1
        popj 17,
ASM
cat > skip-v76.s <<'ASM'
.text
.globl skip_v76
skip_v76:
        caie 2,0
        move 1,value_v76
        addi 1,1
        popj 17,
ASM
cat > interior-v76.s <<'ASM'
.text
.globl interior_v76,inner_v76
interior_v76:
        move 1,value_v76
inner_v76:
        addi 1,1
        popj 17,
ASM
for n in anchor donor skip interior value; do
    "$PDP10_PREFIX/bin/das" -F -C -O "$n-v76.dobj" "$n-v76.s"
done
printf '%s\n' donor_tail_v76 > cold-v76.list
"$P10FOLD" -m 3 -a anchor-v76.dobj -P empty-v76.fold donor-v76.dobj > empty.log
printf 'P10FOLD1\n' > empty.expected
cmp empty.expected empty-v76.fold
"$P10FOLD" -m 3 -a anchor-v76.dobj -C cold-v76.list -P selected-v76.fold donor-v76.dobj > selected.log
printf 'P10FOLD1\nJRST\tdonor-v76.dobj\t1\tanchor-v76.dobj\t0\t3\n' > selected.expected
cmp selected.expected selected-v76.fold
"$DLINK" -b 1000 -o plain-v76.dxr -M plain-v76.map anchor-v76.dobj donor-v76.dobj value-v76.dobj
"$DLINK" -b 1000 --fold-plan selected-v76.fold -o fixed-v76.dxr -M fixed-v76.map anchor-v76.dobj donor-v76.dobj value-v76.dobj
"$DLINK" -b 0 --fold-plan selected-v76.fold -o relative-v76.dxr -M relative-v76.map -R package-v76.dobj -N package_v76 -X donor_tail_v76 anchor-v76.dobj donor-v76.dobj value-v76.dobj
for n in plain fixed relative; do "$PDP10_PREFIX/bin/dxrcheck" "$n-v76.dxr"; done
python3 - <<'PY'
import pathlib,struct
read=lambda n:struct.unpack('<'+'Q'*(pathlib.Path(n).stat().st_size//8),pathlib.Path(n).read_bytes())
def mapping(n):return {k:int(v,8) for k,v in (l.split() for l in pathlib.Path(n).read_text().splitlines())}
plain=read('plain-v76.dxr');fixed=read('fixed-v76.dxr');rel=read('relative-v76.dxr');pkg=read('package-v76.dobj');fm=mapping('fixed-v76.map');rm=mapping('relative-v76.map');pm=mapping('plain-v76.map');base=0o1000
assert (plain[1]>>18)-(fixed[1]>>18)==2
assert fm['donor_tail_v76']==pm['donor_tail_v76']!=fm['anchor_v76']
assert fixed[3+fm['donor_tail_v76']-base]==(0o254000<<18)|fm['anchor_v76']
i=rm['donor_tail_v76'];n=rel[1]>>18
assert rel[3+i]==(0o254000<<18)|rm['anchor_v76']
assert rel[3+n+i//36]&(1<<(35-i%36))
assert not any(fixed[3+(fixed[1]>>18):])
# DOBJ1 header followed by MRES header, one export word, image, bitmap.
assert pkg[1]>>18==0 and pkg[6]>>18==n
assert pkg[8]>>18==i
assert pkg[9+i]==rel[3+i]
assert (pkg[9+n+i//18]>>(34-2*(i%18)))&3==1
print('fixed/relative/MRES relocation and preserved entry: PASS')
PY
# Whole-object stripping must keep a live anchor or cancel its fold.
"$DLINK" --strip-unused --keep-symbol donor_v76 -b 1000 --fold-plan selected-v76.fold -o strip-kept-v76.dxr -M strip-kept-v76.map anchor-v76.dobj donor-v76.dobj value-v76.dobj
cmp fixed-v76.dxr strip-kept-v76.dxr
cmp fixed-v76.map strip-kept-v76.map
"$DLINK" --strip-unused -b 1000 --fold-plan selected-v76.fold -o strip-anchor-v76.dxr -M strip-anchor-v76.map donor-v76.dobj anchor-v76.dobj value-v76.dobj
"$DLINK" -b 1000 -o donor-only-v76.dxr -M donor-only-v76.map donor-v76.dobj value-v76.dobj
cmp strip-anchor-v76.dxr donor-only-v76.dxr
cmp strip-anchor-v76.map donor-only-v76.map
for n in strip-kept strip-anchor; do "$PDP10_PREFIX/bin/dxrcheck" "$n-v76.dxr"; done
printf '%s\n' 'strip-unused: live anchor retained, dead-anchor fold cancelled: PASS'
# The retained entry is not an available anchor for later folds.
"$P10FOLD" -m 3 -a donor-v76.dobj -x selected-v76.fold -C cold-v76.list -P unavailable-v76.fold anchor-v76.dobj > unavailable.log
cmp empty.expected unavailable-v76.fold
bad()
{
    name=$1; shift
    if "$DLINK" -b 1000 --fold-plan "$name.fold" -o "$name.dxr" "$@" > "$name.log" 2>&1; then
        echo "accepted invalid $name" >&2; exit 1
    fi
    test ! -e "$name.dxr"
}
for n in skip interior; do
    off=0; test "$n" != skip || off=1
    printf 'P10FOLD1\nJRST\t%s-v76.dobj\t%s\tanchor-v76.dobj\t0\t3\n' "$n" "$off" > "$n.fold"
    bad "$n" anchor-v76.dobj "$n-v76.dobj" value-v76.dobj
    grep -q 'invalid JRST donor shape' "$n.log"
done
printf 'P10FOLD1\nJRST\tdonor-v76.dobj\t1\tanchor-v76.dobj\t0\t1\n' > short.fold
bad short anchor-v76.dobj donor-v76.dobj value-v76.dobj
cp selected-v76.fold overlap.fold
sed -n '2p' selected-v76.fold >> overlap.fold
bad overlap anchor-v76.dobj donor-v76.dobj value-v76.dobj
grep -q 'overlapping fold donors' overlap.log
cp selected-v76.fold anchorchanged.fold
printf 'JRST\tanchor-v76.dobj\t0\tdonor-v76.dobj\t1\t3\n' >> anchorchanged.fold
bad anchorchanged anchor-v76.dobj donor-v76.dobj value-v76.dobj
grep -q 'fold anchor is also removed' anchorchanged.log
printf 'P10FOLD1\nJRST\tdonor-v76.dobj\t0\tanchor-v76.dobj\t0\t3\n' > stale.fold
bad stale anchor-v76.dobj donor-v76.dobj value-v76.dobj
grep -q 'stale or invalid fold plan range' stale.log
cat > check-v76.s <<'ASM'
.text
.globl main
main:
        setz 2,
        pushj 17,donor_v76
        caie 1,042
         jrst bad_v76
        caie 2,1
         jrst bad_v76
        pushj 17,donor_tail_v76
        caie 1,042
         jrst bad_v76
        caie 2,1
         jrst bad_v76
        pushj 17,anchor_v76
        caie 1,042
         jrst bad_v76
        setz 1,
        popj 17,
bad_v76:
        movei 1,1
        popj 17,
.bss
.globl __test_exit
__test_exit: .block 1
ASM
cat > link-v76.py <<'PY'
#!/usr/bin/env python3
import os,sys,subprocess,pathlib
args=sys.argv[1:];a=next(x for x in args if x.endswith('anchor-v76.dobj'));d=next(x for x in args if x.endswith('donor-v76.dobj'));p=args[args.index('-o')+1]+'.fold';cold=str(pathlib.Path(__file__).with_name('cold-v76.list'))
subprocess.run([os.environ['P10FOLD'],'-m','3','-a',a,'-C',cold,'-P',p,d],check=True,stdout=subprocess.DEVNULL)
assert '\nJRST\t' in pathlib.Path(p).read_text()
os.execv(os.environ['DLINK'],[os.environ['DLINK'],'--fold-plan',p,*args])
PY
chmod +x link-v76.py
for cpu in pdp6 ka10; do
    PDP10_DLINK="$w/link-v76.py" "$PDP10_PREFIX/bin/p10run" --machine "$cpu" --mode deposit --exec-mode step --start 1000 --step-limit 100000 --timeout 20 --workdir "$w/$cpu" --name "fold-jrst-v76-$cpu" --expect __test_exit=0 "$base/daimos-test-crt0-v1.s" "$w/check-v76.s" "$w/anchor-v76.s" "$w/donor-v76.s" "$w/value-v76.s"
done
echo 'P10FOLD1 JRST V76: PASS'
