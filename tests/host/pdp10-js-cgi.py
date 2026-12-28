"""Exercise the CGI protocol against disposable media, without a web server."""
import os
import pathlib
import subprocess
import sys
import tempfile

root = pathlib.Path(sys.argv[1]).resolve()
tmp = pathlib.Path(os.environ.get('TMPDIR') or pathlib.Path.home() / 'tmp')
tmp.mkdir(parents=True, exist_ok=True)
with tempfile.TemporaryDirectory(prefix='pdp10-cgi-', dir=tmp) as work:
    media = pathlib.Path(work)
    image = media / 'dpa0.dsk'
    image.write_bytes(bytes(32))
    binary = media / 'disk'
    subprocess.run([os.environ.get('CC', 'cc'), '-std=c99', '-Wall', '-Wextra',
                    '-Werror', '-DDISK_ROOT="' + work + '"',
                    str(root / 'disk-cgi.c'), '-o', str(binary)], check=True)
    # Compile a separate fault-injected executable without modifying production code.
    fault = media / 'fault.c'
    fault.write_text("""#define _POSIX_C_SOURCE 200809L
#include <unistd.h>
#include <stdlib.h>
#include <errno.h>
ssize_t test_pwrite(int fd, const void *buf, size_t n, off_t off)
{
    if (getenv("FAIL_WRITE")) { errno = EIO; return -1; }
    return pwrite(fd, buf, n, off);
}
int test_fsync(int fd)
{
    if (getenv("FAIL_SYNC")) { errno = EIO; return -1; }
    return fsync(fd);
}
""")
    obj = media / 'cgi.o'
    injected = media / 'disk-fault'
    cc = os.environ.get('CC', 'cc')
    subprocess.run([cc, '-std=c99', '-Wall', '-Wextra', '-Werror',
                    '-DDISK_ROOT="' + work + '"', '-Dpwrite=test_pwrite',
                    '-Dfsync=test_fsync', '-c', str(root / 'disk-cgi.c'),
                    '-o', str(obj)], check=True)
    subprocess.run([cc, '-std=c99', str(obj), str(fault), '-o', str(injected)], check=True)
    def request(query, status, data=b'', token='a'*64, executable=binary, **extra):
        env = dict(os.environ, REQUEST_METHOD='POST', HTTP_ORIGIN='http://localhost',
                   HTTP_X_PDP10_SESSION=token, QUERY_STRING=query,
                   CONTENT_LENGTH=str(len(data)))
        env.update(extra)
        result = subprocess.run([str(executable)], input=data, env=env,
                                stdout=subprocess.PIPE, check=True, timeout=10)
        assert result.stdout.startswith(('Status: %d ' % status).encode()), result.stdout
    request('0:0', 403, b'abc')
    request('acquire', 200)
    request('acquire', 409, token='b'*64)
    request('release', 403, token='b'*64)
    request('0:0', 403, b'abc', token='b'*64)
    request('0:0', 403, b'abc', HTTP_ORIGIN='http://example.org')
    request('0:31', 416, b'abc')
    request('0:0', 400, b'a', CONTENT_LENGTH='3')
    assert image.read_bytes() == bytes(32)
    request('0:8', 200, b'abc')
    assert image.read_bytes() == bytes(8) + b'abc' + bytes(21)
    request('0:8', 500, b'xyz', executable=injected, FAIL_WRITE='1')
    assert image.read_bytes()[8:11] == b'abc'
    request('0:8', 500, b'xyz', executable=injected, FAIL_SYNC='1')
    request('0:8', 200, b'abc')
    request('release', 200)
    request('0:0', 403, b'abc')
    request('acquire', 200, token='b'*64)
    request('release', 200, token='b'*64)
    print('PASS: CGI ownership, conflict, origin, bounds, short body, persistence, injected I/O errors, release')
