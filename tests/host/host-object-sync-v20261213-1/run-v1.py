#!/usr/bin/env python3
"""Check canonical host object tools and the preserved TEXT boundary rule."""
import os
import pathlib
import struct
import subprocess
import tempfile

root = pathlib.Path(os.environ['DAIMOS_REPO'])
bootstrap = pathlib.Path(os.environ.get('DAIMOS_TOOLS_REPO', str(root.parent/'daimos-tools')))
a = root/'tools/host'
names = ('dlink.c', 'dlink-strip-v1.inc', 'dobj.c', 'dobj.h',
         'darc.c', 'pdp10-objdump.c', 'p10fold.c', 'p10objopt.c',
         'p10stack-policy-v20261212-2.inc')
for name in names:
    assert (a/name).read_bytes() == (bootstrap/name).read_bytes(), name
print('PASS nine shared object-tool source files match')
tmp = pathlib.Path(os.environ.get('TMPDIR') or str(pathlib.Path.home()/'tmp'))
tmp.mkdir(parents=True, exist_ok=True)
with tempfile.TemporaryDirectory(prefix='host-object-sync-v1-', dir=tmp) as path:
    w = pathlib.Path(path)
    def run(args):
        p = subprocess.run(list(map(str,args)), capture_output=True, text=True)
        assert p.returncode == 0, (args,p.stderr)
        return p.stdout
    def obj(name, source):
        s = w/(name+'.s'); o = w/(name+'.dobj')
        s.write_text(source, encoding='ascii')
        run(['das','-F','-C','-O',o,s])
        return o
    rootobj = obj('boundary', '.text\n.entry start\nstart: jrst end\n'
                  'before: .word start-1\nafter: .word end+2\nend: halt .\n')
    anchor = obj('anchor','.text\n.globl anchor\nanchor: movei 1,7\npopj 17,\n')
    donor = obj('donor','.text\n.globl donor\ndonor: movei 1,7\npopj 17,\n')
    plan = w/'fold.plan'
    plan.write_text('P10FOLD1\nFOLD\t%s\t0\t%s\t0\t2\n'%(donor,anchor))
    for tag, src in [('integrated', a),('bootstrap',bootstrap)]:
        exe = w/('dlink-'+tag)
        run([os.environ.get('CC','cc'),'-std=c99','-O2','-Wall','-Wextra','-Werror',
             '-o',exe,src/'dlink.c',src/'dobj.c'])
        for base in (0o20,0o1000):
            out = w/('%s-%o.dxr'%(tag,base))
            run([exe,'-b','0%o'%base,'--fold-plan',plan,'-o',out,rootobj,anchor,donor])
            v = [x for x, in struct.iter_unpack('<Q',out.read_bytes())]
            assert v[1] >> 18 == 6 and v[2] >> 18 == 6
            assert v[4:6] == [base-1,base+5], v
            run(['dxrcheck',out])
            if tag == 'bootstrap':
                assert out.read_bytes() == (w/('integrated-%o.dxr'%base)).read_bytes()
            print('PASS %s folded TEXT boundary at %06o'%(tag,base))
