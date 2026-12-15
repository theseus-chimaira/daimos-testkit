/* Host word-file monitor for native-source differential tests.
 * This is not a PDP-6 execution, stack, timing or physical memory test.
 * Canonical test files use one little-endian host uint64 per 36-bit word.
 */
#include <unistd.h>
#include <fcntl.h>
#include <stdlib.h>
#include <errno.h>
#include <stdint.h>
#include <sys/stat.h>
#include <string.h>
#include "dsys.h"

static int path_text(const kword_t *p, char *out)
{
    unsigned int n, i;
    n = (unsigned int)p[0];
    if (n == 0U || n > SYS_RUN_PATH_MAX_CHARS)
        return -1;
    for (i = 0U; i < n; i++)
        out[i] = (char)(040U + ((p[1U+i/6U] >>
            (30U-6U*(i%6U))) & 077U));
    out[n] = 0;
    /* Map absolute guest paths into the isolated test cwd. The mock
     * only models the controlled fixture namespace, not real VFS. */
    if (out[0] == '/') {
        if (n == 1U)
            strcpy(out, ".");
        else
            memmove(out, out+1, n);
    }
    return 0;
}

int dsys_open(kword_t *p, unsigned int f)
{
    char path[SYS_RUN_PATH_MAX_CHARS+1U];
    int flags;
    if (path_text(p, path) != 0)
        return -1;
    flags = (f & 3U) == SYS_O_RDWR ? O_RDWR :
        (f & 3U) == SYS_O_WRONLY ? O_WRONLY : O_RDONLY;
    if (f & SYS_O_CREAT)
        flags |= O_CREAT;
    if (f & SYS_O_TRUNC)
        flags |= O_TRUNC;
    return open(path, flags, 0600);
}

int dsys_close(int fd) { return close(fd); }
int dsys_unlink(kword_t *p)
{
    char path[SYS_RUN_PATH_MAX_CHARS+1U];
    return path_text(p, path) == 0 ? unlink(path) : -1;
}

int dsys_writechar(int fd, int ch)
{
    char c = (char)ch;
    return write(fd, &c, 1U) == 1 ? ch : -1;
}

int dsys_read_words(int fd, kword_t *words, unsigned int count)
{
    unsigned int i;
    ssize_t n;
    uint64_t word;
    for (i = 0U; i < count; i++) {
        n = read(fd, &word, sizeof(word));
        if (n == 0)
            return (int)i;
        if (n != (ssize_t)sizeof(word) || word > UINT64_C(0777777777777))
            return -1;
        words[i] = (kword_t)word;
    }
    return (int)i;
}

int dsys_write_words(int fd, kword_t *words, unsigned int count)
{
    unsigned int i;
    uint64_t word;
    for (i = 0U; i < count; i++) {
        word = (uint64_t)words[i];
        if (word > UINT64_C(0777777777777) ||
            write(fd, &word, sizeof(word)) != (ssize_t)sizeof(word))
            return -1;
    }
    return (int)count;
}

kword_t dsys_seek(int fd, kword_t offset, unsigned int whence)
{
    off_t pos;
    pos = lseek(fd, (off_t)offset * 8,
        whence == SYS_SEEK_SET ? SEEK_SET :
        whence == SYS_SEEK_CUR ? SEEK_CUR : SEEK_END);
    return pos < 0 || pos % 8 != 0 ? (kword_t)-1 : (kword_t)(pos / 8);
}

int dsys_exec(struct sys_exec_args *args)
{
    (void)args;
    return -1; /* Direct phase invocation only, never the EXEC chain. */
}

int dsys_exit(int rc)
{
    exit(rc);
    return rc;
}

int dsys_getpid(void)
{
    return 5; /* fixed isolated fixture slot, not a concurrency model */
}

int dsys_stat(kword_t *p, struct vfs_stat *st)
{
    struct stat s;
    char path[SYS_RUN_PATH_MAX_CHARS+1U];
    if (path_text(p, path) != 0 || stat(path, &s) != 0)
        return -1;
    st->type = S_ISDIR(s.st_mode) ? VFS_TYPE_DIR : VFS_TYPE_REG;
    return 0;
}
