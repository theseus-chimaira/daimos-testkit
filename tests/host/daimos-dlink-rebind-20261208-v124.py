#!/usr/bin/env python3
"""Re-run the anchored v338 link audits with a private host DLINK candidate.
Keep their exact installed-tool and input anchors. Only change the executable
used in explicit linker invocations, never the independent output oracle.
"""
import hashlib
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
s=original.replace("[bin/'dlink',",'[Path('+repr(str(candidate))+'),')
s=s.replace('    def bind():\n','    def bind():\n        require(sha(Path('+repr(str(candidate))+'))=='+repr(identity)+',\'candidate drift\')\n',1)
print('Private candidate',candidate,identity,flush=True)
sys.argv=[str(source),*args]
sys.path.insert(0,str(root))
exec(compile(s,str(source),'exec'),{'__file__':str(source),'__name__':'__main__'})
