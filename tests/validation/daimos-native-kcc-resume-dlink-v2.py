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

original, fixtures, work = (Path(s).resolve() for s in sys.argv[1:])
oldboot = original / 'boot'
boot = work / 'boot'
boot.mkdir(parents=True)
for name in ('media',):
    shutil.copytree(oldboot / name, boot / name)
for name in ('stage1-dsk.pt', 'kinit.block.words', 'drum-empty.words'):
    shutil.copy2(oldboot / name, boot / name)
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
linker = fixtures / 'link-build-v2/userland/dlink.dxr'
run(['dxrcheck', str(linker)])
replaced = 0
for i, arg in enumerate(args):
    if arg.startswith('/OPTION/BASE/EXEC/DLINK:'):
        args[i] = '/OPTION/BASE/EXEC/DLINK:' + str(linker) + ':555:dxr'
        replaced += 1
assert replaced == 1
args += ['-D', '/OPTION/SOURCE/KCC/BUILD:0777', '-D', '/CONFIG/LINKTEST:0777']
for f in completed:
    args += ['-f', '/OPTION/SOURCE/KCC/BUILD/' + f + ':' + str(fixtures / 'completed-v1' / f) + ':644:binwords']
for f in ('CRT0.DOBJ', 'BOOT.DOBJ', 'SYS.DOBJ', 'HELP.DOBJ', 'DAIMOS-DRIVER.DOBJ', 'KCPP1.DARC', 'KCPP2.DARC', 'KCPP3.DARC', 'LIBC.DARC'):
    args += ['-f', '/CONFIG/LINKTEST/' + f + ':' + str(fixtures / f) + ':644:binwords']
args += ['-f', '/CONFIG/LINKTEST/HOST.DXR:' + str(fixtures / 'KCPP.DXR') + ':644:binwords']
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
(boot / 'resume-v2.ini').write_text(ini)
# Check the exact failed inputs first, using short paths to fit DSH.
command = 'DLINK --DAIMOS-UUO-RELAX -B 020 -O KCPP.DXR CRT0.DOBJ BOOT.DOBJ SYS.DOBJ HELP.DOBJ DAIMOS-DRIVER.DOBJ KCPP1.DARC KCPP2.DARC KCPP3.DARC LIBC.DARC; ECHO STATUS:$?'
assert len(command) <= 180
(work / 'probes').write_text('''probe native-link-cwd-v1
command CD /CONFIG/LINKTEST; ECHO STATUS:$?
line ^STATUS:0$
end
probe native-link-kcpp-v2
command ''' + command + '''
line ^STATUS:0$
not_contains DLINK:
timeout 7200
end
probe native-link-kcpp-stat-v2
command STAT KCPP.DXR; ECHO STATUS:$?
line ^STATUS:0$
end
''')
print('REPLAY_MEDIA_READY', flush=True)
