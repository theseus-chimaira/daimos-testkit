#!/usr/bin/env python3
"""Re-seed private full guest media without recompiling completed KCC units.

Inputs are a completed, stopped full256 build and its extracted, hashed
artifacts. Preserve original media and all staged source files. Reuse the
original disk geometry and boot payload; only replace the native linker.
"""
import os
from pathlib import Path
import shlex
import shutil
import subprocess
import sys

original, fixtures, work, runtime = (Path(s).resolve() for s in sys.argv[1:])
oldboot = original / 'boot'
boot = work / 'boot'
boot.mkdir(parents=True)
for name in ('media',):
    shutil.copytree(oldboot / name, boot / name)
for name in ('stage1-dsk.pt', 'kinit.block.words', 'drum-empty.words'):
    shutil.copy2(oldboot / name, boot / name)
# Reuse the native objects and stage sources, but boot the corrected RUN ABI.
shutil.copy2(runtime / 'boot-cache-v1/kinit.block.words', boot / 'kinit.block.words')
log = (original / 'build.log').read_text()
# Only known disk/media creation commands; no execution of arbitrary log text.
lines = log.replace('\\\n', ' ').splitlines()

def unique(prefix):
    found = [line for line in lines if line.startswith(prefix)]
    if len(found) != 1:
        raise ValueError('missing or ambiguous command: ' + prefix)
    return shlex.split(found[0])

def run(args):
    print(shlex.join(args), flush=True)
    subprocess.run(args, check=True)

def remap(args):
    return [s.replace(str(oldboot), str(boot)) for s in args]

completed = (fixtures / 'completed-v1.list').read_text().splitlines()
assert completed and len(completed) == len(set(completed))
assert all('/' not in f and f.endswith(('.S', '.DOBJ', '.DARC')) for f in completed)
run(['sha256sum', '-c', str(fixtures / 'completed-v1.sha256')])
run(remap(unique('mkdsk -n 4 -m clean ')))
args = unique('mkd6fs -n 4 -d ')
assert args[4] == str(oldboot / 'disk')
args[4] = str(boot / 'disk')
linker = fixtures / 'link-build-v3/userland/dlink.dxr'
run(['dxrcheck', str(linker)])
replaced = 0
for i, arg in enumerate(args):
    if arg.startswith('/OPTION/BASE/EXEC/DLINK:'):
        args[i] = '/OPTION/BASE/EXEC/DLINK:' + str(linker) + ':555:dxr'
        replaced += 1
assert replaced == 1
for program in ('DSH', 'MAKE', 'XARGS'):
    found = [i for i, x in enumerate(args) if x.startswith('/SYSTEM/EXEC/' + program + ':')]
    assert len(found) == 1
    args[found[0]] = '/SYSTEM/EXEC/' + program + ':' + str(runtime / 'userland' / (program.lower() + '.block.dxr')) + ':555:dxr'

args += ['-D', '/OPTION/SOURCE/KCC/BUILD:0777', '-D', '/CONFIG/LINKTEST:0777']
for f in completed:
    args += ['-f', '/OPTION/SOURCE/KCC/BUILD/' + f + ':' + str(fixtures / 'completed-v1' / f) + ':644:binwords']
for f in ('CRT0.DOBJ', 'BOOT.DOBJ', 'SYS.DOBJ', 'HELP.DOBJ', 'DAIMOS-DRIVER.DOBJ', 'KCPP1.DARC', 'KCPP2.DARC', 'KCPP3.DARC', 'LIBC.DARC'):
    args += ['-f', '/CONFIG/LINKTEST/' + f + ':' + str(fixtures / f) + ':644:binwords']
args += ['-f', '/CONFIG/LINKTEST/HOST.DXR:' + str(fixtures / 'KCPP.DXR') + ':644:binwords']
# Small host-assembled boundary fixtures, independent of the compiler.
boundary = work / 'boundary-v1'
boundary.mkdir()
for count in (512, 513):
    src = boundary / ('defs%d.s' % count)
    obj = boundary / ('D%d' % count)
    src.write_text('.text\n' + ''.join('.globl G%03d\nG%03d:\n' % (i, i) for i in range(count)) + 'halt\n')
    run(['das', '-C', '-O', str(obj), str(src)])
    args += ['-f', '/CONFIG/LINKTEST/' + obj.name + ':' + str(obj) + ':644:binwords']
# A distinct unused member in each archive; archive loading itself must
# enforce the limit even when no member is extracted.
for i in range(17):
    src = boundary / ('a%02d.s' % i)
    obj = boundary / ('a%02d.dobj' % i)
    arc = boundary / ('A%02d' % i)
    src.write_text('.text\n.globl A%02d\nA%02d: halt\n' % (i, i))
    run(['das', '-C', '-O', str(obj), str(src)])
    run(['darc', '-o', str(arc), str(obj)])
    args += ['-f', '/CONFIG/LINKTEST/' + arc.name + ':' + str(arc) + ':644:binwords']
run(args)
run(['d6fsck', '-n', '4', '-d', str(boot / 'disk')])
run(['logstore', '-n', '4', '-d', str(boot / 'disk'), '--init'])
run(remap(unique('mkdsk -n 1 -m clean ')))
run(remap(unique('mkd6fs -n 1 -d ')))
run(remap(unique('mkauxstore -i ')))
for i in range(1, 4):
    run(remap(unique('mkauxstore --blank ' + str(oldboot / 'drum' / ('dsk%d.dsk' % i)) + ' ')))
ini = (oldboot / 'headless-v1.ini').read_text().replace(str(oldboot), str(boot))
ini = ini.replace('attach -q dcs0 33129', 'attach -q dcs0 ' + os.getenv('DCS_PORT', '33131')).replace('attach -q ge0 47129', 'attach -q ge0 ' + os.getenv('GE_PORT', '47131'))
assert 'set cpu 256k' in ini and not any(l.startswith('break ') for l in ini.splitlines())
# The production invalid-UUO handler may itself fail after recording the
# trap. Inspect the retained state on a natural simulator halt, rather
# than setting logical-address breakpoints which collide with user PCs.
syms = {a[0]: a[1] for l in (runtime / 'boot-cache-v1/kcore.map').read_text().splitlines() if len(a := l.split()) >= 2}
fields = ('mach_invalid_uuo_word','mach_invalid_uuo_pc','proc_current_slot','proc_current_ptr','mach_user_sp','mach_kernel_sp','mach_syscall_save','proc_stack_highwater','vm_pdp6_apr')
# Physical monitor fault record, not a logical executable breakpoint.
# Only the true executive store of the saved PC is interesting. A user
# address collision must resume without modifying the guest.
trace = ('set cpu history=8192\nbreak -w ' + syms['mach_invalid_uuo_pc'] + '\ngo 020\n'
         ':check\nif PC!=23406 goto resume\nif FLAGS&10000!=0 goto resume\n'
         'examine PC\nexamine FLAGS\nexamine 0-17\nexamine 40-41\n' +
         ''.join('examine ' + syms[k] + '\n' for k in fields) +
         'show cpu history=2048\nexit\n:resume\ngo\ngoto check\n')
ini = ini.replace('\ngo 020\nexit\n', '\n' + trace)
(boot / 'resume-v8.ini').write_text(ini)
# Check the exact failed inputs first, using short paths to fit DSH.
command = 'DLINK --DAIMOS-UUO-RELAX -B 020 -O KCPP.DXR CRT0.DOBJ BOOT.DOBJ SYS.DOBJ HELP.DOBJ DAIMOS-DRIVER.DOBJ KCPP1.DARC KCPP2.DARC KCPP3.DARC LIBC.DARC; ECHO STATUS:$?'
assert len(command) <= 180
(work / 'probes').write_text('''probe native-link-cwd-v1
command CD /CONFIG/LINKTEST; ECHO STATUS:$?
line ^STATUS:0$
end
probe native-link-kcpp-v8
command ''' + command + '''
line ^STATUS:0$
not_contains DLINK:
timeout 7200
end
probe native-link-kcpp-stat-v8
command STAT KCPP.DXR; ECHO STATUS:$?
line ^STATUS:0$
end
probe native-link-kcpp-cmp-v8
command CMP HOST.DXR KCPP.DXR; ECHO STATUS:$?
line ^STATUS:0$
timeout 600
end
''')
with (work / 'probes').open('a') as f:
    # Run boundary tests first: the large replay can expose a separate
    # invalid UUO during process return. No compiler units are rebuilt.
    probes = (work / 'probes').read_text()
    prefix, rest = probes.split('probe native-link-kcpp-v8', 1)
    boundary_probes = ''
    for tag, command, status in (
        ('defs512', 'DLINK -B 020 -O T512 D512', 0),
        ('defs513', 'DLINK -B 020 -O T513 D513', 1),
        ('archives16', 'DLINK -B 020 -O T16 D512 ' + ' '.join('A%02d' % i for i in range(16)), 0),
        ('archives17', 'DLINK -B 020 -O T17 D512 ' + ' '.join('A%02d' % i for i in range(17)), 1),
    ):
        assert len(command.split()) <= 24, command
        boundary_probes += 'probe native-link-' + tag + '-v1\ncommand ' + command + '; ECHO STATUS:$?\nline ^STATUS:' + str(status) + '$\ntimeout 900\nend\n'
(work / 'probes').write_text(prefix + boundary_probes + 'probe native-link-kcpp-v8' + rest)
print('REPLAY_MEDIA_READY', flush=True)
