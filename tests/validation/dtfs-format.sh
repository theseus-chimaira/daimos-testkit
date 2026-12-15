#!/bin/sh
# Current host and target MKFS share the stateless one-word ID generator.
set -eu
: "${DAIMOS_REPO:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dtfs-format.XXXXXXXX")
echo "DTFS format evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
repo=$DAIMOS_REPO
lib=$repo/userland/libc
${HOST_CC:-cc} -std=c99 -O2 -Wall -Wextra -Werror -o "$w/mkdtfs" -I"${PDP10_TOOLS_REPO:-$repo/../daimos-tools}" "$repo/tools/host/mkdtfs.c" "$lib/volume_id.c" "$lib/volume_id_time.c"
python3 - "$w" <<'PY'
from pathlib import Path
import struct, subprocess, sys, time
w=Path(sys.argv[1]); tool=w/'mkdtfs'; mask=(1<<36)-1

def scramble(raw):
    x=raw^(raw>>17)
    x=x*0o325471563215 & mask
    x^=x>>13
    return ((x<<11)|(x>>25)) & mask

def read_word(data,i):
    hi,lo=struct.unpack_from('<II',data,i*8)
    assert hi<=0o777777 and lo<=0o777777
    return hi<<18|lo

ids=[]
for site in (17,18):
    path=w/('site-%s.tap'%site)
    before=(int(time.time())-946684800)//4
    subprocess.run([str(tool),'-s',str(site),'-o',str(path)],check=True)
    after=(int(time.time())-946684800)//4
    data=path.read_bytes()
    assert len(data)==0o1102*128*8
    h=[read_word(data,i) for i in range(128)]
    assert h[0]==0o446466575400 and h[1]
    assert h[1] in {scramble((slot<<6)|site) for slot in range(before,after+1)}
    assert h[2]==mask^h[0]^h[1] and h[3]==0 and h[4]==h[2]^0o246134572610
    assert not any(h[5:])
    d=0o144*128
    assert read_word(data,d+127)==0o446446630000
    assert read_word(data,d)==0o36<<31 and read_word(data,d+14)==0o36<<21
    assert read_word(data,d+82)==(0o35<<11)|(0o35<<6)|(0o35<<1)
    assert subprocess.run([str(tool),'-s',str(site),'-o',str(path)],capture_output=True).returncode
    assert data==path.read_bytes()
    ids.append(h[1])
assert ids[0]!=ids[1]
for args in ([],['--durable'],['-s','64'],['-s','-1'],['-s',''],['-s','X']):
    dest=w/'invalid.tap'
    assert subprocess.run([str(tool),*args,'-o',str(dest)],capture_output=True).returncode
    assert not dest.exists()
print('PASS: independent time/site ID oracle, complete native media, old/invalid CLI refusal, immutable existing file')
PY
incs="-I${PDP10_TOOLS_REPO:-$repo/../daimos-tools}"
for d in userland/exec userland/libc system/kernel/proc system/kernel/fs system/kernel/core system/kernel/storage; do
    incs="$incs -I$repo/$d"
done
${HOST_CC:-cc} -std=c89 -O2 -Wall -Wextra -Werror -Wno-unused-function -DDAIMOS_CMD_PROGRAM=CMD_PROGRAM_MKFS_DTFS -DDAIMOS_CMD_TOKEN=MKFS_DTFS $incs -o "$w/mkfs-target" "$base/daimos-dtfs-mkfs-identity-clear-v1520.c" "$repo/userland/exec/commands.c" "$lib/volume_id.c" "$lib/volume_id_time.c"
"$w/mkfs-target"
sh "$base/daimos-dtfs-v2-probe-v1555.sh"
