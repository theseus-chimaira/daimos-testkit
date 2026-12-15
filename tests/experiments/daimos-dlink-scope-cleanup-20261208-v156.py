#!/usr/bin/env python3
"""Rebuild both complete V156 overlay pairs from the exact retained objects."""
import os
import pathlib
import struct
import subprocess
import sys
import tempfile

repo = pathlib.Path(os.environ['DAIMOS_REPO'])
pre = pathlib.Path(os.environ['PDP10_PREFIX']) / 'bin'
base = pathlib.Path(sys.argv[1]).resolve()
link = pathlib.Path(sys.argv[2]).resolve()
q = base / 'build/userland/dsh-overlay-chained'
d = base / 'build/userland/dsh'
pack = pre / 'ovlpack'
tmp = pathlib.Path(os.environ.get('TMPDIR') or str(pathlib.Path.home() / 'tmp'))
w = pathlib.Path(tempfile.mkdtemp(prefix='dlink-scope-cleanup-v156.', dir=tmp))
print('Evidence:', w, flush=True)
objects = [d / (n + '.dobj') for n in ('libc/crt0', 'libc/syscall', 'libc/gcc_startup',
           'dsh/dsh_var_pdp6', 'dsh/dsh_s6_pdp6_v20', 'libc/u', 'libc/text',
           'dsh/dsh_s6', 'dsh/dsh_env', 'dsh/dsh_heap', 'dsh/dsh_exec', 'dsh/dsh', 'libc/s6_getopt-v1')]
objects += [q / (n + '.dobj') for n in ('dispatch', 'loader', 'interactive-dispatch')]
gcc = next(line.split()[0] for line in (base / 'control.log').read_text().splitlines()
           if ' -S dsh/dsh_exec.c ' in line)
libgcc = subprocess.check_output([gcc, '-march=pdp6', '-mcpu=pdp6', '-print-libgcc-file-name'], text=True).strip()
libs = [base / 'archive-v74/libc/libc.a', libgcc]
static = [q / 'init.dobj', q / 'parse.dobj']
interactive = [q / 'interactive.dobj']


def run(args, logfile):
    p = subprocess.run(list(map(str, args)), capture_output=True, text=True)
    logfile.write_text(p.stdout + p.stderr)
    if p.returncode:
        print(p.stdout + p.stderr)
        raise SystemExit(p.returncode)


def rebuild(name, strip):
    b = w / name
    b.mkdir()
    extra = []
    if strip:
        extra = ['--strip-unused']
        for p in static + interactive:
            extra.extend(['--keep-imports', p])
    prefix = [link, '--daimos-uuo-relax', '-b', '020', '--fold-plan', q / 'resident.fold'] + extra
    opts = [pack, '--manifest-symbol', 'das_overlay_manifest', '--window-symbol', 'das_overlay_window']
    def resident(stem, manifests):
        run(prefix + ['-o', b / (stem + '.dxr'), '-M', b / (stem + '.map')] + objects + manifests + libs,
            b / (stem + '.log'))
    def assemble(directory, target):
        run([pre / 'das', '-F', '-C', '-O', target, directory / 'manifest.s'], b / (target.stem + '.log'))
    resident('pre', [q / 'placeholder.dobj', q / 'interactive-placeholder.dobj'])
    stat_opts = ['--stream-order', '0,1', '--resident-map', b / 'pre.map', '--resident-image', b / 'pre.dxr']
    run(opts + stat_opts + ['--capacity', (base / 'window.txt').read_text().strip(), '--dlink', link, '--out', b / 'overlays'] + static,
        b / 'static-build.log')
    assemble(b / 'overlays', b / 'manifest.dobj')
    resident('mid', [b / 'manifest.dobj', q / 'interactive-placeholder.dobj'])
    run(opts + stat_opts + ['--verify-bundle', b / 'overlays/DOVL', '--final-map', b / 'mid.map', '--final-image', b / 'mid.dxr'], b / 'static-verify.log')
    dyn_opts = ['--dynamic-window', '--manifest-symbol', 'dsh_interactive_manifest', '--stream-order', '0', '--resident-map', b / 'mid.map', '--resident-image', b / 'mid.dxr']
    run(opts + dyn_opts + ['--capacity', (base / 'interactive-window.txt').read_text().strip(), '--dlink', link, '--out', b / 'interactive'] + interactive,
        b / 'interactive-build.log')
    assemble(b / 'interactive', b / 'interactive-manifest.dobj')
    resident('dsh', [b / 'manifest.dobj', b / 'interactive-manifest.dobj'])
    run(opts + dyn_opts + ['--verify-bundle', b / 'interactive/DOVL', '--final-map', b / 'dsh.map', '--final-image', b / 'dsh.dxr'], b / 'interactive-verify.log')
    (b / 'DSHOVL').write_bytes((b / 'overlays/DOVL').read_bytes() + (b / 'interactive/DOVL').read_bytes())
    run([pre / 'dxrcheck', b / 'dsh.dxr'], b / 'dxrcheck.log')
    h = struct.unpack('<3Q', (b / 'dsh.dxr').read_bytes()[:24])
    print(name, 'initial', (h[1] >> 18) + (h[1] & 0o77777) + 0o2020, flush=True)
    print((b / 'dsh.log').read_text(), end='', flush=True)
    return b

control = rebuild('control-v76', False)
strip = rebuild('strip-v76', True)
for name in ('dsh.dxr', 'DSHOVL', 'dsh.map'):
    retained = q / name
    print(name, 'control equals retained input:',
          (control / name).read_bytes() == retained.read_bytes() if retained.is_file() else 'not supplied',
          'strip equals control:', (strip / name).read_bytes() == (control / name).read_bytes())
print('Both complete overlay bundle validations PASS')
