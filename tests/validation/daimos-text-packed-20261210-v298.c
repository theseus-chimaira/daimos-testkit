/* Extend the existing V90 shared-reader regression with counted output
 * and public wrapper admission checks. Keep the same mock syscall. */
#define main text_v90_main
#include "daimos-text-shared-read-20261208-v90.c"
#undef main

int main(void)
{
        struct u_text_reader r;
        unsigned int i, start;
        int rc = text_v90_main();
        if (rc) return rc;
        chunk = 3;
        reset();
        record(0);
        record(7);
        record(6);
        if (u_text_open_fd(&r,0)) return 31;
        start = calls;
        if (u_text_open_fd(0,0) != -1 || u_text_open_fd(&r,-1) != -1 ||
            u_text_getpacked(0,out,1) != U_TEXT_ERROR ||
            u_text_gets6(&r,0,3) != U_TEXT_ERROR ||
            u_text_gets6(&r,out,1) != U_TEXT_ERROR || calls != start)
                return 32;
        if (u_text_gets6(&r,out+1,4) != 0) return 33;
        for (i=1;i<=4;++i) if (out[i]) return 34;
        if (u_text_gets6(&r,out+1,4) != 7 || out[1] != 7 ||
            out[2] != 0414243444546UL || out[3] != 0414243444546UL || out[4])
                return 35;
        if (u_text_gets6(&r,out+1,2) != 6 || out[1] != 6 ||
            out[2] != 0414243444546UL) return 36;
        if (u_text_gets6(&r,out+1,4) != U_TEXT_EOF || out[1] != 6 ||
            out[0] != GUARD || out[5] != GUARD) return 37;
        return 0;
}
