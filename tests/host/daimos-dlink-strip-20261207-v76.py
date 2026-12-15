#!/usr/bin/env python3
"""Whole-object GC: real DAS objects, archives and independent pruned links."""
import os
import pathlib
import struct
import subprocess
import tempfile

repo = pathlib.Path(os.environ['DAIMOS_REPO'])
pre = pathlib.Path(os.environ['PDP10_PREFIX']) / 'bin'
tmp = pathlib.Path(os.environ.get('TMPDIR') or str(pathlib.Path.home() / 'tmp'))
tmp.mkdir(parents=True, exist_ok=True)
w = pathlib.Path(tempfile.mkdtemp(prefix='dlink-strip-test-v76.', dir=tmp))
print('Evidence:', w, flush=True)
link = w / 'dlink-v76'
subprocess.run([os.environ.get('HOST_CC', 'cc'), '-std=c89', '-O2', '-Wall',
                '-Wextra', '-Werror', '-o', str(link),
                str(repo.parent / 'daimos-tools/dlink.c'), str(repo.parent / 'daimos-tools/dobj.c')], check=True)
count = 0


def asm(name, source):
    p = w / (name + '.s')
    p.write_text(source, encoding='ascii')
    o = p.with_suffix('.dobj')
    subprocess.run([str(pre / 'das'), '-F', '-C', '-O', str(o), str(p)], check=True)
    return o


def arc(name, *objects):
    p = w / (name + '.darc')
    subprocess.run([str(pre / 'darc'), '-o', str(p), *map(str, objects)], check=True)
    return p


def build(name, objects, *options, fail=False, base='020'):
    global count
    p = w / (name + '.dxr')
    m = p.with_suffix('.map')
    r = subprocess.run([str(link), '-b', base, '-o', str(p), '-M', str(m),
                        *map(str, options), *map(str, objects)], capture_output=True, text=True)
    p.with_suffix('.log').write_text(r.stdout + r.stderr)
    assert (r.returncode != 0) == fail, (name, r.returncode, r.stderr)
    if fail:
        assert not p.exists() and not m.exists(), name
    else:
        subprocess.run([str(pre / 'dxrcheck'), str(p)], check=True, stdout=subprocess.DEVNULL)
    count += 1
    return p, m


def same(a, b):
    assert a[0].read_bytes() == b[0].read_bytes(), (a, b)
    assert a[1].read_bytes() == b[1].read_bytes(), (a, b)


def sizes(p):
    words = struct.unpack('<3Q', p.read_bytes()[:24])
    return words[1] >> 18, words[1] & 0o77777


def names(p):
    return set(line.split()[0] for line in p.read_text().splitlines())


root = asm('root-v76', '''.text
.globl _start
.entry _start
.extern LIVE, UNUSED
_start:
        movei 1,LIVE
        halt .
.data
        .word CALLBACK,,STATE
''')
leaf = asm('leaf-v76', '''.text
.globl LEAF
LEAF:   movei 1,42
        popj 17,
''')
live = asm('live-v76', '''.text
.globl LIVE
LIVE:   pushj 17,LEAF
        popj 17,
''')
callback = asm('callback-v76', '''.text
.globl CALLBACK
CALLBACK: popj 17,
''')
state = asm('state-v76', '''.bss
.globl STATE
STATE: .block 12
''')
dead_a = asm('dead-a-v76', '''.text
.globl DEAD_A
DEAD_A: pushj 17,DEAD_B
        pushj 17,UNRESOLVED_DEAD
        popj 17,
.data
        .word 123
.bss
        .block 20
''')
dead_b = asm('dead-b-v76', '''.text
.globl DEAD_B
DEAD_B: pushj 17,DEAD_A
        pushj 17,DEAD_ARCHIVE
        popj 17,
''')
dead_archive = asm('dead-archive-v76', '''.text
.globl DEAD_ARCHIVE
DEAD_ARCHIVE: halt .
''')
extra = asm('extra-v76', '''.text
.globl EXTRA
EXTRA:  popj 17,
''')
providers = arc('providers-v76', dead_archive, live, extra)
# An archive selected by the root depends on a directly listed object
# that is not referenced by any other explicit object. A naive prepass
# pruning explicit objects before archive extraction loses LEAF.
reference = build('reference-v76', [root, leaf, callback, state, providers])
actual = build('actual-v76', [root, dead_a, leaf, dead_b, callback, state, providers],
               '--strip-unused')
same(actual, reference)
assert names(actual[1]) == {'_start', 'LIVE', 'LEAF', 'CALLBACK', 'STATE'}
assert sizes(actual[0]) == (8, 0o12)
assert 'stripped 2 objects' in actual[0].with_suffix('.log').read_text()
build('ordinary-unresolved-v76', [root, dead_a, leaf, dead_b, callback, state, providers], fail=True)
build('live-unresolved-v76', [root, leaf, state, providers], '--strip-unused', fail=True)
# Explicit root from an archive is retained even without a relocation.
keep = build('keep-v76', [root, leaf, callback, state, providers], '--strip-unused', '--keep-symbol', 'EXTRA')
assert names(keep[1]) == names(actual[1]) | {'EXTRA'}
assert sizes(keep[0]) == (9, 0o12)
build('bad-keep-v76', [root, leaf, callback, state, providers], '--strip-unused', '--keep-symbol', 'MISSING', fail=True)
build('keep-without-gc-v76', [root, leaf, callback, state, providers], '--keep-symbol', 'EXTRA', fail=True)
# An external overlay needs a veneer that a resident direct call can
# relax. Its words are not in the resident image. Its unused EXTERN
# does not create an import root.
veneer = asm('veneer-v76', '''.text
.globl dsys_exit
 dsys_exit: .word 040040000000
        popj 17,
''')
crt = asm('crt-v76', '''.text
.globl _start
_start: pushj 17,dsys_exit
        halt .
''')
no_veneer = build('no-veneer-v76', [crt], '--daimos-uuo-relax')
stripped = build('strip-veneer-v76', [crt, veneer], '--strip-unused', '--daimos-uuo-relax')
same(stripped, no_veneer)
overlay = asm('overlay-v76', '''.text
.globl OVERLAY
.entry OVERLAY
.extern ABSENT
OVERLAY: pushj 17,dsys_exit
        movei 1,EXTRA
        popj 17,
''')
retained = build('overlay-root-v76', [crt, veneer, providers], '--strip-unused', '--daimos-uuo-relax',
                 '--keep-imports', overlay)
assert names(retained[1]) == {'_start', 'dsys_exit', 'EXTRA'}
assert sizes(retained[0]) == (5, 0)
build('overlay-root-missing-v76', [crt, veneer], '--strip-unused', '--daimos-uuo-relax',
      '--keep-imports', overlay, fail=True)
build('overlay-root-disabled-v76', [crt, veneer], '--keep-imports', overlay, fail=True)
# An address-taken veneer cannot be discarded. Both halves of a data
# relocation are traversed. Fixed-base addresses must be recalculated.
address = asm('address-v76', '''.text
.globl _start
.entry _start
_start: pushj 17,dsys_exit
        halt .
.data
        .word dsys_exit,,dsys_exit
''')
same(build('address-gc-v76', [address, veneer, extra], '--strip-unused', '--daimos-uuo-relax'),
     build('address-ref-v76', [address, veneer], '--daimos-uuo-relax'))
# Full TEXT/DATA/BSS extent and relocation bitmap must agree at base 0.
relroot = asm('relroot-v76', '''.text
.globl _start
.entry _start
_start: movei 1,LEAF
        halt .
.data
        .word STATE
''')
same(build('relocatable-gc-v76', [relroot, extra, state, leaf], '--strip-unused', base='0'),
     build('relocatable-ref-v76', [relroot, state, leaf], base='0'))
# Existing fold plan compatibility: retaining or dropping either side
# of an independently validated fold must never point into discarded text.
foldroot = asm('foldroot-v76', '''.text
.globl _start
.entry _start
_start: pushj 17,F1
        halt .
''')
f1 = asm('f1-v76', '''.text
.globl F1
F1:     movei 1,7
        popj 17,
''')
f2 = asm('f2-v76', '''.text
.globl F2
F2:     movei 1,7
        popj 17,
''')
foldref = build('foldref-v76', [foldroot, f1])
for donor, anchor in [(f1, f2), (f2, f1)]:
    plan = w / ('fold-' + donor.stem + '.plan')
    plan.write_text('P10FOLD1\nFOLD\t%s\t0\t%s\t0\t2\n' % (donor, anchor))
    same(build('fold-gc-' + donor.stem, [foldroot, f1, f2], '--strip-unused', '--fold-plan', plan), foldref)
foldboth = asm('foldboth-v76', '''.text
.globl _start
.entry _start
_start: pushj 17,F1
        pushj 17,F2
        halt .
''')
plan = w / 'fold-keep-v76.plan'
plan.write_text('P10FOLD1\nFOLD\t%s\t0\t%s\t0\t2\n' % (f2, f1))
same(build('fold-both-gc-v76', [foldboth, extra, f1, f2], '--strip-unused', '--fold-plan', plan),
     build('fold-both-ref-v76', [foldboth, f1, f2], '--fold-plan', plan))
# DOBJ3 whole-word symbol relocations are also dependency edges.
wordroot = asm('wordroot-v76', """.text
.globl _start
.entry _start
_start: halt .
.data
        .word %WORD36(LEAF,1)
""")
same(build('word36-gc-v76', [wordroot, extra, leaf], '--strip-unused'),
     build('word36-ref-v76', [wordroot, leaf]))
# A missing provider referenced by WORD36 must not be silently ignored.
build('word36-missing-v76', [wordroot, extra], '--strip-unused', fail=True)
# Multiple explicit entry objects are roots; preserve first entry.
entry = asm('other-entry-v76', '''.text
.globl OTHER
.entry OTHER
OTHER: halt .
''')
same(build('entries-gc-v76', [entry, foldroot, extra, f1], '--strip-unused'),
     build('entries-ref-v76', [entry, foldroot, f1]))
build('no-text-root-v76', [state], '--strip-unused', fail=True)
build('archive-entry-v76', [crt, veneer, arc('entry-arc-v76', entry)], '--strip-unused',
      '--keep-symbol', 'OTHER', fail=True)
build('incompatible-v76', [crt, veneer], '--strip-unused', '-A', 'not-a-map', fail=True)
print('PASS: %d real DOBJ/DARC/DXR link cases' % count)
