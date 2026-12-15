#!/usr/bin/env python3
"""Fail before boot on a probe exceeding the frozen DSH lexical limits.

All generated bootstrap probes use unquoted SIXBIT command text. Shell
operator characters delimit tokens, including the final semicolon.
"""
from pathlib import Path
import re
import sys

root, probes = map(Path, sys.argv[1:])
header = (root / 'userland/dsh/dsh.h').read_text()
lex = (root / 'userland/dsh/dsh_lex.h').read_text()

def limit(source, name):
    m = re.search(r'^#define\s+' + name + r'\s+(\d+)U\s*$', source, re.M)
    if not m:
        raise ValueError('missing shell limit: ' + name)
    return int(m[1])

max_line = limit(header, 'DSH_LINE_MAX_CHARS')
max_word = limit(header, 'DSH_S6_MAX_CHARS')
max_tokens = limit(lex, 'DSH_LEX_MAX_TOKENS')
count = 0
for i, line in enumerate(probes.read_text().splitlines(), 1):
    if not line.startswith('command '):
        continue
    command = line[8:]
    if any(c in command for c in ('"', "'", '\\')):
        raise ValueError(f'{probes}:{i}: unsupported quoted probe')
    tokens = re.findall(r'>>|\$\(|[;&!<>()]|[^ ;&!<>()]+', command)
    if len(command) > max_line or len(tokens) > max_tokens or any(len(t) > max_word for t in tokens):
        raise ValueError(f'{probes}:{i}: exceeds DSH limits: {command}')
    count += 1
print(f'PASS: {count} commands within DSH {max_line}-character line, {max_word}-character token and {max_tokens}-token limits')
