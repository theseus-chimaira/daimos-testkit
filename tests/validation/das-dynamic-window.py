#!/usr/bin/env python3
"""Exercise the explicit dynamic-window packer contract with actual DXRs."""
import argparse
import os
from pathlib import Path
import struct
import subprocess
import sys
import tempfile

p = argparse.ArgumentParser(description=__doc__)
p.add_argument('--das-root', type=Path, required=True)
p.add_argument('--prefix', type=Path, required=True)
a = p.parse_args()
root = Path(os.environ.get('TMPDIR') or str(Path.home() / 'tmp'))
root.mkdir(parents=True, exist_ok=True)
w = Path(tempfile.mkdtemp(prefix='das-dynamic-window.', dir=root))
print('Evidence:', w, flush=True)
tool = [str(a.prefix / "bin/ovlpack"), "--manifest-symbol", "das_overlay_manifest", "--window-symbol", "das_overlay_window"]

def run(name, cmd, fail=False):
    r = subprocess.run([str(x) for x in cmd], capture_output=True, text=True)
    (w / (name + '.log')).write_text(r.stdout + r.stderr)
    if (r.returncode != 0) != fail:
        raise RuntimeError(name + ': ' + r.stdout + r.stderr)
    print('PASS', name, flush=True)


def assemble(name, source):
    src = w / (name + '.s')
    obj = w / (name + '.dobj')
    src.write_text(source, encoding='ascii')
    run('assemble-' + name, [a.prefix/'bin/das', '-C', '-O', obj, src])
    return obj


def link(name, *objs):
    run('link-' + name, [a.prefix/'bin/dlink', '-b', '020', '-o',
        w/(name+'.dxr'), '-M', w/(name+'.map'), *objs])


def layout(name):
    return ['--resident-map', w/(name+'.map'), '--resident-image', w/(name+'.dxr')]


def verify(name, pre, final, bundle, flags, fail=False):
    run(name, tool + flags + layout(pre) + ['--verify-bundle', bundle,
        '--final-map', w/(final+'.map'), '--final-image', w/(final+'.dxr')], fail)


resident = assemble('resident', '.text\n.globl _start\n.entry _start\n_start: popj 17,\n.bss\n.globl das_overlay_window\ndas_overlay_window: .block 0o100\n')
image = assemble('image', '.text\n.entry sample\nsample: movei 1,42\n popj 17,\n')
static_flags = ['--stream-order','0']
dynamic_flags = static_flags + ['--dynamic-window','--manifest-symbol','optional_manifest']
for name, flags in [('static', []), ('dynamic', ['--manifest-symbol','optional_manifest'])]:
    run('placeholder-'+name, tool + flags + ['--placeholder',w/(name+'-placeholder.s'),'--count','1'])
    run('assemble-placeholder-'+name, [a.prefix/'bin/das','-C','-O',w/(name+'-placeholder.dobj'),w/(name+'-placeholder.s')])
link('pre', resident, w/'static-placeholder.dobj', w/'dynamic-placeholder.dobj')
run('static-build',tool+static_flags+layout('pre')+['--capacity','64','--dlink',a.prefix/'bin/dlink','--out',w/'static',image])
run('assemble-static-manifest',[a.prefix/'bin/das','-C','-O',w/'static.dobj',w/'static/manifest.s'])
link('mid', resident, w/'static.dobj', w/'dynamic-placeholder.dobj')
verify('static-verify','pre','mid',w/'static/DOVL',static_flags)
run('dynamic-build',tool+dynamic_flags+layout('mid')+['--capacity','512','--dlink',a.prefix/'bin/dlink','--out',w/'dynamic',image])
run('assemble-dynamic-manifest',[a.prefix/'bin/das','-C','-O',w/'dynamic.dobj',w/'dynamic/manifest.s'])
link('final',resident,w/'static.dobj',w/'dynamic.dobj')
verify('dynamic-verify','mid','final',w/'dynamic/DOVL',dynamic_flags)
raw = (w/'mid.dxr').read_bytes()
_, sizes = struct.unpack_from('<QQ', raw)
base = (16 + (sizes >> 18) + (sizes & 0o77777) + 1024 + 1023) & ~1023
bundle = (w/'dynamic/DOVL').read_bytes()
assert struct.unpack_from('<Q',bundle,16)[0] == (base << 18) | 512
# Wrong base, wrong mode, altered code and exhausted budget must fail.
wrong = bytearray(bundle)
struct.pack_into('<Q',wrong,16,((base+1024)<<18)|512)
(w/'wrong-base').write_bytes(wrong)
verify('wrong-base','mid','final',w/'wrong-base',dynamic_flags,True)
verify('wrong-mode','mid','final',w/'dynamic/DOVL',static_flags+['--manifest-symbol','optional_manifest'],True)
(w/'changed.dxr').write_bytes((w/'final.dxr').read_bytes()[:24]+bytes([raw[24]^1])+(w/'final.dxr').read_bytes()[25:])
(w/'changed.map').write_bytes((w/'final.map').read_bytes())
verify('changed-code','mid','changed',w/'dynamic/DOVL',dynamic_flags,True)
for name, capacity, budget in [('zero',0,16384),('overflow',16384,16384),('budget',512,base),('short',1,16384)]:
    run(name,tool+dynamic_flags+layout('mid')+['--capacity',str(capacity),'--max-user-words',str(budget),'--dlink',a.prefix/'bin/dlink','--out',w/name,image],True)
print('Dynamic window contract: two matched pairs and seven negative cases PASS')
