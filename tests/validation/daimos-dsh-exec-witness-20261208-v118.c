/* An EXEC target verifies the actual replacement PID, startup vectors and
 * absence of every private shell FD, including nested SOURCE readers. */
#include "u.h"

int main(int argc, kword_t **argv, kword_t **envp)
{
        int fd, pid, exported = 0, sink;
        if (argc != 3 || !u_s6_eq(argv[2], "TOKEN")) return 10;
        pid = u_s6_uint(argv[1]+1, (unsigned int)argv[1][0], 0U, 10U, 255U);
        if (pid != dsys_getpid()) return 11;
        while (*envp) {
                if (u_s6_eq(*envp, "V118=VALUE")) exported = 1;
                ++envp;
        }
        if (!exported) return 12;
        for (fd = 3; fd <= 15; ++fd)
                if (dsys_dup(1) != fd) return 13;
        if (dsys_dup(1) >= 0) return 14;
        for (fd = 3; fd <= 15; ++fd)
                if (dsys_close(fd) != 0) return 15;
        sink = dsys_isatty(1) < 0;
        if (sink && u_text_sink_attach(1)) return 16;
        if (u_puts(1, "EXECV118 PASS") || u_crlf(1)) return 17;
        return sink && u_text_sink_detach() != 0;
}
