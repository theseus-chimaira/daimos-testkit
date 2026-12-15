/* Native two-stream witness. Both descriptors use S6REC when not a TTY. */
#include "u.h"
static int emit(int fd,const char *s)
{
        int own=dsys_isatty(fd)<0;
        int rc;
        if(own && u_text_sink_attach(fd)!=0)return 1;
        rc=u_puts(fd,s)||u_crlf(fd);
        if(own && u_text_sink_detach()!=0)rc=1;
        return rc;
}
int main(void)
{
        return emit(1,"OUT") || emit(2,"ERR");
}
