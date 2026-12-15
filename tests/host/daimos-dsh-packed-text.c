/* Exercise the real record reader with partial native-word transfers. */
#include <stdio.h>
#include <string.h>
#include "text.h"

static kword_t stream[256];
static unsigned int size, pos, chunk, reads, closes, fail_read;

int dsys_read_words(int fd, kword_t *out, unsigned int words)
{
        unsigned int n, i;
        (void)fd;
        ++reads;
        if (fail_read && reads == fail_read) return -1;
        n = size-pos;
        if (n > words) n = words;
        if (n > chunk) n = chunk;
        for (i=0; i<n; ++i) out[i] = stream[pos++];
        return (int)n;
}
int dsys_close(int fd) { (void)fd; ++closes; return 0; }
#ifndef U_LIBC_PACKED_ONLY
int u_s6_pack(kword_t *p, unsigned int n, const char *s)
{ (void)p; (void)n; (void)s; return -1; }
int dsys_stat(kword_t *p, struct vfs_stat *s) { (void)p; (void)s; return -1; }
int dsys_open(kword_t *p, unsigned int f) { (void)p; (void)f; return -1; }
#endif

static void record(unsigned int len)
{
        unsigned int n=(len+5U)/6U, i, j;
        stream[size++] = (1UL<<30) | len;
        for (i=0;i<n;++i) {
                kword_t w=0;
                for (j=0;j<6U && i*6U+j<len;++j)
                        w |= (kword_t)((i*6U+j)%64U) << (30U-j*6U);
                stream[size++] = w;
        }
}
static void reset(unsigned int c)
{ size=pos=reads=fail_read=0; chunk=c; }

int main(void)
{
        struct u_text_reader r;
        kword_t buf[33], counted[33];
#ifndef U_LIBC_PACKED_ONLY
        char ascii[181];
        char fields[]=" A : : C ";
        char config[]=" TEST = A B ";
        char *values[3], *key;
#endif
        unsigned int n,c,i;
        int rc;
        for (c=1;c<=16;++c) for (n=0;n<=180;++n) {
                reset(c); record(n); record(n);
                if (u_text_open_fd(&r,3)) return 1;
                for(i=0;i<33;++i) buf[i]=counted[i]=0777777UL;
                rc=u_text_getpacked(&r,buf+1,30U);
                if(rc!=(int)n || buf[0]!=0777777UL || buf[31]!=0777777UL) return 2;
                if(u_text_gets6(&r,counted,31U)!=(int)n || counted[0]!=n || counted[31]!=0777777UL) return 3;
                for(i=0;i<30;++i) {
                        if(buf[i+1]!=counted[i+1] ||
                           buf[i+1]!=(i<(n+5U)/6U ? stream[i+1]:0UL)) return 4;
                }
                if(u_text_getpacked(&r,buf,30U)!=U_TEXT_EOF) return 5;
                u_text_close(&r);
        }
        reset(3); record(181); record(6);
        if(u_text_open_fd(&r,3) || u_text_getpacked(&r,buf,30U)!=U_TEXT_ERROR ||
            u_text_getpacked(&r,buf,30U)!=6) return 6;
        reset(2); record(13); --size;
        if(u_text_open_fd(&r,3) || u_text_getpacked(&r,buf,30U)!=U_TEXT_ERROR) return 7;
        reset(1); record(13); fail_read=3;
        if(u_text_open_fd(&r,3) || u_text_getpacked(&r,buf,30U)!=U_TEXT_ERROR) return 8;
        reset(1); stream[size++]=2UL<<30;
        if(u_text_open_fd(&r,3) || u_text_getpacked(&r,buf,30U)!=U_TEXT_ERROR) return 9;
        if(u_text_getpacked(0,buf,30U)!=U_TEXT_ERROR ||
            u_text_getpacked(&r,buf,0)!=U_TEXT_ERROR ||
            u_text_gets6(&r,buf,1)!=U_TEXT_ERROR) return 10;
#ifndef U_LIBC_PACKED_ONLY
        reset(3); record(180);
        if(u_text_open_fd(&r,3) || u_text_getline(&r,ascii,sizeof(ascii))!=180) return 11;
        for(i=0;i<180;++i) if(ascii[i]!=(char)(040U+i%64U)) return 12;
        if(ascii[180] || u_text_fields(fields,values,3)!=3 || strcmp(values[0],"A") ||
            strcmp(values[1],"") || strcmp(values[2],"C") ||
            u_text_key(config,&key,values,3)!=2 || strcmp(key,"TEST") ||
            strcmp(values[0],"A") || strcmp(values[1],"B")) return 13;
#endif
        printf("S6REC reader: 2896 length/transfer combinations, boundaries and failures PASS\n");
        return 0;
}
