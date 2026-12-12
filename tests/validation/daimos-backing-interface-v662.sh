#!/bin/sh
# Verify BACKING capacity and I/O names are stable across DEVICE/VOLUME.
set -eu
: "${DAIMOS_REPO:?}"
python3 - "$DAIMOS_REPO" <<'PY'
import pathlib,re,sys
root=pathlib.Path(sys.argv[1])/'system/kernel'
bridge=(root/'fs/fs_mres.s').read_text()
monitor=(root/'fs/monitorfs_runtime.s').read_text()
swap=(root/'proc/proc_swap_boot.c').read_text()
header=(root/'storage/blockset.h').read_text()
moved=root/'storage/backstore_io_v20261210_8.s'
if moved.exists():
    transfer=moved.read_text()
    for op in ('read','write'):
        assert re.search(r'^backstore_'+op+r':\s*\nbackstore_'+op+r'_jump_v20261210_8:\s*\n\s*jrst\s+backstore_absent_v20261210_8',bridge,re.M)
        assert 'backstore_mres_'+op+'_v20261210_8:' in transfer
    assert 'blockset_runtime_service_call:\n        jrst    kret_neg1' in bridge
    assert 'jrst    backing_region_io' in transfer
else:
    assert re.search(r'^backstore_read:\s*\nblockset_direct_tail_read:',bridge,re.M)
    assert re.search(r'^backstore_write:\s*\nblockset_direct_tail_write:',bridge,re.M)
    assert 'jrst    backing_region_io' in bridge
    assert 'blockset_runtime_service_call:\n        pushj   17,kret_neg1' in bridge
assert re.search(r'^blockset_tail_blocks:\s*\nbacking_region_blocks:',bridge,re.M)
assert 'blocks = backing_region_blocks();' in swap
assert 'pushj   17,backing_region_blocks' in monitor
assert 'kword_t backing_region_blocks(void);' in header
print('daimos-backing-interface-v662: PASS')
PY
