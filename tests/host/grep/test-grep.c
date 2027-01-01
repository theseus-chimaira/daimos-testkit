/* Exercise the actual GREP entry and shared S6REC reader. */
#include <stdio.h>
#include <string.h>
#include "utility.h"
static kword_t data[64];
static unsigned int pos, len, outlen, closed;
static char out[512];
int dsys_stat(kword_t *p, struct vfs_stat *st)
{
    if (!u_s6_eq(p,"A")) return -1;
    st->type=VFS_TYPE_REG; return 0;
}
int dsys_open(kword_t *p, unsigned int mode)
{ (void)mode; return u_s6_eq(p,"A") ? 3 : -1; }
int dsys_close(int fd) { (void)fd; ++closed; return 0; }
int dsys_read_words(int fd,kword_t *buf,unsigned int n)
{
    if (fd!=0 && fd!=3) return -1;
    if (n>len-pos) n=len-pos;
    memcpy(buf,data+pos,n*sizeof(*buf)); pos+=n; return (int)n;
}
int dsys_writechar(int fd,int ch)
{
    if (fd==2) return 0;
    if (fd!=1 || outlen+1>=sizeof(out)) return -1;
    out[outlen++]=(char)ch; out[outlen]=0; return 0;
}
int dsys_write_words(int fd,kword_t *buf,unsigned int n)
{ (void)fd; (void)buf; (void)n; return -1; }
static void record(const char *s)
{
    kword_t p[16]; unsigned int n=(unsigned int)strlen(s);
    u_s6_pack(p,16,s); data[len++]=(1UL<<30)|n;
    memcpy(data+len,p+1,((n+5)/6)*sizeof(*p)); len+=(n+5)/6;
}
static int run(const char **args,unsigned int n)
{
    kword_t storage[16][U_ARG_WORDS], *argv[16]; struct u_io io;
    unsigned int i;
    pos=len=outlen=closed=0; out[0]=0;
    record("ALPHA"); record("BETA"); record("A.*B");
    io.in_fd=0; io.out_fd=1; io.err_fd=2;
    for(i=0;i<n;++i) { argv[i]=storage[i]; u_s6_pack(argv[i],U_ARG_WORDS,args[i]); }
    return UTILITY_PROGRAM_ENTRY(GREP)(n,argv,0,&io);
}
#define RUN(a) run(a,sizeof(a)/sizeof(*a))
#define CHECK(x) do { if (!(x)) { fprintf(stderr,"FAIL %d: %s [%s]\n",__LINE__,#x,out); return 1; } } while(0)
int main(void)
{
    const char *a[]={"GREP","^A"};
    const char *b[]={"GREP","-F","A.*B","A"};
    const char *c[]={"GREP","-VN","^A","-"};
    const char *d[]={"GREP","-Q","ALPHA"};
    const char *e[]={"GREP","-C","^A"};
    const char *f[]={"GREP","-X","A"};
    const char *g[]={"GREP","-Z","A"};
    const char *h[]={"GREP","["};
    const char *i[]={"GREP","A","MISSING"};
    CHECK(RUN(a)==0 && !strcmp(out,"ALPHA\r\nA.*B\r\n"));
    CHECK(RUN(b)==0 && !strcmp(out,"A.*B\r\n") && closed==1);
    CHECK(RUN(c)==0 && !strcmp(out,"2:BETA\r\n") && closed==0);
    CHECK(RUN(d)==0 && pos==2 && !outlen);
    CHECK(RUN(e)==0 && !strcmp(out,"2\r\n"));
    CHECK(RUN(f)==1 && !outlen);
    CHECK(RUN(g)==2); CHECK(RUN(h)==2); CHECK(RUN(i)==2);
    puts("GREP host PASS"); return 0;
}
