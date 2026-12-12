#!/bin/sh
# Guard the PDP-6 backing bridge against implicit fallback to device zero
# when the selected multi-member VOLUME mapper has been unloaded.
set -eu
: "${DAIMOS_REPO:?}"
python3 - "$DAIMOS_REPO/system/kernel/fs/fs_mres.s" <<'PY'
import re, sys
s=open(sys.argv[1]).read()
def check(predicate, message):
    if not predicate:
        raise SystemExit('v659: '+message)
from pathlib import Path
moved=Path(sys.argv[1]).parent.parent/'storage/backstore_io_v20261210_8.s'
body=moved.read_text() if moved.exists() else s
loop=body.split('blockset_direct_tail_loop:',1)[1].split('; Direct DEVICE path:',1)[0]
check(re.search(r'skipn\s+volume_data_blocks\s*\n\s*jrst\s+device_range_translate',loop),
      'a direct DEVICE range must bypass the mapper')
if moved.exists():
    check(re.search(r'blockset_runtime_service_call:\s*\n\s*jrst\s+kret_neg1',s),
          'fixed mapper tail must fail closed')
    check('pushj   17,blockset_runtime_service_call' in loop and
          'jumpl   1,blockset_direct_tail_done' in loop and
          'jrst    device_block_transfer' in loop,
          'mapped error must skip physical transfer')
else:
    check(re.search(r'blockset_runtime_service_call:\s*\n\s*pushj\s+17,kret_neg1',loop),
          'missing multi-member mapper must fail closed through direct default')
    check(re.search(r'blockset_direct_tail_error:\s*\n\s*seto\s+1,\s*\n\s*jrst\s+blockset_direct_tail_done',loop),
          'failed mapper must return negative without device I/O')
    check('pushj   17,kret_neg1' in loop and 'jrst    device_block_transfer' in loop,
          'installed mapper must use the shared device transfer')
print('daimos-volume-mapper-failclosed-v659: PASS')
PY
