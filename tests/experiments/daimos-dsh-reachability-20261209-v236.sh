#!/bin/sh
# Read-only diagnostic for the private monolithic V235 build.
# Usage: script /path/to/private-build-root
set -eu
: "${PDP10_PREFIX:?}" "${1:?private build root required}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
b=$(CDPATH= cd -- "$1" && pwd)
w=$(mktemp -d "$TMPDIR/dsh-reachability-v236.XXXXXX")
echo "V236 evidence: $w"
python3 - "$b" "$w" <<'PY'
import pathlib,shlex,subprocess,sys,os
b,w=map(pathlib.Path,sys.argv[1:])
binpath=pathlib.Path(os.environ['PDP10_PREFIX'])/'bin'
args=shlex.split(next(l for l in (b/'line.log').read_text().splitlines()
    if l.startswith('dlink ')))
inputs=[pathlib.Path(a) for a in args if a.endswith('.dobj')]
assert args[-1].endswith('/libgcc.a')
for f in inputs:
    n=f.stem
    src=f.with_suffix('.s')
    if n=='syscall':
        src=f.with_name('syscall-selected-v1.s')
    elif not src.exists():
        src=b/'line/userland'/f.parent.name/(n+'.s')
    marked=w/(n+'.marked.s')
    marked.write_text(src.read_text()+'\n.text\nreach_text_end_v222:\n')
    subprocess.run([str(binpath/'das'),'-F','-C','-L',
        str(w/(n+'.marked.labels')),'-O',str(w/(n+'.marked.dobj')),
        str(marked)],check=True)
    assert (w/(n+'.marked.dobj')).read_bytes()==f.read_bytes(),n
    with (w/(n+'.dump')).open('w') as out:
        subprocess.run([str(binpath/'pdp10-objdump'),'-h','-t','-r',
            str(f)],stdout=out,check=True)
args=args[:-1]
args[0]=str(binpath/'dlink')
args[args.index('-o')+1]=str(w/'noarchive.dxr')
args[args.index('-M')+1]=str(w/'noarchive.map')
subprocess.run(args,check=True)
for ext in ('dxr','map'):
    assert (w/('noarchive.'+ext)).read_bytes()==(
        b/'line-build/userland'/('dsh.'+ext)).read_bytes(),ext
print('All objects reassembled identically; no-archive link image/map identical')
PY
mkdir -p "$w/input"
ln -s "$b/line.log" "$w/input/build.log"
python3 "$base/daimos-dsh-reachability-20261209-v222.py" "$w/input" "$w" > "$w/report.txt"
cat "$w/report.txt"
