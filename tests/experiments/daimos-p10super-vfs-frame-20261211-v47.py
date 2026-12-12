#!/usr/bin/env python3
"""Check V443 mutation frame with either inline or V46 shared tail."""
from pathlib import Path
import re
import sys

s = (Path(sys.argv[1]) / 'system/kernel/fs/vfs.s').read_text()
start = s.index('vfs_mutate2:\n')
end = s.index('; CHMOD is the compact', start)
block = s[start:end]
for pattern in (r'push\s+17,1\s+push\s+17,2\s+push\s+17,3',
                r'vfs_mutate3:\s+pushj\s+17,vfs_readonly',
                r'vfs_mutate3_ro:\s+sub\s+17,kconst_3_3'):
    if not re.search(pattern, block):
        raise SystemExit('FAIL common mutation frame ' + pattern)
# The success path may reach the same three-pop tail by direct JUMPE.
inline = re.search(r'jumpn\s+1,vfs_mutate3_ro\s+pop\s+17,3\s+pop\s+17,2\s+pop\s+17,1\s+ldb\s+7,\[POINT 6,1,5\]\s+jrst\s+fs_provider_reg_call', block)
shared = re.search(r'jumpe\s+1,vfs_provider_pop3_v46\s+vfs_mutate3_ro:', block) and re.search(r'jumpn\s+1,vfs_write_words_ro\s+pop\s+17,4\s+vfs_provider_pop3_v46:\s+pop\s+17,3\s+pop\s+17,2\s+pop\s+17,1\s+ldb\s+7,\[POINT 6,1,5\]\s+jrst\s+fs_provider_reg_call', s)
if not (inline or shared):
    raise SystemExit('FAIL mutation success tail')
entry = s[s.index('vfs_setattr:\n'):s.index('.globl  vfs_read_words')]
if not re.search(r'movei\s+6,14.*push\s+17,1.*push\s+17,2.*push\s+17,3.*jrst\s+vfs_mutate3', entry, re.S):
    raise SystemExit('FAIL setattr operation/frame entry')
if not re.search(r'vfs_unlink:.*?movei\s+6,11.*?jrst\s+vfs_mutate2', s, re.S):
    raise SystemExit('FAIL unlink opcode')
if not re.search(r'vfs_chmod:.*?movei\s+6,14.*?vfs_mutate2:', s, re.S):
    raise SystemExit('FAIL chmod opcode')
print('vfs-mutation-frame-v47: PASS (UNLINK/CHMOD/SETATTR common frame)')
