#!/usr/bin/env python3
"""Bounded native tools regressions with real libc and syscall fixtures."""
import os
from pathlib import Path
import subprocess
import tempfile

ROOT = Path(os.environ["DAIMOS_REPO"]).resolve()
NAMES = 'TR UNIQ REV OD ASCII2SIX SIX2ASCII DIS DXRINFO BENCH CPUSPEED ARGS SLEEP YES FACTOR PRIME RAND SUM CRC ID TTY SEQ MKFIFO LN'.split()
MASK = (1 << 36) - 1

def record(text, pad=0):
    out = [(1 << 30) | len(text)]
    for i in range(0, len(text), 6):
        word = 0
        for j, ch in enumerate(text[i:i+6]):
            word |= (ord(ch) - 32) << (30 - j*6)
        out.append(word | (pad if len(text[i:i+6]) < 6 else 0))
    return out

def words(values):
    return ''.join('%012o\n' % v for v in values)

with tempfile.TemporaryDirectory(prefix='native-tools-', dir=os.environ.get('TMPDIR', str(Path.home() / 'tmp'))) as tmp:
    bins = {}
    incs = [ROOT / 'userland/libc', ROOT / 'userland/exec', Path(os.environ.get('PDP10_TOOLS_REPO', str(ROOT.parent / 'daimos-tools')))]
    incs += [p for p in (ROOT / 'system/kernel').iterdir() if p.is_dir()]
    for name in NAMES:
        exe = Path(tmp) / name
        subprocess.run([os.environ.get('CC', 'cc'), '-std=c89', '-pedantic', '-Wall', '-Wextra', '-Werror',
                        '-ffunction-sections', '-fdata-sections', '-Wl,--gc-sections',
                        '-DNATIVE_TOOL=NATIVE_' + name,
                        *['-I' + str(p) for p in incs],
                        str(Path(__file__).with_name('native-tools-host.c')),
                        str(ROOT / 'userland/libc/u.c'), str(ROOT / 'userland/libc/text.c'),
                        '-o', str(exe)], check=True)
        bins[name] = exe

    def check(name, args=(), data='', out='', rc=0, **env):
        result = subprocess.run([str(bins[name]), *map(str, args)], input=data,
                                text=True, capture_output=True,
                                env={**os.environ, **env})
        assert result.returncode == rc, (name, args, result.returncode, result.stdout, result.stderr)
        assert result.stdout == out, (name, args, result.stdout, out)
        return result

    check('ARGS', ['A', 'B'], out='0: TOOL\n1: A\n2: B\n')
    check('ARGS', [''], out='0: TOOL\n1: \n')
    check('ARGS', ['A'], rc=1, WRITE_FAIL='0')
    check('PRIME', ['7'], out='PRIME\n')
    for n in (0, 1, 4, 8, 262143):
        check('PRIME', [n], out='COMPOSITE\n', rc=1)
    for n in ('-1', '262144', '7X', '', '687194767367'):
        check('PRIME', [n], rc=2)
    check('PRIME', rc=2)
    for n, expected in ((0, '0'), (1, '1'), (2, '2'), (12, '2 2 3'), (262143, '3 3 3 7 19 73')):
        check('FACTOR', [n], out=expected+'\n')
    check('FACTOR', ['262144'], rc=1)
    for n in (0, 1, 2184):
        result = check('SLEEP', [n])
        assert result.stderr == str(n*60)+'\n'
    for n in ('2185', '-1', '99999999999999', ''):
        check('SLEEP', [n], rc=1)
    check('RAND', [1, 0])
    state = 1
    expected = ''
    for _ in range(5):
        state = (state * 0o40715 + 1) & MASK
        expected += '%012o\n' % state
    check('RAND', [1, 5], out=expected)
    check('RAND', ['777777777777', 1], out='%012o\n' % ((MASK*0o40715+1)&MASK))
    check('RAND', ['1000000000000'], rc=1)
    check('RAND', ['8'], rc=1)
    check('SUM', data=words([MASK, 2]), out='000000000001\n')
    check('SUM', out='000000000000\n')
    check('SUM', ['MISSING'], rc=1)
    check('SUM', data=words([1]), READ_FAIL='1', rc=1)
    check('SUM', ['FILE'], data=words([1]), out='000000000001\n', CLOSE_FAIL='1', rc=1)
    check('OD', data=words([MASK, 1]), out='000000 777777777777\n000001 000000000001\n')
    instruction = (0o201<<27) | (3<<23) | (1<<22) | (4<<18) | 0o123456
    check('DIS', data=words([instruction]), out='000000 %012o 000201 000003 000001 000004 123456\n' % instruction)
    check('DXRINFO', ['FILE'], data=words([(0o447062<<18)|0o20, (37<<18)|7, (32<<18)|64]),
          out='ENTRY 000020\nIMAGE 000045\nBSS   000007\nTEXT  000040\nSTACK 000100\nRELOC 000002\n')
    check('DXRINFO', ['FILE'], data=words([0, 0]), rc=1)
    check('DXRINFO', ['FILE'], data=words([0o447062<<18]), rc=1)
    check('CRC', data='123456789', out='024661\n')
    check('CRC', out='177777\n')
    check('CRC', data='ABC', READ_FAIL='2', rc=1)
    check('BENCH', [0], out='0 60\n')
    check('BENCH', [10], out='10 60\n', MIDNIGHT='1')
    check('BENCH', ['X'], rc=1)
    check('BENCH', [10], TIME_FAIL='1', rc=1)
    check('CPUSPEED', out='1000\n', MIDNIGHT='1')
    check('YES', WRITE_FAIL='6', out='Y\nY\n', rc=1)
    check('YES', ['ABC', 'IGNORED'], WRITE_FAIL='5', out='ABC\n', rc=1)
    # Redirected ordinary text is S6REC; SIX2ASCII deliberately writes characters.
    check('RAND', [1, 1], REDIRECT='1', out=words(record('000000040716')))
    check('REV', data=words(record('AB C') + record('')), out=words(record('C BA') + record('')))
    check('TR', ['ABA', 'XY'], data=words(record('ABC ')), out=words(record('XYC ')))
    check('TR', ['AB', 'X'], data=words(record('ABA')), out=words(record('XBX')))
    check('TR', rc=1)
    check('UNIQ', data=words(record('A', 1)+record('A')+record('')+record('')+record('B')+record('A')),
          out=words(record('A')+record('')+record('B')+record('A')))
    check('UNIQ', data=words(record('')+record('A'*120)+record('A'*120)+record('Z')+record('A'*120)),
          out=words(record('')+record('A'*120)+record('Z')+record('A'*120)))
    check('SIX2ASCII', data=words(record('ABC')+record('')), out='ABC\n\n', REDIRECT='1')
    check('ASCII2SIX', data='ABC\r\n\nZ', out=words(record('ABC')+record('')+record('Z')))
    check('ASCII2SIX', data='a\t\n', out=words(record('!I')))
    check('ASCII2SIX', data='A'*121+'\nZ\n', out=words(record('A'*120)+record('Z')))
    for name in ('TR', 'UNIQ', 'REV', 'SIX2ASCII'):
        args = ['A', 'B'] if name == 'TR' else []
        check(name, args, data=words([(2<<30)|1, 0]), rc=1)
        check(name, args, data=words([(1<<30)|1]), rc=1)
        check(name, args, data=words(record('A'*121)), rc=1)
        check(name, args, data=words(record('')), WRITE_FAIL='0', rc=1)
        check(name, args, data=words(record('A'*120)),
              out=('A'*120+'\n' if name == 'SIX2ASCII' else words(record(('B' if name == 'TR' else 'A')*120))))
    check('ID', out='UID=42 GID=7\n')
    check('ID', ['OTHER'], rc=2)
    check('ID', PROC_FAIL='1', rc=1)
    check('ID', REDIRECT='1', out=words(record('UID=42 GID=7')))
    check('TTY', out='TTY 4\n')
    check('TTY', DETACHED='1', out='NO CONTROLLING TTY\n', rc=1)
    check('TTY', PROC_FAIL='1', rc=1)
    check('TTY', ['BAD'], rc=2)
    check('SEQ', [3], out='1\n2\n3\n')
    check('SEQ', [0, 3], out='0\n1\n2\n3\n')
    check('SEQ', [2, 3, 10], out='2\n5\n8\n')
    lo, hi = -(1 << 35), (1 << 35)-1
    check('SEQ', [hi-1, hi], out='%d\n%d\n' % (hi-1, hi))
    check('SEQ', [hi, 2, hi], out='%d\n' % hi)
    check('SEQ', [lo+1, -1, lo], out='%d\n%d\n' % (lo+1, lo))
    check('SEQ', [lo, -1, lo], out='%d\n' % lo)
    check('SEQ', [lo, hi, hi], out='%d\n-1\n%d\n' % (lo, hi-1))
    check('SEQ', [hi, lo, lo], out='%d\n-1\n' % hi)
    check('SEQ', [-3, 3], out='-3\n-2\n-1\n0\n1\n2\n3\n')
    check('SEQ', [10, -2, 0], out='10\n8\n6\n4\n2\n0\n')
    check('SEQ', [-2, -1, 2])
    check('SEQ', ['+0', '+1', '+2'], out='0\n1\n2\n')
    check('SEQ', ['-0', 0], out='0\n')
    check('SEQ', [2, 1])
    check('SEQ', [hi+1], rc=2)
    check('SEQ', [lo-1], rc=2)
    check('SEQ', [1, 0, 2], rc=2)
    check('SEQ', ['-1'])
    check('SEQ', ['-'], rc=2)
    check('SEQ', ['+'], rc=2)
    check('SEQ', [1, '-0', 2], rc=2)
    check('SEQ', [3], WRITE_FAIL='0', rc=1)
    assert check('MKFIFO', ['A', 'B']).stderr == '666\n666\n'
    assert check('MKFIFO', ['-M', '600', 'A']).stderr == '600\n'
    check('MKFIFO', ['-M', '1000', 'A'], rc=2)
    check('MKFIFO', ['-X'], rc=2)
    assert check('MKFIFO', ['--', '-X']).stderr == '666\n'
    check('MKFIFO', rc=2)
    check('MKFIFO', ['FAIL'], out='?MKFIFO FAIL\n', rc=1)
    check('LN', ['-S', 'TARGET', 'LINK'])
    check('LN', ['TARGET', 'LINK'], rc=2)
    check('LN', ['-S', 'TARGET', 'FAIL'], rc=1)
    print('PASS: all 23 native tools; numeric bounds, records, short I/O, failures and wraparound')
