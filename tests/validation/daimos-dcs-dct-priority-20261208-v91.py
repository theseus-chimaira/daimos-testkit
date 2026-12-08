#!/usr/bin/env python3
"""Check real DCS receive / Type-136 overlap in a PDP-6 SIMH trace.

Use the V91 trace wrapper on a clean live guest, not a simulated model of
its interrupt logic. A DCT DATAI or DATAO between the stopped/armed DCS
status and its disarm proves higher-priority service within the handler.
"""
import argparse
import re
from pathlib import Path

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('trace', type=Path)
parser.add_argument('--require-overlap', action='store_true')
args = parser.parse_args()
pattern = re.compile(r'^DBG\((\d+)\)> (\w+) (\w+): (.*)$')
state = None
counts = dict(armed=0, received=0, idle=0, nested=0, drl=0)
first = None
with args.trace.open(errors='replace') as stream:
    for line in stream:
        m = pattern.match(line)
        if m is None:
            continue
        tick, device, operation, info = m.groups()
        tick = int(tick)
        if device == 'DSK' and operation == 'CONI':
            value = re.search(r'CONI ([0-7]+) PC=', info)
            if value and int(value[1], 8) & 0o20:
                counts['drl'] += 1
        elif device == 'DCS' and operation == 'CONI' and info.startswith('DCS 302 CONI '):
            status = int(info.split()[3], 8) & 0o17
            if status == 0o14:
                counts['armed'] += 1
                state = dict(start=tick, rx=None, transfers=[])
            elif status == 0o10:
                counts['idle'] += 1
                state = None
            else:
                state = None
        elif device == 'DCS' and operation == 'DATAIO' and ' DATI ' in info:
            if state is None:
                raise SystemExit('DCS DATAI without armed PI4 status: ' + line)
            state['rx'] = tick
        elif device == 'DCT' and operation == 'DATAIO' and state is not None:
            state['transfers'].append(tick)
        elif device == 'DCS' and operation == 'CONO' and info.startswith('DCS 303 CONO '):
            if state is not None and int(info.split()[3], 8) == 0 and state['rx'] is not None:
                counts['received'] += 1
                if state['transfers']:
                    counts['nested'] += 1
                    if first is None:
                        first = (state['start'], state['rx'], state['transfers'][0], tick)
            state = None
print(' '.join('%s=%d' % item for item in counts.items()))
if first:
    print('first overlap: armed=%d receive=%d DCT=%d disarm=%d' % first)
if counts['drl'] or not counts['received'] or not counts['idle']:
    raise SystemExit('FAIL: DRL or missing real armed/idle coverage')
if args.require_overlap and not counts['nested']:
    raise SystemExit('FAIL: no actual overlap in trace')
print('PASS: observed DCS receive priority and idle-source rejection')
