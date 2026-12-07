#!/bin/sh
# Build the pointer-only postfix experiment against a fresh V54 control.
# All modifications are confined to the private build root.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
export PDP10_GCC="$DSH_GCC"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-libc-range-link-v72.XXXXXX")
echo "Libc range V72 link evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
python3 "$base/daimos-dsh-ir-worker-20261207-v60.py" "$DAIMOS_REPO" "$w"
python3 "$base/daimos-dsh-postfix-parser-20261207-v62.py" "$w/parser-v57.c" "$w/parser-v62.c"
cd "$DAIMOS_REPO/userland"
make -j4 COMPILER=gcc DSH_PROFILE=minimal DSH_DYNAMIC_INTERACTIVE=2 BUILD_ROOT="$w/build" dsh-overlay-v8 > "$w/control.log" 2>&1
q="$w/build/userland/dsh-overlay-v32"
cp "$q/dsh.dxr" "$w/control-v54.dxr"
cp "$q/DSHOVL02" "$w/control-v54.DSHOVL02"
python3 "$base/daimos-dsh-postfix-exec-size-20261207-v62.py" "$w/dsh_exec-v58.c" "$w" "$DAIMOS_REPO" "$w/control.log"
python3 "$base/daimos-dsh-postfix-pointer-size-20261207-v62.py" "$w/executor-v62.c" "$w" "$DAIMOS_REPO" "$w/control.log"
python3 - "$w" "$base" <<'PY'
from pathlib import Path
import shlex,sys,subprocess,struct
w,base=map(Path,sys.argv[1:])
q=w/'build/userland/dsh-overlay-v32'
for f in ('dsh_init.c','dsh_init.h','dsh-v59.c'):
    p=w/f
    p.write_text(p.read_text().replace('IR-V59','IR-V62').replace('DSH_START_IR59','DSH_START_IR62').replace('dsh_ir_worker_v59','dsh_ir_worker_v62'))
for f in ('dsh_overlay_v8.h','dsh_overlay_stage-v58.c','dsh_overlay-v58.c'):
    p=w/f
    p.write_text(p.read_text().replace('daimos-dsh-ir-parser-20261207-v57.h','daimos-dsh-postfix-20261207-v62.h').replace('parser-v57.c','parser-v62.c').replace('ir57_parse','pf62_parse'))
repo=Path.cwd().parent
subprocess.run([sys.executable,str(base/'daimos-dsh-flat-arena-20261207-v63.py'),str(repo),str(w),str(w)],check=True)
subprocess.run([sys.executable,str(base/'daimos-dsh-flat-arena-integrate-20261207-v63.py'),str(w),str(w)],check=True)
subprocess.run([sys.executable,str(base/'daimos-dsh-builtin-size-20261207-v64.py'),str(repo),str(w),str(w)],check=True)
subprocess.run([sys.executable,str(base/'daimos-dsh-builtin-jobs-20261207-v64.py'),str(repo),str(w),str(w)],check=True)
def compile_source(needle,file,window=None,entry=None):
    line=next(l for l in (w/'control.log').read_text().splitlines() if needle in l)
    args=shlex.split(line)
    args[args.index('-S')+1]=str(w/file)
    args[1:1]=['-I'+str(Path.cwd()/'dsh'),'-I'+str(base)]
    if window is not None:
        assert '-DDSH_OVERLAY_WINDOW=1875' in args
        args[args.index('-DDSH_OVERLAY_WINDOW=1875')]='-DDSH_OVERLAY_WINDOW='+str(window)
    subprocess.run(args,check=True)
    asm=Path(args[args.index('-o')+1])
    if entry:
        with asm.open('a') as f:f.write('\n\t.entry dsh_'+entry+'_entry_v8\n')
    subprocess.run(['das','-F','-C','-O',str(asm.with_suffix('.dobj')),str(asm)],check=True)
subprocess.run([sys.executable,str(base/'daimos-dsh-libc-join-20261207-v66.py'),str(w/'jobs-merged-v64.c'),str(w/'executor-v66.c')],check=True)
subprocess.run([sys.executable,str(base/'daimos-dsh-packed-path-20261207-v69.py'),str(repo),str(w),str(w)],check=True)
subprocess.run([sys.executable,str(base/'daimos-dsh-run-bounds-20261207-v70.py'),str(repo),str(w),str(w)],check=True)
subprocess.run([sys.executable,str(base/'daimos-dsh-libc-range-20261207-v71.py'),str(w/'all-v70.c'),str(w/'executor-v71.c')],check=True)
subprocess.run([sys.executable,str(base/'daimos-dsh-libc-range-20261207-v72.py'),str(repo),str(w/'executor-v71.c'),str(w)],check=True)
compile_source(' -S dsh/dsh_exec.c ','executor-v72.c')
compile_source(' -S dsh/dsh_env.c ','env-v72.c')
compile_source(' -S dsh/dsh.c ','dsh-v59.c')
compile_source(' -DDSH_OVERLAY_STAGE=0 -S dsh/dsh_overlay_stage_v8.c ','dsh_overlay_stage-v63.c',entry='init')
compile_source(' -DDSH_OVERLAY_STAGE=1 -S dsh/dsh_overlay_stage_v8.c ','dsh_overlay_stage-v63.c',entry='parse')
h=struct.unpack('<5Q',(q/'parse.dobj').read_bytes()[:40])
window=(h[1]>>18)+3
(w/'window.txt').write_text(str(window)+'\n')
compile_source(' -S dsh/dsh_overlay_v8.c ','dsh_overlay-v63.c',window=window)
PY
window=$(cat "$w/window.txt")
make -s -j4 -C libc CC=kcc BUILD_ROOT="$w/libc-build" build > "$w/libc-build.log" 2>&1
gcc_lib=$("$DSH_GCC" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 -print-libgcc-file-name)
libs="$w/libc-build/libc/libc.a $gcc_lib"
make -s -j4 COMPILER=gcc DSH_PROFILE=minimal DSH_DYNAMIC_INTERACTIVE=2 DSH_OVL_WINDOW="$window" TARGET_LINK_LIBS="$libs" BUILD_ROOT="$w/build" dsh-overlay-v8 > "$w/link.log" 2>&1
dxrcheck "$q/dsh.dxr"
d6block-v1452 -x "$q/dsh.dxr" "$q/dsh-v72.block.dxr"
sha256sum "$w/control-v54.dxr" "$q/dsh.dxr" "$q/DSHOVL02"
