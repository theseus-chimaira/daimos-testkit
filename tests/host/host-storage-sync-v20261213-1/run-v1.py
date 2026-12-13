#!/usr/bin/env python3
"""Check synchronized host storage tools on private images."""
import os
import pathlib
import struct
import subprocess
import tempfile

root = pathlib.Path(os.environ['DAIMOS_REPO'])
bootstrap = pathlib.Path(os.environ.get('DAIMOS_TOOLS_REPO', str(root.parent/'daimos-tools')))
names = ('mkdsk.c', 'mkd6fs.c', 'd6fsck.c', 'd6maint.c', 'd6maint.h',
         'mktsfs.c', 'tsfscheck.c', 'tsfs-format.c', 'tsfs-format.h',
         'd6block-codec-v1452.c', 'd6block-codec-v1452.h')
for name in names:
    assert (root/'tools/host'/name).read_bytes() == (bootstrap/name).read_bytes(), name
print('PASS eleven shared storage source files match')
binpath = pathlib.Path(os.environ['HOST_STORAGE_TOOLS'])
mask = (1 << 18)-1

def run(tool, *args, accept=True):
    p = subprocess.run([str(binpath/tool),*map(str,args)],capture_output=True,text=True)
    assert (p.returncode == 0) == accept, (tool,args,p.stdout,p.stderr)
    return p.stdout

def words(path):
    return [v for v, in struct.iter_unpack('<Q',path.read_bytes())]

tmp=pathlib.Path(os.environ.get('TMPDIR') or str(pathlib.Path.home()/'tmp'))
tmp.mkdir(parents=True,exist_ok=True)
with tempfile.TemporaryDirectory(prefix='host-storage-sync-v1-',dir=tmp) as path:
    w=pathlib.Path(path)
    empty=w/'empty.words'; empty.write_bytes(b'')
    ids=[]
    for i in range(2):
        dst=w/('disk%d'%i)
        run('mkdsk','-n',1,'-m','clean','-p',empty,'-o',dst,
            '--d6fs-layout','--logstore-blocks',0,'--badmap-blocks',0,
            '--swap-tail-blocks',0,'--spare-blocks',0,'--member-sectors','02000')
        run('mkd6fs','-n',1,'-d',dst,'--free-fcbs',128)
        run('d6fsck','-n',1,'-d',dst)
        v=words(dst/'dsk0.dsk'); base=v[7]>>18
        a=(base+v[8])*128; b=(base+v[9])*128
        identity=tuple(v[a+3:a+5])
        assert identity==tuple(v[b+3:b+5]) and any(identity)
        ids.append(identity)
    assert ids[0]!=ids[1]
    print('PASS fresh nonzero distinct D6FS identities and 128-FCB reserve option')
    compressed=w/'compressed.words'; raw=w/'raw.words'
    compressed.write_bytes(bytes(256*8))
    raw.write_bytes(b''.join(struct.pack('<Q',i+1) for i in range(127)))
    manifest=w/'manifest'; manifest.write_text('F /COMPRESSED %s 0555 0 0\nF /RAW %s 0644 0 0\n'%(compressed,raw))
    run('mktsfs','-n',1,'-i','1:2','-m',manifest,'-o',w/'tape')
    tape=w/'tape0.dta'; run('tsfscheck',tape)
    # DECtape media stores separate little-endian 18-bit halves.
    v=[(hi<<18)|lo for hi,lo in struct.iter_unpack('<II',tape.read_bytes())]
    tdir=(v[128+8]&mask)*128
    files=(v[tdir+8]&mask)*128; extents=(v[tdir+13]&mask)*128
    checked=set()
    for idx in range(v[tdir+3]):
        f=files+idx*8
        if v[f]&3 != 2:
            continue
        size=v[f+5]; first=v[f+6]>>18
        ex=extents+first*4; block=v[ex+1]&mask; flag=v[ex+2]>>18
        assert (size,flag) in ((256,1),(127,0)),(size,flag)
        if flag==1:
            assert v[block*128]==256 and 0<v[block*128+1]<=126
        bad=v.copy(); bad[block*128+2]^=1
        dst=w/('bad-%d.dta'%size)
        dst.write_bytes(b''.join(struct.pack('<II',x>>18,x&mask) for x in bad))
        run('tsfscheck',dst,accept=False)
        checked.add(size)
    assert checked=={127,256}
    print('PASS current block codec and stored/compressed file corruption rejection (0644/0555)')
