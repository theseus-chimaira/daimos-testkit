#!/usr/bin/env python3
"""Use the shared phase builder and real KGEN state for v63f regression."""
import importlib.util
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
os.environ.setdefault('TMPDIR', str(Path.home() / 'tmp'))
os.environ.setdefault('KCC_SOURCE', str(Path.home() / 'git/kcc'))
os.environ.setdefault('KCC_BASE_SOURCE', os.environ['KCC_SOURCE'])
os.environ.setdefault('PDP10_TESTKIT_REPO', str(Path.home() / 'git/pdp10-testkit'))
OUT = Path(tempfile.mkdtemp(prefix='kcc-late-v63f.', dir=os.environ['TMPDIR']))
print("evidence:", OUT, flush=True)
p = HERE.parent / 'kcc-kopt-wide-v63a/run-v63a.py'
spec = importlib.util.spec_from_file_location('shared', p)
h = importlib.util.module_from_spec(spec)
spec.loader.exec_module(h)
h.WORK = OUT

def main():
    root = Path(os.environ.get('FOCUSED_SOURCE', os.environ['KCC_SOURCE']))
    flags = ['cc', '-std=c99', '-O0', '-funsigned-char',
             '-DHOST_DAIMOS=1', '-DHOST_UNIX=0', '-DKCC_PHASE_GEN=1',
             '-I' + str(root)]
    version = re.search(r'^#define KPCODE_VERSION (\d+)',
                        (root / 'cckpcode.h').read_text(), re.M)
    if version and int(version.group(1)) >= 24:
        # v65m removes the allocator entry point. Exercise its successor
        # through actual KOPT records and execution, not a private stub.
        runner = (Path(os.environ['PDP10_TESTKIT_REPO']) /
                  'tools/test-kcc-trna-v65m.py')
        env = dict(os.environ, KCC_SOURCE=str(root))
        subprocess.run([sys.executable, str(runner), '--case', '0',
                        '--case', '3', '--case', '8'], env=env, check=True)
    else:
        sources = [root / (x + '.c') for x in h.SOURCES['gen'].split() if x != 'cckgen']
        h.run(flags + [HERE / 'foldtrna.c', *sources,
                      h.STUB, '-o', OUT / 'foldtrna'], root, OUT / 'build-foldtrna.log')
        h.run([OUT / 'foldtrna'], root, OUT / 'foldtrna.log')
        print((OUT / 'foldtrna.log').read_text(), end='')
    optflags = [x.replace('KCC_PHASE_GEN', 'KCC_PHASE_OPT') for x in flags]
    sources = [root / (x + '.c') for x in h.SOURCES['opt'].split() if x != 'cckopt']
    h.run(optflags + [HERE / 'output.c', *sources,
                     h.STUB, '-o', OUT / 'output'], root, OUT / 'build-output.log')
    for target in (0, 1):
        outputs = []
        for optimize in (0, 1):
            result = subprocess.check_output([OUT / 'output', str(optimize), str(target)])
            (OUT / ('output-%d-%d.s' % (target, optimize))).write_bytes(result)
            outputs.append(result.splitlines(keepends=True))
        # Only the two initial unskipped self-copies disappear. A simulated
        # PDP-6 DMOVE uses two scalar instructions; KI10 uses one DMOVE.
        removed = 2 if target else 3
        assert outputs[1] == outputs[0][removed:], (target, outputs)
    print('PASS KOPT self-copy output: -O/-n; PDP-6/KI10; skip slots/opcode flags')

if __name__ == '__main__':
    main()
