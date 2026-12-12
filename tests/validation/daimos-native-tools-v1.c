#include "u.h"
#ifdef DAIMOS_RH18_WRAP_V1977
extern int rh18_probe_v1977(void);
#endif

int
main(int argc, kword_t **argv)
{
#ifdef DAIMOS_RH18_WRAP_V1977
        if (rh18_probe_v1977() != 0 || u_puts(1, "RH18 WRAP OK") != 0 ||
            u_crlf(1) != 0)
                return 1;
#endif
        (void)argc;
        (void)argv;
        if (u_puts(1, "NATIVE LINK OK") != 0 || u_crlf(1) != 0)
                return 1;
        return 0;
}
