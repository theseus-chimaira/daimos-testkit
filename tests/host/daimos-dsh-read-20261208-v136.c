/* Exact shared executor READ helper with real packed-text reader. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "dsh.h"
#include "text.h"
/* Inject the historical trap interruption at the mocked I/O boundary. */
#undef dsh_trap_collect
static struct dsh_state state;
static struct dsh_s6 vars[DSH_MAX_ARGS], names[DSH_MAX_ARGS];
static kword_t *argv[DSH_MAX_ARGS];
static kword_t stream[40];
static unsigned int len,pos,tty,reads,stores,fail_store,trap,fail_at;
static const char *input;
static int final_char;
int dsh_trap_collect(void) { return trap; }
int dsys_procctl(unsigned int op,unsigned int arg) { if(op!=SYS_PROCCTL_ISATTY || arg)abort();return tty?0:-1; }
int dsys_readchar(int fd)
{
        (void)fd;++reads;
        if(fail_at==reads)return -1;
        if(*input)return (unsigned char)*input++;
        return final_char;
}
int dsys_read_words(int fd,kword_t *out,unsigned int count)
{
        unsigned int i,n=len-pos;
        (void)fd;++reads;if(fail_at==reads)return -1;
        if(n>count)n=count;
        for(i=0;i<n;++i)out[i]=stream[pos++];
        return (int)n;
}
int dsys_close(int fd){(void)fd;abort();}
int dsh_assign_var(struct dsh_state *st,const struct dsh_s6 *name,const struct dsh_s6 *v,int exported)
{
        unsigned int i;(void)st;
        if(exported!=0)abort();
        ++stores;if(stores==fail_store)return -1;
        for(i=1;i<DSH_MAX_ARGS;++i)if(dsh_s6_equal(name,&names[i])){vars[i]=*v;return 0;}
        abort();
}
#include "read-helper-v136.h"
static void pack(struct dsh_s6 *s,const char *p)
{
        dsh_s6_clear(s);while(*p)if(dsh_s6_append(s,*p++))abort();
}
static void reset(void)
{
        unsigned int i;len=pos=tty=reads=stores=fail_store=trap=fail_at=0;
        input="";final_char=-2;
        for(i=1;i<DSH_MAX_ARGS;++i){char n[2];n[0]=(char)('A'+i-1);n[1]=0;pack(&names[i],n);argv[i]=(kword_t *)&names[i];pack(&vars[i],"OLD");}
}
static void record(const char *s)
{
        unsigned int i,n=(unsigned int)strlen(s);
        stream[len++]=(1UL<<30)|n;
        for(i=0;i<n;++i){if(i%6U==0U)stream[len++]=0;stream[len-1U]|=(kword_t)(s[i]-32)<<(30U-6U*(i%6U));}
}
#define C(x,n) do { if(!(x)){fprintf(stderr,"FAIL %d reads=%u stores=%u\n",n,reads,stores);return n;} } while(0)
#define V(i,s) dsh_s6_eq_text(&vars[i],s)
int main(void)
{
        unsigned int i;char longline[80];
        reset();record("  A  B   C D  ");C(!dsh_read_builtin(&state,2,argv)&&V(1,"  A  B   C D  "),1);
        reset();record("  A  B   C D  ");C(!dsh_read_builtin(&state,4,argv)&&V(1,"A")&&V(2,"B")&&V(3,"C D"),2);
        reset();record("A");record("");C(!dsh_read_builtin(&state,4,argv)&&V(1,"A")&&V(2,"")&&V(3,""),3);
        C(!dsh_read_builtin(&state,4,argv)&&V(1,"")&&V(2,"")&&V(3,""),4);
        C(dsh_read_builtin(&state,4,argv)==1&&stores==6,5);
        reset();record("A B");pack(&names[2],"1BAD");C(dsh_read_builtin(&state,3,argv)==2&&!reads&&!stores,6);
        reset();record("A B");fail_store=2;C(dsh_read_builtin(&state,3,argv)==1&&V(1,"A")&&V(2,"OLD"),7);
        reset();record("A B");--len;C(dsh_read_builtin(&state,3,argv)==1&&!stores,8);
        reset();tty=1;input="abc def\r";C(!dsh_read_builtin(&state,3,argv)&&V(1,"ABC")&&V(2,"DEF"),9);
        reset();tty=1;input="abc def";C(dsh_read_builtin(&state,3,argv)==1&&V(1,"ABC")&&V(2,"DEF"),10);
        reset();tty=1;input="abc\004NEXT\r";C(dsh_read_builtin(&state,2,argv)==1&&V(1,"ABC"),11);
        C(!dsh_read_builtin(&state,2,argv)&&V(1,"NEXT"),12);
        reset();tty=1;C(dsh_read_builtin(&state,3,argv)==1&&!stores,13);
        reset();tty=1;input="ABC";trap=1;final_char=-1;C(dsh_read_builtin(&state,3,argv)==2&&!stores,14);
        reset();tty=1;input="ABC";final_char=-1;C(dsh_read_builtin(&state,3,argv)==1&&!stores,15);
        for(i=0;i<65U;++i)longline[i]='X';
        longline[65]='\r';memcpy(longline+66,"NEXT\r",6);
        reset();tty=1;input=longline;C(dsh_read_builtin(&state,2,argv)==1&&!stores,16);
        C(!dsh_read_builtin(&state,2,argv)&&V(1,"NEXT"),17);
        reset();longline[64]=0;record(longline);C(!dsh_read_builtin(&state,2,argv)&&V(1,longline),18);
        reset();longline[64]='X';longline[65]=0;record(longline);record("NEXT");C(dsh_read_builtin(&state,2,argv)==1&&!stores,19);
        C(!dsh_read_builtin(&state,2,argv)&&V(1,"NEXT"),20);
        reset();record("A B");fail_at=2;trap=1;C(dsh_read_builtin(&state,3,argv)==2&&!stores,21);
        reset();record("A B");C(dsh_read_builtin(&state,DSH_MAX_ARGS,argv)==0&&V(1,"A")&&V(2,"B")&&V(DSH_MAX_ARGS-1,""),22);
        reset();tty=1;longline[64]='\r';longline[65]=0;input=longline;
        C(!dsh_read_builtin(&state,2,argv)&&vars[1].len==64U&&stores==1U,23);
        reset();tty=1;longline[64]='X';longline[65]=0;input=longline;
        C(dsh_read_builtin(&state,2,argv)==1&&!stores,24);
        reset();tty=1;input="   \r";
        C(!dsh_read_builtin(&state,3,argv)&&V(1,"")&&V(2,""),25);
        reset();tty=1;input=" A ";
        C(dsh_read_builtin(&state,2,argv)==1&&V(1," A "),26);
        puts("READ: 26 semantic cases PASS");return 0;
}
