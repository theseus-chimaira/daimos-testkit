#!/usr/bin/env python3
"""Exercise real DCS control bytes using a clean, previously packed guest.

Usage: script SOURCE_RUN SIMH WORK DCS_PORT GE_PORT [all|signal|recency|pipeline]
SOURCE_RUN is an EDCORE live run with clean media and a boot.ini.
Only private copies are writable. No synthetic guest event injection.
"""
import os
from pathlib import Path
import re
import socket
import subprocess
import sys
import time


class Terminal:
    def __init__(self, sock, log):
        self.sock = sock
        self.log = log
        self.pending = b''

    def take(self, pattern, seconds=30):
        end = time.monotonic() + seconds
        while True:
            match = re.search(pattern, self.pending)
            if match:
                result = self.pending[:match.end()]
                self.pending = self.pending[match.end():]
                return result
            if time.monotonic() >= end:
                raise TimeoutError((pattern, self.pending[-500:]))
            try:
                data = self.sock.recv(4096)
            except socket.timeout:
                continue
            if not data:
                raise RuntimeError('DCS disconnected before ' + repr(pattern))
            self.log.write(data)
            self.pending += data

    def send(self, data):
        self.sock.sendall(data)

    def command(self, data):
        self.send(data + b'\r')
        return self.take(rb'(?m)^# ')

    def line(self, data):
        self.take(rb'(?m)^' + re.escape(data) + rb'\r?\n')


def main():
    src, simh, work = map(Path, sys.argv[1:4])
    port, ge = map(int, sys.argv[4:6])
    case = sys.argv[6] if len(sys.argv) > 6 else "all"
    assert case in ("all", "signal", "recency", "pipeline")
    check = Path(os.environ['PDP10_PREFIX']) / 'bin/d6fsck'
    subprocess.run([check, '-n', '4', '-d', src/'media/disk'], check=True)
    work.mkdir(parents=True, exist_ok=False)
    for name in ('media', 'extra-media'):
        subprocess.run(['cp', '-a', '--reflink=auto', src/name, work/name], check=True)
    boot = (src/'boot.ini').read_text().replace(str(src), str(work))
    boot = re.sub(r'(?m)^attach -q dcs0 \d+$', 'attach -q dcs0 %d' % port, boot)
    boot = re.sub(r'(?m)^attach -q ge0 \d+$', 'attach -q ge0 %d' % ge, boot)
    boot = boot.replace('\ngo 020\n', '\ngo 020\nshow dcs statistics\n')
    (work/'boot-v41.ini').write_text(boot)
    with (work/'simh.log').open('wb') as log, (work/'dcs.log').open('wb', buffering=0) as dcs:
        proc = subprocess.Popen([src/'pty', simh, work/'boot-v41.ini'],
                                stdin=subprocess.PIPE, stdout=log, stderr=subprocess.STDOUT)
        try:
            end = time.monotonic() + 120
            while True:
                try:
                    sock = socket.create_connection(('127.0.0.1', port), timeout=1)
                    break
                except OSError:
                    if proc.poll() is not None or time.monotonic() >= end:
                        raise
                    time.sleep(.1)
            with sock:
                sock.settimeout(.5)
                term = Terminal(sock, dcs)
                term.take(rb'Connected to the PDP6 simulator DCS device, line 0', 120)
                term.send(b'\r')
                term.take(rb'LOGIN: ', 120)
                term.send(b'\r')
                term.take(rb'LOGIN: ', 120)
                term.send(b'ROOT\r')
                term.take(rb'(?m)^# ', 120)

                if case in ("all", "pipeline"):
                    # First stage owns the TTY before the second RUN
                    # fails. DSH must restore RAW as well as foreground.
                    result = term.command(b'CAT ! NOSUCHCOMMAND')
                    assert b'DSH: NOT FOUND: NOSUCHCOMMAND' in result, result
                    term.send(b'ECHO MUSTNOTRUN')
                    term.take(rb'ECHO MUSTNOTRUN')
                    term.send(b'\x03')
                    result = term.take(rb'(?m)^# |LOGIN: ')
                    assert result.endswith(b'# '), result
                    assert b'MUSTNOTRUN' not in result, result
                    assert b'\nPIPEEDITOK\r\n' in term.command(b'ECHO PIPEEDITOK')
                    print('PASS partial pipeline failure restores RAW input', flush=True)

                if case in ("all", "signal"):
                    term.send(b'ECHO MUSTNOTRUN')
                    term.take(rb'ECHO MUSTNOTRUN')
                    term.send(b'\x03')
                    result = term.take(rb'(?m)^# ')
                    assert b'MUSTNOTRUN' not in result, result
                    assert b'\nEDITCANCEL\r\n' in term.command(b'ECHO EDITCANCEL')
                    print('PASS raw shell Ctrl-C cancellation', flush=True)

                    # The two marker lines prove the foreground reader has run,
                    # rather than delivering Ctrl-Z into the shell input editor.
                    term.send(b'CAT\r')
                    term.line(b'CAT')
                    term.send(b'FIRSTCAT\r')
                    term.line(b'FIRSTCAT')
                    term.line(b'FIRSTCAT')
                    term.send(b'\x1a')
                    term.take(rb'(?m)^# ')
                    assert b'%1 STOPPED CAT' in term.command(b'JOBS')
                    print('PASS foreground Ctrl-Z and stopped job', flush=True)

                    term.send(b'FG\r')
                    term.line(b'FG')
                    term.send(b'SECONDCAT\r')
                    term.line(b'SECONDCAT')
                    term.line(b'SECONDCAT')
                    term.send(b'\x03')
                    term.take(rb'(?m)^# ')
                    result = term.command(b'ECHO INTSTATUS:$?')
                    assert re.search(rb'(?m)^INTSTATUS:[1-9][0-9]*\r?$', result), result
                    assert b'STOPPED' not in term.command(b'JOBS')
                    print('PASS foreground Ctrl-C, group reaped', flush=True)

                if case in ("all", "recency"):
                    assert b'%1' in term.command(b'CAT &')
                    assert b'%2' in term.command(b'HEAD 1 &')
                    result = term.command(b'JOBS')
                    assert b'%1 STOPPED CAT' in result and b'%2 STOPPED HEAD' in result, result
                    term.send(b'FG\r')
                    term.line(b'FG')
                    term.send(b'LATESTFG\r')
                    term.line(b'LATESTFG')
                    term.line(b'LATESTFG')
                    term.take(rb'(?m)^# ')
                    result = term.command(b'JOBS')
                    assert b'%1 STOPPED CAT' in result and b'%2 STOPPED' not in result, result
                    print('PASS most-recent default FG, older job retained', flush=True)
                term.send(b'HALT\r')
                proc.wait(timeout=30)
                assert proc.returncode == 0
        finally:
            if proc.poll() is None:
                proc.terminate()
                try:
                    proc.wait(timeout=5)
                except subprocess.TimeoutExpired:
                    proc.kill()
                    proc.wait()
    stats = (work/'simh.log').read_bytes()
    assert b'HALT instruction' in stats and b'Line 0:' in stats
    assert not re.search(rb'(?m)^\s*(?:stalled|dropped) = [1-9]', stats)
    subprocess.run([check, '-n', '4', '-d', work/'media/disk'], check=True)
    print('PASS clean HALT and zero DCS stalls/drops', flush=True)


if __name__ == '__main__':
    main()
