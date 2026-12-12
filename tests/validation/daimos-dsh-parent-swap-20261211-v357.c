#include "u.h"
static unsigned int swapped;

/* Distinguish the witness failure from the shell's WAIT return status. */
static int fail_v357(int code)
{
        (void)dsys_writechar(1, 'F');
        (void)dsys_writechar(1, '0' + code);
        (void)dsys_writechar(1, 015);
        (void)dsys_writechar(1, 012);
        (void)dsys_exit(code);
        return code;
}

static int
process_leaf_path_v74(unsigned int pid, const char *leaf, kword_t path[8])
{
        static const char prefix[] = "/MONITOR/PROCESSES/";
        char ascii[42];
        unsigned int i;
        unsigned int j;
        unsigned int n;
        unsigned int digits[3];

        for (i = 0U; i < 8U; ++i)
                path[i] = 0UL;
        n = 0U;
        for (i = 0U; prefix[i] != 0; ++i)
                ascii[n++] = prefix[i];
        if (pid >= 1000U)
                return -1;
        digits[0] = pid / 100U;
        digits[1] = (pid / 10U) % 10U;
        digits[2] = pid % 10U;
        if (digits[0] != 0U)
                ascii[n++] = (char)('0' + digits[0]);
        if (digits[0] != 0U || digits[1] != 0U)
                ascii[n++] = (char)('0' + digits[1]);
        ascii[n++] = (char)('0' + digits[2]);
        ascii[n++] = '/';
        for (i = 0U; leaf[i] != 0; ++i) {
                if (n >= 42U)
                        return -1;
                ascii[n++] = leaf[i];
        }
        path[0] = (kword_t)n;
        for (j = 0U; j < n; ++j)
                path[1U + j / 6U] |=
                    ((kword_t)(((unsigned int)ascii[j] - 040U) & 077U)) <<
                    (30U - (j % 6U) * 6U);
        return 0;
}
static int observe(int pid)
{
        kword_t path[8],got[2],name[2];
        int fd,n;
        if(process_leaf_path_v74((unsigned int)pid,"STATE",path)) return -1;
        fd=dsys_open(path,SYS_O_RDONLY);
        if(fd<0) return -1;
        n=dsys_read_words(fd,got,2U);
        if(dsys_close(fd) || n!=2) return -1;
        (void)u_s6_pack(name,2,"SWAP");
        if(got[0]==010000000004UL && got[1]==name[1]) {++swapped;return 1;}
        return 0;
}

/* The actual parent is the shell under test. Observe its existing
 * MONITOR STATE, never infer swap from a failed allocation or PS alone.
 * Release pressure before returning to the parent's foreground WAIT. */
int main(void)
{
        struct sys_procinfo p;
        kword_t floor, want;
        unsigned int i, parent;
        int seen, pid, rc;
        pid = dsys_getpid();
        rc = dsys_procinfo((unsigned int)pid, &p);
        (void)u_puts(1, "SELF PID ");
        (void)u_put_uint(1, (kword_t)pid);
        (void)u_puts(1, " INFO RC ");
        (void)u_put_uint(1, (kword_t)rc);
        if (rc == 0) {
                (void)u_puts(1, " RECORD PID ");
                (void)u_put_uint(1, p.pid);
                (void)u_puts(1, " PARENT ");
                (void)u_put_uint(1, p.ppid);
        }
        (void)u_crlf(1);
        if (rc < 0 || p.ppid == 0U) return fail_v357(1);
        if (p.pid != (kword_t)pid) return fail_v357(8);
        parent = (unsigned int)p.ppid;
        (void)u_puts(1, "SELF CHECK PASSED\r\n");
        if (dsys_procinfo(parent, &p) < 0 || p.words != 12288U)
                return fail_v357(2);
        (void)u_puts(1, "PARENT CHECK PASSED\r\n");
        floor = dsys_brk(0UL);
        if (floor == (kword_t)-1) return fail_v357(3);
        (void)u_puts(1, "BRK CHECK PASSED\r\n");
        for (i = 0U; i <= 60U; ++i) {
                seen = observe((int)parent);
                if (seen < 0) return fail_v357(4);
                if (seen) break;
                if (i == 60U) break;
                want = floor + (kword_t)(i + 1U) * 02000UL;
                if (dsys_brk(want) != want) break;
        }
        /* The last successful growth may have swapped the parent. */
        if (!swapped && observe((int)parent) < 0) return fail_v357(5);
        if (dsys_brk(floor) != floor) return fail_v357(6);
        (void)u_puts(1, "PRESSURE STEPS ");
        (void)u_put_uint(1, (kword_t)i);
        (void)u_crlf(1);
        if (!swapped) return fail_v357(7);
        (void)u_puts(1, "DSH SWAPPED PID ");
        (void)u_put_uint(1, (kword_t)parent);
        (void)u_crlf(1);
        return 0;
}
