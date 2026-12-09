#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${EDCORE_PREBUILT_BUILD:?}" "${EDCORE_DSH_OVERRIDE:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH=$PDP10_PREFIX/bin:$PATH
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-exec-v211.XXXXXX")
echo "DSH V211 EXEC evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
cc=$PDP10_PREFIX/bin/pdp10-dec-none-gcc
"$cc" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $incs -S "$base/daimos-dsh-exec-witness-20261208-v118.c" -o "$w/test.s"
das -C -F -O "$w/test.dobj" "$w/test.s"
for part in crt0 syscall gcc_startup uint-s6-v1 s6_uint-v1; do das -C -F -O "$w/$part.dobj" "$DAIMOS_REPO/userland/libc/$part.s"; done
"$cc" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $incs -S "$DAIMOS_REPO/userland/libc/u.c" -o "$w/u.s"
das -C -F -O "$w/u.dobj" "$w/u.s"
libgcc=$("$cc" -march=pdp6 -mcpu=pdp6 -print-libgcc-file-name)
dlink -b 020 -o "$w/test.dxr" -M "$w/test.map" "$w/crt0.dobj" "$w/syscall.dobj" "$w/gcc_startup.dobj" "$w/u.dobj" "$w/uint-s6-v1.dobj" "$w/s6_uint-v1.dobj" "$w/test.dobj" "$libgcc"
python3 - "$w" <<'PY'
import sys,struct
from pathlib import Path
w=Path(sys.argv[1])
for name,lines in {
    'EXOUT118':['SOURCE /CONFIG/EXIN118 > /CONFIG/EXRESULT118','ECHO BADOUTER'],
    'EXIN118':['EXEC /CONFIG/EXW118 $$ TOKEN','ECHO BADINNER'],
    'EXFAIL118':['EXEC /CONFIG/MISSING118 > /CONFIG/EXEMPTY118','ECHO SURVIVED:$?','EXEC /CONFIG/EXW118 $$ TOKEN'],
    'EXFUNC118':['DEF F DO EXEC /CONFIG/EXW118 $$ TOKEN DONE','F > /CONFIG/EXFRESULT118','ECHO BADFUNC'],
}.items():
    with (w/name).open('wb') as f:
        for line in lines:
            words=[(1<<30)|len(line)]
            for i in range(0,len(line),6):
                words.append(sum((ord(ch)-32)<<(30-6*j) for j,ch in enumerate(line[i:i+6])))
            f.write(struct.pack('<'+'Q'*len(words),*words))
PY
cat "$base/../../probes/daimos-dsh-exec-20261209-v202.txt"     "$base/../../probes/daimos-dsh-path-20261209-v211.txt" > "$w/probes"
export DSH_PROFILE=minimal EDCORE_EXTRA_PROBES=$w/probes
D6FS_EXTRA_ARGS="-f /CONFIG/EXW118:$w/test.dxr:555:dxr"
for f in EXOUT118 EXIN118 EXFAIL118 EXFUNC118; do D6FS_EXTRA_ARGS="$D6FS_EXTRA_ARGS -f /CONFIG/$f:$w/$f:444:binwords"; done
export D6FS_EXTRA_ARGS
sh "$base/daimos-edcore-dsh-live-20261206-v4.sh" gcc off 96
