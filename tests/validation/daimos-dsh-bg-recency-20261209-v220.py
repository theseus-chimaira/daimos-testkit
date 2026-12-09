#!/usr/bin/env python3
"""Exercise real default BG recency with independently stopping processes.

Usage: script SOURCE_RUN SIMH WORK DCS_PORT GE_PORT 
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
    check = Path(os.environ['PDP10_PREFIX']) / 'bin/d6fsck'
    subprocess.run([check, '-n', '4', '-d', src/'media/disk'], check=True)
    work.mkdir(parents=True, exist_ok=False)
    for name in ('media', 'extra-media'):
        subprocess.run(['cp', '-a', '--reflink=auto', src/name, work/name], check=True)
    boot = (src/'boot.ini').read_text().replace(str(src), str(work))
    boot = re.sub(r'(?m)^attach -q dcs0 \d+$', 'attach -q dcs0 %d' % port, boot)
    boot = re.sub(r'(?m)^attach -q ge0 \d+$', 'attach -q ge0 %d' % ge, boot)
    boot = boot.replace('\ngo 020\n', '\ngo 020\nshow dcs statistics\n')
    (work/'boot-v92.ini').write_text(boot)
    with (work/'simh.log').open('wb') as log, (work/'dcs.log').open('wb', buffering=0) as dcs:
        proc = subprocess.Popen([src/'pty', simh, work/'boot-v92.ini'],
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

                # Helper self-stops, then produces a distinct marker and exits
                # without reading the terminal. Unlike CAT, BG cannot simply
                # re-stop both jobs and conceal selection of the wrong slot.
                def command_status(cmd, expected):
                    result = term.command(cmd + b'; ECHO RC:$?')
                    assert re.search(rb'(?m)^RC:' + str(expected).encode() + rb'\r?$', result), result
                    return result

                def listed(slot, label):
                    result = term.command(b'JOBS')
                    assert (b'%' + str(slot).encode() + b' STOPPED ' + label) in result, result

                # Foreground self-stops generate stable numbered job slots.
                command_status(b'/SYSTEM/EXEC/BG92 A', 1)
                term.command(b'/SYSTEM/EXEC/BG92 B')
                listed(1, b'/SYSTE'); listed(2, b'/SYSTE')
                result=term.command(b'/SYSTEM/EXEC/BG92 C')
                assert b'DSH: JOB TABLE FULL' in result, result
                listed(1,b'/SYSTE'); listed(2,b'/SYSTE')
                print('PASS third independent RUN refused before launch',flush=True)
                result = command_status(b'BG; WAIT %2', 22)
                assert re.search(rb'(?m)^RESUMED-B\r?$', result), result
                assert b'RESUMED-A\r' not in result, result
                listed(1, b'/SYSTE')
                print('PASS default BG selects newer stopped job', flush=True)
                # Reuse lower-numbered slot while older higher slot remains.
                term.command(b'/SYSTEM/EXEC/BG92 B')
                result = command_status(b'BG %1; WAIT %1', 21)
                assert re.search(rb'(?m)^RESUMED-A\r?$', result), result
                term.command(b'/SYSTEM/EXEC/BG92 C')
                listed(1, b'/SYSTE'); listed(2, b'/SYSTE')
                result = command_status(b'BG; WAIT %1', 23)
                assert re.search(rb'(?m)^RESUMED-C\r?$', result), result
                assert b'RESUMED-B\r' not in result, result
                listed(2, b'/SYSTE')
                print('PASS default BG selects newer reused lower slot', flush=True)
                result = command_status(b'BG; WAIT %2', 22)
                assert re.search(rb'(?m)^RESUMED-B\r?$', result), result
                command_status(b'BG', 1)
                assert b'STOPPED' not in term.command(b'JOBS')
                print('PASS remaining job, empty BG and reclamation', flush=True)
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
