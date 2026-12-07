/* Exercise the actual native renderer and S6REC scanner, with bounded I/O. */
#include "sixmd-v1.h"
#include "text.h"
kword_t __test_exit;
static kword_t records[256];
static unsigned int used,pos,opens,closes,outn;
static int missing,active,fail_output,wrong_type;
static char output[512];
static int equal(const char *a,const char *b)
{
        while (*a==*b) { if (!*a) return 1; ++a; ++b; }
        return 0;
}
static void add(const char *s)
{
        kword_t r[44];
        unsigned int i,n;
        if (u_s6_pack(r,44U,s)) { used=256U; return; }
        n=1U+(r[0]+5U)/6U;
        records[used++]=r[0]|(1UL<<30);
        for(i=1;i<n;++i)records[used++]=r[i];
}
int dsys_stat(kword_t *p,struct vfs_stat *s)
{
        if(missing||!u_s6_eq(p,"/PAGES"))return -1;
        s->type=wrong_type?VFS_TYPE_DIR:VFS_TYPE_REG;
        return 0;
}
int dsys_open(kword_t *p,unsigned int f)
{
        if(active||f!=SYS_O_RDONLY||!u_s6_eq(p,"/PAGES"))return -1;
        active=1;pos=0;++opens;return 3;
}
int dsys_close(int fd)
{
        if(fd!=3||!active)return -1;
        active=0;++closes;return 0;
}
int dsys_read_words(int fd,kword_t *b,unsigned int n)
{
        if(fd!=3||!active||!n)return -1;
        if(pos==used)return 0;
        *b=records[pos++];return 1;
}
int dsys_writechar(int fd,int ch)
{
        if(fd!=1||fail_output||outn>=511U)return -1;
        output[outn++]=(char)ch;output[outn]=0;return 0;
}
int dsys_write_words(int fd,kword_t *b,unsigned int n)
{
        (void)fd;(void)b;(void)n;return -1;
}
static void reset(void){outn=0;output[0]=0;}
static int render(const char *src,const char *expected,int status)
{
        reset();return sixmd_render_line_v1(1,src)==status&&equal(output,expected);
}
static int topic(const char *name,int short_help,int rc,const char *expected)
{
        kword_t t[U_ARG_WORDS];
        if(u_s6_pack(t,U_ARG_WORDS,name))return 0;
        reset();return sixmd_render_topic_v1("/PAGES",t,1,short_help)==rc&&
            !active&&opens==closes&&equal(output,expected);
}
int main(void)
{
        if(!render("%SIXMD 1","",0)||!render("","\r\n",0)||
            !render("# @?A - @B**OLD**","A - bOLD\r\n\r\n",0)||
            !render("##@A","a\r\n\r\n",0)||
            !render("@@ \\* \\@ \\","@ * @ \\\r\n",0)||
            !render("# @A","a\r\n\r\n",0)||
            !render("A@?","A",1)||!render("A@","A",1))return 1;
        fail_output=1;if(!render("A","",1))return 2;fail_output=0;
        add("%SIXMD 1");add("# @?AB - FIRST");add("USAGE IS AB");
        add("## DESCRIPTION");add("DETAIL");add("## @?OPTIONS");
        add("### @?-F - FORCE");add("## @?OPERANDS");add("FILE");
        add("## @?FILES");add("HIDDEN");add("%SIXMD 1");
        add("# @?BRACKET - TEST");add("USAGE IS [");
        if(!topic("AB",1,0,"AB - FIRST\r\n\r\nUSAGE IS AB\r\nOPTIONS\r\n\r\n-F - FORCE\r\n\r\nOPERANDS\r\n\r\nFILE\r\n"))return 3;
        if(!topic("AB",0,0,"AB - FIRST\r\n\r\nUSAGE IS AB\r\nDESCRIPTION\r\n\r\nDETAIL\r\nOPTIONS\r\n\r\n-F - FORCE\r\n\r\nOPERANDS\r\n\r\nFILE\r\nFILES\r\n\r\nHIDDEN\r\n"))return 4;
        if(!topic("[",1,0,"BRACKET - TEST\r\n\r\nUSAGE IS [\r\n")||
            !topic("A",1,1,"")||!topic("ZZ",0,1,""))return 5;
        missing=1;if(!topic("AB",1,-1,""))return 6;missing=0;
        wrong_type=1;if(!topic("AB",1,-1,""))return 7;wrong_type=0;
        fail_output=1;if(!topic("AB",1,1,""))return 8;fail_output=0;
        records[used++]=0;if(!topic("ZZ",1,2,""))return 9;
        return 0;
}
