#!/usr/bin/env python3
"""Require the entire selected HELP text and zero DCS TX stalls."""
import re
import sys
from pathlib import Path


def render(line):
    heading = len(line) - len(line.lstrip('#'))
    if heading and line[heading:heading + 1] == ' ':
        line = line[heading + 1:]
        if line.startswith('@?'):
            line = line[2:]
    out = []
    i = 0
    while i < len(line):
        ch = line[i]
        i += 1
        if ch == '@':
            ch = line[i]
            i += 1
            assert ch == '@' or 'A' <= ch <= 'Z'
            ch = ch.lower()
        elif ch == '\\' and i < len(line):
            ch = line[i]
            i += 1
        elif ch == '*':
            continue
        out.append(ch)
    return ''.join(out) + ('\n\n' if heading else '\n')


def expected(manual):
    found = selected = False
    result = []
    for line in manual.splitlines():
        if line.startswith('%S'):
            if found:
                break
            continue
        if not found:
            if line.startswith('# @?DAS - '):
                found = True
                result.append(render(line))
            continue
        if line.startswith('## '):
            selected = line in ('## @?OPTIONS', '## @?OPERANDS')
        if selected or line.startswith('USAGE IS '):
            result.append(render(line))
    assert found and selected is False
    return ''.join(result)


def main():
    manual = Path(sys.argv[1]).read_text(encoding='ascii')
    work = Path(sys.argv[2])
    rows = (work / 'run/results.tsv').read_text().splitlines()
    indexes = [i for i, row in enumerate(rows, 1)
               if row.split('\t')[1] == 'help-das-tty-v39']
    assert len(indexes) == 1, 'missing or duplicated HELP probe'
    raw = (work / ('run/output.%d' % indexes[0])).read_bytes()
    observed = raw.decode('ascii').replace('\r\n', '\n')
    assert observed.startswith('HELP DAS\n') and observed.endswith('# ')
    observed = observed[len('HELP DAS\n'):-2]
    want = expected(manual)
    # KSR terminal mode folds lowercase ASCII to uppercase.
    want = want.upper()
    stats = (work / 'run/simh.log').read_text(errors='replace')
    assert 'Line 0:' in stats and re.search(r'output \(on\) queued/total =', stats)
    failures = []
    if want != observed:
        first = next((i for i, pair in enumerate(zip(want, observed))
                      if pair[0] != pair[1]), min(len(want), len(observed)))
        failures.append('HELP mismatch: expected %d, received %d characters; first difference %d' %
                        (len(want), len(observed), first))
    for n in re.findall(r'(?m)^\s*(?:stalled|dropped) = (\d+)', stats):
        if int(n):
            failures.append('DCS stalled/dropped counter: ' + n)
    if failures:
        raise SystemExit('\n'.join(failures))
    print('PASS: exact HELP DAS output (%d characters), no DCS stalls/drops' % len(want))


if __name__ == '__main__':
    main()
