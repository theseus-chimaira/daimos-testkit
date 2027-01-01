#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/regsix-native.XXXXXX")
echo "REGSIX native evidence: $w"
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
lib="$DAIMOS_REPO/userland/libregsix"
test="$here/../../host/regsix/test-regsix.c"
crt="$here/../daimos-test-crt0.s"
cat > "$w/no-regex.s" <<'ASM'
.text
.globl _start
.entry _start
_start:
    setz 1,
    popj 17,
ASM
das -F -C -O "$w/no-regex.dobj" "$w/no-regex.s"
dlink -b 020 -o "$w/no-regex.dxr" "$w/no-regex.dobj"
for cpu in ${REGSIX_CPUS:-pdp6 ka10}; do
 for cc in gcc kcc; do
  d="$w/$cpu-$cc"; mkdir -p "$d"
  if [ "$cc" = gcc ]; then
   c="$PDP10_PREFIX/bin/pdp10-dec-none-gcc"
   f="-std=c89 -Os -march=$cpu -mcpu=$cpu"
  else
   c="$PDP10_PREFIX/bin/kcc"
   f="-Pgnu99 -O -x=$cpu -m=gas"
  fi
  make -s -C "$lib" PDP10_PREFIX="$PDP10_PREFIX" CPU="$cpu" COMPILER="$cc" BUILD="$d"
  dlink -b 020 -M "$d/unrelated.map" -o "$d/unrelated.dxr" "$w/no-regex.dobj" "$d/libregsix.a"
  cmp "$w/no-regex.dxr" "$d/unrelated.dxr"
  "$c" $f -I"$lib" -I"$DAIMOS_REPO/system/kernel/core" -S "$test" -o "$d/test-regsix.s"
  p10run --machine "$cpu" --emulator simh --mode deposit --exec-mode go --step-limit 15000000 --timeout 90 --workdir "$d/run" --name regsix --expect __test_exit=0 "$crt" "$d/test-regsix.s" "$d/regsix-comp.s" "$d/regsix-exec.s" "$d/regsix-capture.s" "$d/regsix-glob.s" "$lib/regsix-expand.s" "$lib/regsix-boundary.s" "$DAIMOS_REPO/userland/libc/s6_digit.s" "$DAIMOS_REPO/userland/libc/s6_find.s" >"$d/run.log" 2>&1 || { tail -40 "$d/run.log"; exit 1; }
  echo "$cpu $cc PASS"
 done
done
