/* Native canonical EXEC regression. The original process must survive all rejected
 * blocks, then replace itself without inheriting the selected FILE entries. */
#include "u.h"
#include "daimos-exec-malformed-v190.h"

#define MASK ((1UL << 3U) | (1UL << 5U) | (1UL << 15U))

static int fail(int code)
{
        (void)u_puts(1, "EXECV117 FAIL ");
        (void)u_put_uint(1, (kword_t)code);
        (void)u_crlf(1);
        return 1;
}

static unsigned int append(kword_t *block, unsigned int off,
    const kword_t *rec)
{
        unsigned int i, n = 1U + ((unsigned int)rec[0] + 5U) / 6U;
        for (i = 0U; i < n; ++i) block[off+i] = rec[i];
        return off+n;
}

static int verify_fds(int replaced)
{
        int fd;
        for (fd = 3; fd <= 15; ++fd) {
                int absent = fd == 5 || (replaced && (fd == 3 || fd == 15));
                if ((dsys_isatty(fd) < 0) != absent) return -1;
        }
        return 0;
}

int main(int argc, kword_t **argv, kword_t **envp)
{
        kword_t block[32], path[U_PATH_WORDS], id[3], word[U_PATH_WORDS];
        struct sys_exec_v1 *req = (struct sys_exec_v1 *)block;
        unsigned int off, path_words;
        int fd, pid, pgrp;
        (void)envp;
        if (argc == 4 && u_s6_eq(argv[1], "NEXT")) {
                pid = u_s6_uint(argv[2]+1, (unsigned int)argv[2][0], 0U, 10U, 255U);
                pgrp = u_s6_uint(argv[3]+1, (unsigned int)argv[3][0], 0U, 10U, 255U);
                if (dsys_getpid() != pid ||
                    dsys_procctl(SYS_PROCCTL_GETPGRP, 0U) != pgrp ||
                    verify_fds(1) != 0 || dsys_dup(1) != 3 ||
                    dsys_dup(1) != 5 || dsys_dup(1) != 15 || dsys_dup(1) >= 0)
                        return fail(10);
                for (fd = 3; fd <= 15; ++fd)
                        if (dsys_close(fd) != 0) return fail(11);
                (void)u_puts(1, "EXECV117 PASS SAME PID PGRP FDS");
                (void)u_crlf(1);
                return 0;
        }
        if (argc != 1 || dsys_isatty(1) < 0) return fail(1);
        for (fd = 3; fd <= 15; ++fd)
                if (dsys_dup(1) != fd) return fail(2);
        if (dsys_close(5) != 0 || verify_fds(0) != 0) return fail(3);
        if (u_s6_pack(path, U_PATH_WORDS, "/CONFIG/EXECV117") ||
            u_s6_pack(word, U_PATH_WORDS, "NEXT")) return fail(4);
        off = append(block, SYS_EXEC_V1_FIXED_WORDS, path);
        path_words = off - SYS_EXEC_V1_FIXED_WORDS;
        off = append(block, off, path);
        off = append(block, off, word);
        u_uint_s6(id, (kword_t)dsys_getpid());
        off = append(block, off, id);
        u_uint_s6(id, (kword_t)dsys_procctl(SYS_PROCCTL_GETPGRP, 0U));
        off = append(block, off, id);
        req->version_words = SYS_RUN_HEADER(SYS_EXEC_VERSION_2, off);
        req->argc = 4U;
        req->envc = 0U;
        if (!malformed_v190_check(block, off, path_words) || verify_fds(0))
                return fail(5);
        req->version_words = SYS_RUN_HEADER(SYS_EXEC_VERSION_2, off);
        req->argc = SYS_EXEC_V2_ARGC(4U, MASK | 0200000UL);
        if (dsys_exec(req) != -1 || verify_fds(0)) return fail(6);
        req->argc = SYS_EXEC_V2_ARGC(4U, MASK | 0400000UL);
        if (dsys_exec(req) != -1 || verify_fds(0)) return fail(7);
        req->argc = SYS_EXEC_V2_ARGC(4U, MASK);
        /* Same-length missing path, with valid record lengths. */
        if (u_s6_pack(word, U_PATH_WORDS, "/CONFIG/MISSV117")) return fail(8);
        (void)append(block, SYS_EXEC_V1_FIXED_WORDS, word);
        if (dsys_exec(req) != -1 || verify_fds(0)) return fail(9);
        (void)append(block, SYS_EXEC_V1_FIXED_WORDS, path);
        (void)dsys_exec(req);
        return fail(12);
}
