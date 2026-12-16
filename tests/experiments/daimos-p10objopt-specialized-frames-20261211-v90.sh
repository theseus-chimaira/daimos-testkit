#!/bin/sh
# V90: reuse independent V132 caller and V68 parser fixture with actual
# specialized helper bodies. No general admission or verification change.
set -eu
: "${PDP10_PREFIX:?}" "${V90_WORK:?}" "${V89_WORK:?}" "${V88_WORK:?}" "${V300_SOURCE:?}" "${DAIMOS_REPO:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
k=${PDP10_TESTKIT:-$HOME/git/pdp10-testkit}
w=$V90_WORK/native
mkdir "$w"
"$PDP10_PREFIX/bin/pdp10-dec-none-gcc" -march=pdp6 -mcpu=pdp6 -Os -S "$k/tests/semantic/regression/gcc-pdp6-pop-frame-v132.c" -o "$w/frame-base.s"
python3 - "$w" "$k" "$V300_SOURCE" <<'PY'
import pathlib,runpy,sys
w,k,v=map(pathlib.Path,sys.argv[1:]);sys.dont_write_bytecode=True
(w/'caller.s').write_text(runpy.run_path(str(k/'tools/test-gcc-pdp6-pop-frame-v132.py'))['caller']())
m=runpy.run_path(str(v));s,e=m['rewrite']((w/'frame-base.s').read_text(),'both')
a='\tmove 0,[4,,4]\n\tjsp 7,p10frame_entry4';b='\tmove 7,[4,,4]\n\tjrst p10frame_exit4';assert s.count(a)==s.count(b)==1,(e,s)
s=s.replace(a,'\tjsp 7,p10frame_entry4_v300_d4_v90').replace(b,'\tjrst p10frame_exit4_v300_d4_v90');(w/'frame-specialized.s').write_text(s)
PY
for emu in simh aap; do
 "$PDP10_PREFIX/bin/p10run" --machine pdp6 --emulator "$emu" --mode deposit --exec-mode step --start 1000 --step-limit 1000000 --timeout 40 --workdir "$w/dsh-$emu" --name "dsh-frame-v90-$emu" --expect __test_exit=0 --expect fail_id=0 "$k/support/crt0-upstream-v1.s" "$w/caller.s" "$w/frame-specialized.s" "$V90_WORK/dsh-v73/both/29-29-literal-v72-v90.s"
done
# Existing parser fixture, using actual selected V90 DLINK object source.
lib=$DAIMOS_REPO/userland/libc
incs="-I$DAIMOS_REPO/userland/toolchain -I$lib -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
"$PDP10_PREFIX/bin/pdp10-dec-none-gcc" -std=gnu99 -Os -fno-builtin -march=pdp6 -mcpu=pdp6 $incs -S "$base/daimos-p10super-dobj-parse-20261211-v68.c" -o "$w/parser.s"
d=$V90_WORK/alternatives-dlink/both
h=$V88_WORK/variants/alternatives-dlink/both-small
p=$V89_WORK/variants/alternatives-dlink/both-small
for cpu in pdp6 ka10; do
 "$PDP10_PREFIX/bin/p10run" --machine "$cpu" --mode deposit --exec-mode step --start 1000 --step-limit 12000000 --timeout 60 --workdir "$w/parser-$cpu" --name "parser-v90-$cpu" --expect __test_exit=0 "$base/../validation/daimos-test-crt0.s" "$w/parser.s" "$d/06-pooled-06-dobj-read-v81-v88-v90.s" "$d/13-frame-small-v88-v90.s" "$p/frame-descriptors-v89.s" "$h/frame-large-v88.s" "$PDP10_PREFIX/lib/kcc/freestanding/kcc-libc-strlen.s" "$PDP10_PREFIX/lib/kcc/freestanding/kcc-libc-strcmp.s" "$PDP10_PREFIX/lib/kcc/freestanding/kcc-libc-strcpy.s"
done
