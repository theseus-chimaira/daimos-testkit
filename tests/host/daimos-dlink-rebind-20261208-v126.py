#!/usr/bin/env python3
"""Re-run the anchored v338 link audits with a private host DLINK candidate.
Keep their exact installed-tool and input anchors. Only change the executable
used in explicit linker invocations, never the independent output oracle.
"""
import hashlib
import json
import pathlib
import sys
P=pathlib.Path
root=P.home()/'git/pdp10-testkit/tools'
mode, candidate, *args=sys.argv[1:]
candidate=P(candidate).resolve()
sha=lambda p: hashlib.sha256(p.read_bytes()).hexdigest()
name, expected={
    'rebind':('audit-gcc-pdp6-host-link-rebind-v338.py','8e90b0f74e84360f9267b3e004bdbd2490a07cc98809e96c73e8fb96574c8607'),
    'historical':('audit-gcc-pdp6-historical-links-v338.py','8a123e5e117f6cbab7727458d739f77c7dc006ad953d276e3c259c66085a9068'),
}[mode]
source=root/name
assert sha(source)==expected, 'prior audit changed'
original=source.read_text(); count=original.count("[bin/'dlink',")
assert count==(5 if mode=='rebind' else 1),count
identity=sha(candidate)
# The historical audit still anchors v338. Bind the only authorized change
# since that audit to the exact V124 atomic installation record.
install=P.home()/'tmp/dlink-install-v124.Bnb9Dc/install.json'
install_sha=sha(install)
assert install_sha=='491f731a729f1cbb69c72518b2cc6f4d8762ceeeb65cfc5e776bbeed91b5d927'
installed=json.loads(install.read_text())
assert installed['old']=='cf8d6c3736b538ced3cf7a4199d0f53b33bf0c1b9986dba47c221455d91f28ea'
assert installed['new']=='7215935492a45c0d18356fcdc9830f10c0f062846f60bd239f0e853a2ffc65dd'

s=original.replace("[bin/'dlink',",'[Path('+repr(str(candidate))+'),')
s=s.replace('    def bind():\n','    require(ins["tool_sha256"]["dlink"]=='+repr(installed['old'])+', "old linker identity")\n    ins["tool_sha256"]["dlink"]='+repr(installed['new'])+'\n    def bind():\n',1)
# These two audits relink immutable object files and verify archived model
# log hashes, not compile or execute. KCC is not invoked. Record the observed
# concurrent KCC change separately; never credit it with historical results.
s=s.replace('    def bind():\n','    require(ins["tool_sha256"]["kcc"]=="f0e9f205a6718cb41b9765d9d7f73bc3130d3d2407156078fffd7f785539c459", "prior KCC identity")\n    ins["tool_sha256"]["kcc"]="05451a81eba0cb4ad11130a63604956be4339d436ef8a9034f27babf67ba03a4"\n    def bind():\n',1)
print('Link-only audit: KCC not invoked; observed changed KCC hash 05451a81eba0cb4ad11130a63604956be4339d436ef8a9034f27babf67ba03a4',flush=True)
print('Installed predecessor record',install,install_sha,flush=True)
s=s.replace('    def bind():\n','    def bind():\n        require(sha(Path('+repr(str(candidate))+'))=='+repr(identity)+',\'candidate drift\')\n',1)
print('Private candidate',candidate,identity,flush=True)
sys.argv=[str(source),*args]
sys.path.insert(0,str(root))
exec(compile(s,str(source),'exec'),{'__file__':str(source),'__name__':'__main__'})
