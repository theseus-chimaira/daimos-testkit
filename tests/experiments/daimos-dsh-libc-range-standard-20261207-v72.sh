#!/bin/sh
# Build the standard profile from the same private V63 generated sources.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
export PDP10_GCC="$DSH_GCC"
src=$1
w=$(mktemp -d "$TMPDIR/dsh-libc-range-standard-v72.XXXXXX")
echo "Libc range V72 standard evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
cd "$DAIMOS_REPO/userland"
make -j4 COMPILER=gcc DSH_PROFILE=standard DSH_ENABLE_HISTORY=1 BUILD_ROOT="$w/build" "$w/build/userland/dsh.dxr" > "$w/control.log" 2>&1
cp "$w/build/userland/dsh.dxr" "$w/control-v54.dxr"
python3 - "$w" "$src" "$base" <<'PY'
from pathlib import Path
import shlex,sys,subprocess
w,src,base=map(Path,sys.argv[1:])
p=w/'parser-standalone-v63.c'
p.write_text((src/'parser-v63.c').read_text()+
    '\nvoid dsh_parse_diag_clear(struct dsh_parse_diag *d) { if(d) { d->code=DSH_OK; d->token=0U; d->expect=DSH_PE_NONE; } }\n')
for name,file in [('dsh_exec',src/'executor-v72.c'),('dsh_env',src/'env-v72.c'),('dsh',src/'dsh-v59.c'),
                  ('dsh_init',src/'dsh_init.c'),('dsh_lex',src/'lexer-v63.c'),
                  ('dsh_parse',p)]:
    line=next(l for l in (w/'control.log').read_text().splitlines() if ' -S dsh/'+name+'.c ' in l)
    args=shlex.split(line)
    args[args.index('-S')+1]=str(file)
    args[1:1]=['-I'+str(Path.cwd()/'dsh'),'-I'+str(src),'-I'+str(base)]
    subprocess.run(args,check=True)
    asm=Path(args[args.index('-o')+1])
    subprocess.run(['das','-F','-C','-O',str(asm.with_suffix('.dobj')),str(asm)],check=True)
PY
gcc_lib=$("$DSH_GCC" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 -print-libgcc-file-name)
libs="$src/libc-build/libc/libc.a $gcc_lib"
make -s -j4 COMPILER=gcc TARGET_LINK_LIBS="$libs" DSH_PROFILE=standard DSH_ENABLE_HISTORY=1 BUILD_ROOT="$w/build" "$w/build/userland/dsh.dxr" > "$w/link.log" 2>&1
dxrcheck "$w/build/userland/dsh.dxr"
d6block-v1452 -x "$w/build/userland/dsh.dxr" "$w/build/userland/dsh-v72.block.dxr"
sha256sum "$w/control-v54.dxr" "$w/build/userland/dsh.dxr"
