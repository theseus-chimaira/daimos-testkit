/* Compare the actual CCERR implementation, including native varargs.
 * The old formatter is the oracle for bounded, well-formed messages.
 * Oversized messages are exercised only on the streaming candidate.
 */
#include "cc.h"
#include "ccerr.h"
#include <stdio.h>
#include <string.h>

FILE *outmsgs;
int wrnlev, fline, eof, token, nerrors, nwarns;
int ctftab[256];
filename inpfname;
char nopnames_v63v[] =
#define tokdef(n,s,t,p) #n "\0"
#include "cctoks.h"
#undef tokdef
    ;
char *nopname[] = {
#define tokdef(n,s,t,p) #n,
#include "cctoks.h"
#undef tokdef
};
static NODE n;
static SYMBOL sym;
int nodeidx(NODE *p) { return p == &n ? 13 : -1; }
void nextoken(void) { token=T_EOF; eof=1; }

static void messages(void)
{
    int i;
    char *p;
    const char *names[]={"normal","member","label","tag","quoted"};
    const int prefix[]={0,SPC_SMEM,SPC_LABEL,SPC_TAG,SPC_IDQUOT};
    outmsgs=stderr;
    for(i=0;i<5;++i) {
        p=sym.Sname;
        if(prefix[i]) *p++=prefix[i];
        strcpy(p,(char *)names[i]);
        jmsg("symbol %S",&sym);
    }
    n.Nop=N_ICONST;
    jmsg("node %N; token %Q; unknown %Q",&n,Q_IDENT,-1);
    jmsg("zero %%. string [%s] [%10.3s] [%-8s] [%s]",
         "abc","abcdef","foo",(char *)0);
    jmsg("chars [%c][%4c][%-4c][%c]",'A','B','C',0);
    jmsg("signed [%+8d][% 8d][%08d][%-8d][% .0d][%.0d]",
         123,123,-123,-123,0,0);
    jmsg("base [%#o][%#o][%#.0o][%#08x][%#8X][%#.4o]",
         7U,0U,0U,0x2aU,0x2aU,7U);
    jmsg("long %ld %lu %lo %lX",-(1L<<35), ((0777777UL<<18)|0777777UL),
         ((0777777UL<<18)|0777777UL), ((0777777UL<<18)|0777777UL));
    jmsg("floats [%8.3f][%-9g][%Le]",1.0,2.0,(long double)3.0);
    jmsg("replacement %E discarded","%d/%s",5,"ok");
    jmsg("unknown %z");
    strcpy(inpfname,"test.c");
    fline=17;
    note("note %d",1);
    advise("advise %s","x");
    warn("warn %Q",Q_IDENT);
    int_warn("internal");
    error("error %d",2);
    int_error("bad");
    jwarn("job warning %d",7);
    outmsgs=stdout;
    jmsg("both %d",42);
    outmsgs=stderr;
}
#if defined(__COMPILER_KCC__)
#include "u.h"
#include "expected-v64r.h"
static char captured[4096], captured_out[128], longtext[3501];
static int nc,no,overflow;
void *malloc(size_t n) { (void)n;return 0; }
void free(void *p) { (void)p; }
void *memset(void *p,int c,size_t n)
{
    char *s=p; while(n--) *s++=c; return p;
}
char *strchr(char *s,int c)
{ while(*s && *s!=c) ++s;return *s==c?s:0; }
size_t strlen(char *s)
{ size_t n=0;while(s[n]) ++n;return n; }
char *strcpy(char *d,char *s)
{ char *p=d;while((*p++=*s++)!=0) ;return d; }
int u_s6_pack(kword_t *p,unsigned int n,const char *s)
{ (void)p;(void)n;(void)s;return -1; }
int dsys_open(kword_t *p,unsigned int f)
{ (void)p;(void)f;return -1; }
int dsys_close(int fd) { (void)fd;return -1; }
int dsys_read_words(int fd,kword_t *b,unsigned int n)
{ (void)fd;(void)b;(void)n;return -1; }
int dsys_write_words(int fd,kword_t *b,unsigned int n)
{ (void)fd;(void)b;(void)n;return -1; }
int dsys_readchar(int fd) { (void)fd;return -1; }
int dsys_writechar(int fd,int ch)
{
    if(fd==2 && nc<4095) captured[nc++]=ch;
    else if(fd==1 && no<127) captured_out[no++]=ch;
    else {overflow=1;return -1;}
    return 0;
}
static int equal(const char *a,const char *b)
{ while(*a && *a==*b) ++a,++b;return *a==*b; }
int main(void)
{
    int i;
    messages();
    if(overflow || !equal(captured,expected_err) ||
       !equal(captured_out,expected_out) || nerrors!=2 || nwarns!=4) return 1;
    nc=0;
    for(i=0;i<3500;++i) longtext[i]='a'+i%26;
    longtext[3500]=0;
    jmsg("%s",longtext);
    if(overflow || nc!=3509 || captured[nc-1]!='\n') return 2;
    for(i=0;i<3500;++i) if(captured[8+i]!=longtext[i]) return 3;
    return 0;
}
#else
int main(int argc,char **argv)
{
    static char longtext[3501];
    int i;
    (void)argv;
    messages();
    if(argc>1) {
        for(i=0;i<3500;++i) longtext[i]='a'+i%26;
        jmsg("%s",longtext);
    }
    return nerrors!=2 || nwarns!=4;
}
#endif
