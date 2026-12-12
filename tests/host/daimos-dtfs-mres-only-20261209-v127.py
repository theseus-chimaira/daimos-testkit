#!/usr/bin/env python3
"""Exercise the production DTFS/TSFS link and its strict DXR rejection."""
import os
from pathlib import Path
import shlex
import subprocess
import sys
import tempfile

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'lib'))
from mres_package_v124 import read_mres

root = Path(os.environ['DAIMOS_REPO']).resolve()
prefix = Path(os.environ.get('PDP10_PREFIX', str(Path.home() / 'cross')))
tmp = Path(os.environ.get('TMPDIR', str(Path.home() / 'tmp')))
work = Path(tempfile.mkdtemp(prefix='dtfs-mres-v127.', dir=tmp))
build = work / 'system/boot/pdp6'
pkg = build / 'dtfs-mres.dobj'
mp = build / 'dtfs-mres.map'
env = dict(os.environ, PATH=str(prefix / 'bin') + ':' + os.environ['PATH'])
print('DTFS MRES evidence:', work, flush=True)
log = work / 'build.log'
with log.open('w') as stream:
    subprocess.run(['make', '-C', str(root / 'system/boot/pdp6'), '-j4',
                    'COMPILER=kcc', 'BUILD_ROOT=' + str(work),
                    'BUILD=' + str(build), 'DLINK=' + str(prefix / 'bin/dlink'),
                    str(pkg)], env=env, stdout=stream, stderr=subprocess.STDOUT,
                   check=True)
assert not (build / 'dtfs-mres.dxr').exists()
image, bss, bitmap, exports = read_mres(pkg)
codes = [(bitmap[i // 18] >> (34 - 2 * (i % 18))) & 3
         for i in range(len(image))]
assert len(exports) == 6 and any(c & 2 for c in codes)
commands = log.read_text().replace('\\\n', ' ').splitlines()
args = shlex.split(next(line for line in commands
                        if line.startswith(str(prefix / 'bin/dlink') + ' ')
                        and ' -R ' + str(pkg) + ' ' in line))
assert '-o' not in args
args[args.index('-R') + 1] = str(work / 'replay.dobj')
args[args.index('-M') + 1] = str(work / 'replay.map')
subprocess.run(args, check=True, env=env)
assert (work / 'replay.dobj').read_bytes() == pkg.read_bytes()
assert (work / 'replay.map').read_bytes() == mp.read_bytes()
args[args.index('-R') + 1] = str(work / 'rejected.dobj')
args[args.index('-M') + 1] = str(work / 'rejected.map')
result = subprocess.run(args[:1] + ['-o', str(work / 'rejected.dxr')] + args[1:],
                        text=True, capture_output=True, env=env)
assert result.returncode and 'LH18' in result.stderr
assert not any((work / ('rejected.' + ext)).exists()
               for ext in ('dobj', 'map', 'dxr'))
print('PASS: production KCC MRES, exact replay, strict DXR rejection;',
      len(image), 'image words,', bss, 'BSS,',
      sum(bool(c & 2) for c in codes), 'LH18 fixups')
