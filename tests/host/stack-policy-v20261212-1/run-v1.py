#!/usr/bin/env python3
"""Independent, small DXR control-flow cases for the host stack Policy."""
import os
import pathlib
import struct
import subprocess
import tempfile

linker = os.environ.get('DLINK', 'dlink')
root = pathlib.Path(os.environ.get('TMPDIR', str(pathlib.Path.home()/'tmp')))
root.mkdir(parents=True, exist_ok=True)

def ins(op, a=0, y=0, x=0, i=0):
    return op << 27 | a << 23 | i << 22 | x << 18 | (y & 0o777777)

def pair(n):
    return n << 18 | n

PUSH = ins(0o261, 15, 1)
POP = ins(0o262, 15, 1)
RETURN = ins(0o263, 15)
EXIT = ins(0o40)
NOP = ins(0o200, 1, 1)

def call(y): return ins(0o260, 15, y)
def jump(y): return ins(0o254, 0, y)
def add(y): return ins(0o270, 15, y)
def sub(y): return ins(0o274, 15, y)

def build_obj(path, code):
    asm = path.with_suffix('.s')
    asm.write_text('.text\n.entry start\nstart:\n' + ''.join(
        ' .word 0%012o\n' % word for word in code), encoding='ascii')
    subprocess.run(['das','-F','-C','-O',str(path),str(asm)],check=True)

def link(obj, out, *options):
    return subprocess.run([linker,'-b','020','-o',str(out),*options,str(obj)],
                          capture_output=True,text=True)

def words(path):
    return [v for v, in struct.iter_unpack('<Q',path.read_bytes())]

with tempfile.TemporaryDirectory(prefix='stack-policy-test-v1-', dir=root) as work:
    p = pathlib.Path(work)/'fixture.dxr'
    obj = p.with_suffix('.dobj')
    plain = p.with_name('plain.dxr')
    # Addresses start at 020; subroutines at 024 and 027.
    positives = [
        ('nested calls', [PUSH,call(0o24),POP,EXIT,PUSH,call(0o31),POP,RETURN,NOP,PUSH,POP,RETURN], 5),
        ('fixed allocation', [add(0o23),sub(0o23),EXIT,pair(7)], 7),
        ('balanced loop', [PUSH,POP,ins(0o366,1,0o20),EXIT], 1),
        ('alternative paths', [ins(0o302,1),jump(0o26),PUSH,PUSH,POP,POP,EXIT], 2),
        ('always skip', [ins(0o605,1),ins(0o260,15,0),PUSH,EXIT], 1),
        ('right test never skips', [ins(0o601,1),PUSH,EXIT], 1),
        ('KCC argument homes', [call(0o22),EXIT,ins(0o262,15,6),add(0o34),ins(0o202,1,0,15),ins(0o261,15,6),PUSH,POP,ins(0o262,15,6),sub(0o34),ins(0o254,0,0,6),NOP,pair(4)], 6),
    ]
    for name, code, expected in positives:
        build_obj(obj, code)
        r = link(obj, p, '--stack-auto')
        assert r.returncode == 0, (name,r.stderr)
        actual = words(p)[2] & 0o777777
        assert actual == expected, (name, expected, actual)
        r = link(obj, plain)
        assert r.returncode == 0, r.stderr
        a,b = words(p),words(plain)
        assert a[:2] == b[:2] and a[3:] == b[3:] and a[2] >> 18 == b[2] >> 18
        print('PASS', name, actual)
    negatives = [
        ('recursive', [call(0o20),EXIT], 'recursive'),
        ('indirect call', [ins(0o260,15,0,1),EXIT], 'indirect'),
        ('dynamic adjustment', [ins(0o270,15,1),EXIT], 'dynamic'),
        ('growing loop', [PUSH,jump(0o20)], 'inconsistent'),
        ('inconsistent join', [ins(0o302,1),PUSH,EXIT], 'inconsistent'),
        ('unbalanced return', [call(0o22),EXIT,PUSH,RETURN], 'return'),
        ('underflow', [POP,EXIT], 'underflow'),
        ('explicit SP overwrite', [ins(0o201,15,0),EXIT], 'SP'),
        ('direct memory SP overwrite', [ins(0o202,1,15),EXIT], 'SP'),
        ('saved return overwrite', [call(0o22),EXIT,ins(0o202,1,0,15),RETURN], 'return'),
        ('computed jump', [ins(0o254,0,0,1)], 'computed'),
        ('XCT', [ins(0o256,0,0o20),EXIT], 'unsupported'),
        ('oversize', [add(0o22),EXIT,pair(1025)], 'bounded'),
        ('clobber KCC return', [call(0o22),EXIT,ins(0o262,15,6),ins(0o201,6),RETURN], 'AC6'),
        ('discard relocated return', [call(0o22),EXIT,ins(0o262,15,6),add(0o30),ins(0o261,15,6),sub(0o30),RETURN,NOP,pair(2)], 'return address'),
    ]
    for name, code, reason in negatives:
        build_obj(obj, code)
        before = p.read_bytes()
        r = link(obj, p, '--stack-auto')
        assert r.returncode and reason in r.stderr, (name,r.stderr)
        assert p.read_bytes() == before, name
        print('PASS rejected',name)
    # The existing output must survive policy errors, including conflicts.
    build_obj(obj, [PUSH, POP, EXIT])
    before = p.read_bytes()
    r = link(obj,p,'--stack-auto','--stack-words','8')
    assert r.returncode and p.read_bytes()==before
    r = link(obj,p,'--stack-words','8','--stack-auto')
    assert r.returncode and p.read_bytes()==before
    r = subprocess.run([linker,'-b','0','--stack-auto','-o',str(p),str(obj)],capture_output=True,text=True)
    assert r.returncode and p.read_bytes()==before
    print('PASS atomic publication and conflicting options/base rejection')
