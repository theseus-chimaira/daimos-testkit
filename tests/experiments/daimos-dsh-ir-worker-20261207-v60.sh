#!/bin/sh
# Reproduce the private integrated candidate from a source-matched V54 tree.
# Build and retain controls before replacing only private build artifacts.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
export PDP10_GCC="$DSH_GCC"
mkdir -p "$TMPDIR"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
w=$(mktemp -d "$TMPDIR/dsh-ir-worker-v60.XXXXXX")
echo "IR worker v60 evidence: $w"
python3 "$base/daimos-dsh-ir-worker-20261207-v60.py" "$DAIMOS_REPO" "$w"
cd "$DAIMOS_REPO/userland"
make -j4 COMPILER=gcc DSH_PROFILE=minimal DSH_DYNAMIC_INTERACTIVE=2 BUILD_ROOT="$w/build" dsh-overlay-v8 > "$w/control.log" 2>&1
make -j4 COMPILER=gcc DSH_PROFILE=standard DSH_ENABLE_HISTORY=1 BUILD_ROOT="$w/standard" "$w/standard/userland/dsh.dxr" > "$w/standard-control.log" 2>&1
q="$w/build/userland/dsh-overlay-v32"
cp "$q/dsh.dxr" "$w/control-v54.dxr"
cp "$q/DSHOVL02" "$w/control-v54.DSHOVL02"
cp "$w/standard/userland/dsh.dxr" "$w/control-standard-v54.dxr"
python3 - "$w" "$base" <<'PY'
from pathlib import Path
import shlex,sys,subprocess
w,base=map(Path,sys.argv[1:])
(w/'parser-standalone-v58.c').write_text((w/'parser-v57.c').read_text()+
    '\nvoid dsh_parse_diag_clear(struct dsh_parse_diag *d) { if(d) { d->code=DSH_OK; d->token=0U; d->expect=DSH_PE_NONE; } }\n')
def compile_source(log,needle,file,window=False,entry=False):
    line=next(l for l in (w/log).read_text().splitlines() if needle in l)
    args=shlex.split(line)
    args[args.index('-S')+1]=str(w/file)
    args[1:1]=['-I'+str(Path.cwd()/'dsh'),'-I'+str(base)]
    if window:
        assert '-DDSH_OVERLAY_WINDOW=1875' in args
        args[args.index('-DDSH_OVERLAY_WINDOW=1875')]='-DDSH_OVERLAY_WINDOW=1980'
    subprocess.run(args,check=True)
    asm=Path(args[args.index('-o')+1])
    if entry:
        with asm.open('a') as f:f.write('\n\t.entry dsh_'+('init' if entry=='init' else 'parse')+'_entry_v8\n')
    subprocess.run(['das','-F','-C','-O',str(asm.with_suffix('.dobj')),str(asm)],check=True)
compile_source('control.log',' -S dsh/dsh_exec.c ','dsh_exec-v58.c')
compile_source('control.log',' -S dsh/dsh.c ','dsh-v59.c')
compile_source('control.log',' -DDSH_OVERLAY_STAGE=0 -S dsh/dsh_overlay_stage_v8.c ','dsh_overlay_stage-v58.c',entry='init')

compile_source('control.log',' -S dsh/dsh_overlay_v8.c ','dsh_overlay-v58.c',window=True)
compile_source('control.log',' -DDSH_OVERLAY_STAGE=1 -S dsh/dsh_overlay_stage_v8.c ','dsh_overlay_stage-v58.c',entry=True)
compile_source('standard-control.log',' -S dsh/dsh_exec.c ','dsh_exec-v58.c')
compile_source('standard-control.log',' -S dsh/dsh.c ','dsh-v59.c')
compile_source('standard-control.log',' -S dsh/dsh_init.c ','dsh_init.c')

compile_source('standard-control.log',' -S dsh/dsh_parse.c ','parser-standalone-v58.c')
PY
make -s -j4 COMPILER=gcc DSH_PROFILE=minimal DSH_DYNAMIC_INTERACTIVE=2 DSH_OVL_WINDOW=1980 BUILD_ROOT="$w/build" dsh-overlay-v8 > "$w/link.log" 2>&1
make -s -j4 COMPILER=gcc DSH_PROFILE=standard DSH_ENABLE_HISTORY=1 BUILD_ROOT="$w/standard" "$w/standard/userland/dsh.dxr" > "$w/standard-link.log" 2>&1
for d in "$q" "$w/standard/userland"; do
    dxrcheck "$d/dsh.dxr"
    d6block-v1452 -x "$d/dsh.dxr" "$d/dsh-v60.block.dxr"
done
sha256sum "$w/control-v54.dxr" "$q/dsh.dxr" "$q/DSHOVL02" "$w/control-standard-v54.dxr" "$w/standard/userland/dsh.dxr"
