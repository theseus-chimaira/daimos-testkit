#!/usr/bin/env python3
"""Re-seed private full guest media after a compiler correctness fix.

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

original, fixtures, work, runtime, candidate = (Path(s).resolve() for s in sys.argv[1:])
oldboot = original / 'boot'
boot = work / 'boot'
boot.mkdir(parents=True)
for name in ('media',):
    shutil.copytree(oldboot / name, boot / name)
for name in ('stage1-dsk.pt', 'kinit.block.words', 'drum-empty.words'):
    shutil.copy2(oldboot / name, boot / name)
# Reuse the native objects and stage sources, but boot the corrected RUN ABI.
kernel = Path(os.environ.get('KCC_RESUME_BOOT_V1', str(runtime / 'boot-stack269-v1'))).resolve()
shutil.copy2(kernel / 'kinit.block.words', boot / 'kinit.block.words')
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
assert all('/' not in f and (f.endswith(('.S', '.DOBJ', '.DARC')) or f in ('KCPP.DXR','KPARSE.DXR','KGEN.DXR','KOPT.DXR','KCC.DXR')) for f in completed)
run(['sha256sum', '-c', str(fixtures / 'completed-v1.sha256')])
run(remap(unique('mkdsk -n 4 -m clean ')))
args = unique('mkd6fs -n 4 -d ')
assert args[4] == str(oldboot / 'disk')
args[4] = str(boot / 'disk')
# An explicit formatter reserve sizes only the on-disk FCB table.
if os.getenv('KCC_RESUME_MKD6FS_V1'):
    args[0] = os.environ['KCC_RESUME_MKD6FS_V1']
    args += ['--free-fcbs', '2048']
linker = fixtures / 'link-build-v3/userland/dlink.dxr'
run(['dxrcheck', str(linker)])
replaced = 0
for i, arg in enumerate(args):
    if arg.startswith('/OPTION/BASE/EXEC/DLINK:'):
        args[i] = '/OPTION/BASE/EXEC/DLINK:' + str(linker) + ':555:dxr'
        replaced += 1
assert replaced == 1
# An assembler repair does not require recompiling or restaging KCC.
if os.getenv('KCC_RESUME_DAS_V1'):
    das = Path(os.environ['KCC_RESUME_DAS_V1']).resolve()
    for name in ('DAS', 'DAS1', 'DAS2'):
        exe = das / (name.lower() + '.dxr')
        run(['dxrcheck', str(exe)])
        path = '/OPTION/BASE/EXEC/DAS' if name == 'DAS' else '/OPTION/BASE/LIBEXEC/DAS/' + name
        found = [i for i, x in enumerate(args) if x.startswith(path + ':')]
        assert len(found) == 1, name
        args[found[0]] = path + ':' + str(exe) + ':555:dxr'
if os.getenv('DAS_PATH_REPLAY_V1'):
    fixture = Path(os.environ['DAS_PATH_REPLAY_V1']).resolve()
    args += ['-f', '/CONFIG/CCKIRWRITE-PARSE.S:' + str(fixture / 'CCKIRWRITE-PARSE.S.words') + ':644:binwords',
             '-f', '/CONFIG/REFERENCE.DOBJ:' + str(fixture / 'host.dobj') + ':644:binwords']
# Independent hosted references are test fixtures, never BUILD outputs.
if os.getenv('KCC_DOBJ_REF_V1'):
    refs = Path(os.environ['KCC_DOBJ_REF_V1']).resolve()
    args += ['-D', '/CONFIG/REF:0755']
    for f in sorted(refs.iterdir()):
        assert f.is_file() and f.name.endswith(('.DOBJ', '.DARC', '.DXR'))
        args += ['-f', '/CONFIG/REF/' + f.name + ':' + str(f) + ':644:binwords']
for program in ('DSH', 'MAKE', 'XARGS'):
    found = [i for i, x in enumerate(args) if x.startswith('/SYSTEM/EXEC/' + program + ':')]
    assert len(found) == 1
    base = runtime / 'make-recipe320-v1' if program == 'MAKE' else runtime
    if program == 'DSH' and os.getenv('DSH_TEST_BUILD_V1'):
        base = Path(os.environ['DSH_TEST_BUILD_V1']).resolve()
    args[found[0]] = '/SYSTEM/EXEC/' + program + ':' + str(base / 'userland' / (program.lower() + '.block.dxr')) + ':555:dxr'

if os.getenv('DSH_TEST_BUILD_V1'):
    # Historical candidates may still have the separate helper; new ones
    # perform completion in DSH itself.
    found = [i for i, x in enumerate(args) if x.startswith('/SYSTEM/LIBEXEC/DSHCOMP:')]
    exe = Path(os.environ['DSH_TEST_BUILD_V1']).resolve() / 'userland/dshcomp.dxr'
    if exe.is_file():
        run(['dxrcheck', str(exe)])
        entry = '/SYSTEM/LIBEXEC/DSHCOMP:' + str(exe) + ':555:dxr'
        if found:
            assert len(found) == 1
            args[found[0]] = entry
        else:
            args.extend(['-f', entry])
    else:
        for i in reversed(found):
            assert args[i - 1] == '-f'
            del args[i - 1:i + 1]

# Use the corrected bootstrap and its matching sources/runtime objects.
# Retained native objects are only the unchanged units selected by the
# old/new cross-output comparison; generation 2 verifies exact identity.
for phase in ('KCC', 'KCPP', 'KPARSE', 'KGEN', 'KOPT'):
    exe = candidate / 'bootstrap-v1' / (phase + '.dxr')
    run(['dxrcheck', str(exe)])
    path = '/OPTION/BASE/EXEC/KCC' if phase == 'KCC' else '/OPTION/BASE/LIBEXEC/KCC/' + phase
    found = [i for i, x in enumerate(args) if x.startswith(path + ':')]
    assert len(found) == 1, phase
    args[found[0]] = path + ':' + str(exe) + ':555:dxr'
staged = oldboot / 'kcc-source-v2'
replacements = 0
for i, arg in enumerate(args):
    if not arg.startswith('/OPTION/SOURCE/KCC/') or args[i-1] != '-f':
        continue
    assert ':' + str(staged) + '/' in arg, arg
    args[i] = arg.replace(':' + str(staged) + '/', ':' + str(candidate / 'staged-v1') + '/')
    assert Path(args[i].split(':')[1]).is_file(), args[i]
    replacements += 1
assert replacements > 50
args += ['-D', '/OPTION/SOURCE/KCC/BUILD:0777']
for f in completed:
    args += ['-f', '/OPTION/SOURCE/KCC/BUILD/' + f + ':' + str(fixtures / 'completed-v1' / f) + ':644:binwords']
# A second-generation recovery keeps the complete first-generation tree
# as a separate comparison baseline, never as the new BUILD outputs.
if os.getenv('KCC_RESUME_G1_V1'):
    g1 = Path(os.environ['KCC_RESUME_G1_V1']).resolve()
    run(['sha256sum', '-c', str(g1 / 'completed-v1.sha256')])
    g1names = (g1 / 'completed-v1.list').read_text().splitlines()
    assert len(g1names) == len(set(g1names))
    assert all('/' not in f and f.endswith(('.S', '.DOBJ', '.DARC', '.DXR')) for f in g1names)
    args += ['-D', '/OPTION/SOURCE/KCC/BUILD-G1:0777']
    for f in g1names:
        args += ['-f', '/OPTION/SOURCE/KCC/BUILD-G1/' + f + ':' + str(g1 / 'completed-v1' / f) + ':644:binwords']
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
syms = {a[0]: a[1] for l in (kernel / 'kcore.map').read_text().splitlines() if len(a := l.split()) >= 2}
fields = ('mach_invalid_uuo_word','mach_invalid_uuo_pc','proc_current_slot','proc_current_ptr','mach_user_sp','mach_kernel_sp','mach_syscall_save','proc_stack_highwater','vm_pdp6_apr')
ini = ini.replace('\ngo 020\nexit\n', '\ngo 020\nexamine FLAGS\nexamine 0-17\nexamine 40-41\n' + ''.join('examine ' + syms[k] + '\n' for k in fields) + 'exit\n')
(boot / 'resume-assignment-v1.ini').write_text(ini)
print('RESUME_MEDIA_READY', flush=True)
