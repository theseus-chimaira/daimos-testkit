/* Native job-control witness: self-stop once, then exit distinctly.
 * It must resume without taking the foreground terminal. */
#include "dsys.h"
int main(int argc, kword_t **argv)
{
        int pgrp, tag;
        const char *s = "RESUMED-";
        if (argc != 2 || argv[1][0] != 1UL)
                return 1;
        tag = (int)((argv[1][1] >> 30U) & 077UL) + 040;
        if (tag < 'A' || tag > 'C')
                return 2;
        pgrp = dsys_procctl(SYS_PROCCTL_GETPGRP, 0U);
        if (pgrp <= 0 || dsys_procctl(SYS_PROCCTL_EVENT_PGRP,
            SYS_EVENT_ARG((unsigned int)pgrp, SYS_EVENT_TSTP)) != 0)
                return 3;
        if (dsys_procctl(SYS_PROCCTL_TTY_GETFG, 0U) == pgrp)
                return 4;
        while (*s) (void)dsys_writechar(1, *s++);
        (void)dsys_writechar(1, tag);
        (void)dsys_writechar(1, '\r');
        (void)dsys_writechar(1, '\n');
        return 21 + tag - 'A';
}
