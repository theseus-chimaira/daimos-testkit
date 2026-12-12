#!/usr/bin/env python3
"""Check common three-argument mutation frame and provider opcodes."""
from pathlib import Path
import re
import sys

s = (Path(sys.argv[1]) / 'system/kernel/fs/vfs.s').read_text()
start = s.index('vfs_mutate2:\n')
end = s.index('; CHMOD is the compact', start)
block = s[start:end]
for pattern in (r'vfs_mutate3:\s+move\s+7,1\s+pushj\s+17,vfs_readonly_probe_v20261211_26',
                r'jumpn\s+0,kret_neg1\s+ldb\s+7,\[POINT 6,1,5\]\s+jrst\s+fs_provider_reg_call'):
    if not re.search(pattern, block):
        raise SystemExit('FAIL common mutation admission ' + pattern)
entry = s[s.index('vfs_setattr:\n'):s.index('.globl  vfs_read_words')]
if not re.search(r'jrst\s+vfs_chmod', entry):
    raise SystemExit('FAIL setattr operation entry')
if not re.search(r'vfs_unlink:.*?movei\s+6,11.*?jrst\s+vfs_mutate2', s, re.S):
    raise SystemExit('FAIL unlink opcode')
if not re.search(r'vfs_chmod:.*?movei\s+6,14.*?vfs_mutate2:', s, re.S):
    raise SystemExit('FAIL chmod opcode')
print('vfs-mutation-frame-v443: PASS (UNLINK/CHMOD/SETATTR common frame)')
