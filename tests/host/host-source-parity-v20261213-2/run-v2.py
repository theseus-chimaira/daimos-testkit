#!/usr/bin/env python3
"""Check single source ownership for the shared host tools and SIXMD library."""
import os
import pathlib

root = pathlib.Path(os.environ['DAIMOS_REPO'])
bootstrap = pathlib.Path(os.environ.get('DAIMOS_TOOLS_REPO', str(root.parent/'daimos-tools')))
integrated = root/'tools/host'
required = {
    'd6bad.c',
    'd6block-codec.c',
    'd6block-codec.h',
    'd6block.c',
    'd6fsck.c',
    'd6maint.c',
    'd6maint.h',
    'd6swap.c',
    'darc.c',
    'dlink-strip.inc',
    'dlink.c',
    'dobj.c',
    'dobj.h',
    'dta2dtr.c',
    'img2dpic.c',
    'logstore.c',
    'mkbootbanner.c',
    'mkd6fs.c',
    'mkdsk.c',
    'mkdt.c',
    'mkinitfs0.c',
    'mkstream.c',
    'mktap.c',
    'mktsfs.c',
    'p10fold.c',
    'p10job.c',
    'p10objopt.c',
    'p10run.c',
    'p10stack-policy.inc',
    'packfs.c',
    'pdp10-objdump.c',
    'pdp10-sixbit.h',
    'sixmd-check.c',
    'tsfs-format.c',
    'tsfs-format.h',
    'tsfscheck.c',
    'words2pt.c',
}
for name in required:
    assert (bootstrap/name).is_file(), name
    assert not (integrated/name).exists(), name
for name in ('sixmd-desc.c', 'sixmd-desc.h', 'sixmd-bundle.h'):
    assert (bootstrap/name).is_file(), name
    assert not (root/'userland/libhelp'/name).exists(), name
assert not (integrated/'simh').exists()
for directory in (integrated, bootstrap):
    assert not (directory/'p10super.c').exists()
assert not (bootstrap/'d6lz-codec.c').exists()
assert not (bootstrap/'d6lz-codec.h').exists()
print('PASS %d canonical host sources and three SIXMD library sources; no mirrors' % len(required))
