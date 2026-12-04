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
shutil.copy2(runtime / 'boot-stack269-v1/kinit.block.words', boot / 'kinit.block.words')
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
    base = runtime / 'make-recipe320-v1' if program == 'MAKE' else runtime
    args[found[0]] = '/SYSTEM/EXEC/' + program + ':' + str(base / 'userland' / (program.lower() + '.block.dxr')) + ':555:dxr'

args += ['-D', '/OPTION/SOURCE/KCC/BUILD:0777', '-D', '/CONFIG/LINKTEST:0777']
for f in completed:
    args += ['-f', '/OPTION/SOURCE/KCC/BUILD/' + f + ':' + str(fixtures / 'completed-v1' / f) + ':644:binwords']
# KCPP was produced natively and verified against the host reference.
native = fixtures / 'KCPP-native-v9.DXR'
run(['cmp', str(native), str(fixtures / 'KCPP.DXR')])
args += ['-f', '/CONFIG/LINKTEST/KCPP.DXR:' + str(native) + ':644:binwords']
args += ['-f', '/CONFIG/LINKTEST/HOST.DXR:' + str(fixtures / 'KCPP.DXR') + ':644:binwords']
# Focused replay: change only the generator executable. Preserve the old
# KIR and all other original boot files for a controlled comparison.
if os.getenv('KGEN_REPLAY_DXR_V2'):
    candidate = Path(os.environ['KGEN_REPLAY_DXR_V2']).resolve()
    run(['dxrcheck', str(candidate)])
    found = [i for i, x in enumerate(args) if x.startswith('/OPTION/BASE/LIBEXEC/KCC/KGEN:')]
    assert len(found) == 1
    args[found[0]] = '/OPTION/BASE/LIBEXEC/KCC/KGEN:' + str(candidate) + ':555:dxr'
# Optional exact native KIR fixture for a focused generator replay.
if os.getenv('KGEN_REPLAY_WORDS_V1'):
    kir = Path(os.environ['KGEN_REPLAY_WORDS_V1']).resolve()
    assert kir.is_file() and kir.stat().st_size % 8 == 0
    args += ['-f', '/CONFIG/CCEVAL-V1.KIR:' + str(kir) + ':644:binwords']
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
syms = {a[0]: a[1] for l in (runtime / 'boot-stack269-v1/kcore.map').read_text().splitlines() if len(a := l.split()) >= 2}
fields = ('mach_invalid_uuo_word','mach_invalid_uuo_pc','proc_current_slot','proc_current_ptr','mach_user_sp','mach_kernel_sp','mach_syscall_save','proc_stack_highwater','vm_pdp6_apr')
ini = ini.replace('\ngo 020\nexit\n', '\ngo 020\nexamine FLAGS\nexamine 0-17\nexamine 40-41\n' + ''.join('examine ' + syms[k] + '\n' for k in fields) + 'exit\n')
(boot / 'resume-build-v4.ini').write_text(ini)
print('RESUME_MEDIA_READY', flush=True)
