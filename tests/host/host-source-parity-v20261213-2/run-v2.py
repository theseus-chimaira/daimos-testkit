#!/usr/bin/env python3
"""Detect renewed drift in all shared host source files and SIXMD library copies."""
import os
import pathlib

root = pathlib.Path(os.environ['DAIMOS_REPO'])
bootstrap = pathlib.Path(os.environ.get('DAIMOS_TOOLS_REPO', str(root.parent/'daimos-tools')))
integrated = root/'tools/host'
common = sorted(p.name for p in integrated.iterdir()
                if p.is_file() and p.suffix in ('.c', '.h', '.inc', '.py')
                and (bootstrap/p.name).is_file())
required = {'p10run.c', 'sixmd-check.c', 'dlink.c', 'dobj.c', 'dobj.h',
            'p10objopt.c', 'p10fold.c', 'pdp10-objdump.c', 'mkd6fs.c',
            'd6fsck.c', 'mkdsk.c', 'mktsfs.c', 'tsfscheck.c',
            'd6block-codec-v1452.c', 'p10stack-policy-v20261212-2.inc'}
assert required.issubset(common), required.difference(common)
for name in common:
    assert (integrated/name).read_bytes() == (bootstrap/name).read_bytes(), name
for name in ('sixmd-desc-v189.c', 'sixmd-desc-v189.h', 'sixmd-bundle-v192.h'):
    assert (root/'userland/libhelp'/name).read_bytes() == (bootstrap/name).read_bytes(), name
for directory in (integrated, bootstrap):
    assert not (directory/'p10super.c').exists()
assert not (bootstrap/'d6lz-codec.c').exists()
assert not (bootstrap/'d6lz-codec.h').exists()
print('PASS %d shared host sources and three SIXMD library sources; no stale implementations' % len(common))
