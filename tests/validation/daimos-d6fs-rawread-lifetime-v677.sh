#!/bin/sh
# Verify mapped user buffers are released exactly once on every path.
set -eu
: "${DAIMOS_REPO:?}"
python3 - "$DAIMOS_REPO" <<'PY'
from pathlib import Path
import sys
r = Path(sys.argv[1]) / 'system/kernel'
s = (r/'proc/syscall_dispatch_pdp6.s').read_text()
f = (r/'fs/d6fs_runtime.s').read_text().split('d6fs_sys_rawread_v20261210_16:',1)[1].split('; D6FS-only userspace mount handoff',1)[0]
assert 'jumpe   1,native_sys_d6fs_read_unmapped' in f
if 'native_sys_map_span_v20261210_7' in f:
    assert f.count('native_sys_map_span_v20261210_7') == 1
    helper = s.split('native_sys_map_span_v20261210_7:',1)[1].split('; EXEC AC2 points',1)[0]
    assert 'pushj   17,native_sys_map_one' in helper
    assert 'jumpe   1,kret_zero' in helper
    assert 'camg    0,3\n        popj    17,' in helper
    assert 'setz    1,\n        jrst    vm_user_mapping_release' in helper
else:
    assert f.count('native_sys_map_one') == 1
    assert 'native_sys_d6fs_read_bad:\n        seto    1,' in f
assert f.count('jrst    vm_user_mapping_release') == 1
assert 'pushj   17,vm_user_mapping_release' not in f
assert 'native_sys_d6fs_read_unmapped:\n        sub     17,kconst_2_2\n        jrst    kret_neg1' in f
assert 'native_sys_d6fs_read_done:\n        sub     17,kconst_2_2\n        jrst    vm_user_mapping_release' in f
print('daimos-d6fs-rawread-lifetime-v677: PASS (mapping lifetime gates)')
PY
