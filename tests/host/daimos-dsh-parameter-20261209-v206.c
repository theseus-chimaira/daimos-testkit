/* Exercise production lexer and expander with one ephemeral variable lookup
 * buffer, just like the native table. No separate expansion implementation. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "dsh_lex.h"
static struct dsh_state state;
static struct dsh_s6 vars[3], scratch;
static int defined[3], refuse, stores, diagnostics;
static char err[160];
static unsigned int errlen;
static int slot(const struct dsh_s6 *name)
{
        int ch=dsh_s6_get(name,0);
        return name->len==1 && ch>='A' && ch<='C' ? ch-'A' : -1;
}
const struct dsh_s6 *dsh_var_get(const struct dsh_state *st,const struct dsh_s6 *name)
{
        int i=slot(name);(void)st;
        dsh_s6_clear(&scratch);
        if(i<0||!defined[i])return 0;
        scratch=vars[i];return &scratch;
}
int dsh_assign_var(struct dsh_state *st,const struct dsh_s6 *name,const struct dsh_s6 *value,int exported)
{
        int i=slot(name);(void)st;
        if(exported!=-1||i<0||refuse)return -1;
        vars[i]=*value;defined[i]=1;++stores;return 0;
}
int dsys_getpid(void){return 12;}
int dsys_getcwd(kword_t *p,unsigned int n){(void)p;(void)n;return -1;}
int u_putc(int fd,int ch){if(fd!=2||errlen+1>=sizeof(err))abort();err[errlen++]=(char)ch;err[errlen]=0;return 0;}
int u_puts(int fd,const char *s){while(*s)u_putc(fd,*s++);return 0;}
int u_crlf(int fd){++diagnostics;return u_putc(fd,'\n');}
static void pack(struct dsh_s6 *s,const char *p){dsh_s6_clear(s);while(*p)if(dsh_s6_append(s,*p++))abort();}
static void set(int i,const char *p){defined[i]=p!=0;pack(&vars[i],p?p:"");}
static void check(const char *src,const char *expect,int quoted,int count,const char *error)
{
        struct dsh_line line;struct dsh_s6 out;struct dsh_mask q;
        kword_t arena[32];dsh_record tokens[2];unsigned int nt=0,words=32,i;int pos,rc,before=stores;
        memset(&line,0,sizeof(line));
        for(i=0;src[i];++i){line.words[i/6U]|=(kword_t)(src[i]-32)<<(30U-6U*(i%6U));++line.len;}
        errlen=0;err[0]=0;diagnostics=0;
        if(dsh_lex_s6_line(&line,tokens,2,&nt,&pos,arena,&words)!=0||nt!=1) {fprintf(stderr,"LEX %s nt=%u\n",src,nt);exit(1);}
        rc=dsh_expand_record(&state,tokens[0],&out,&q);
        if((rc==0)!=(expect!=0)||(expect&&!dsh_s6_eq_text(&out,expect))||stores-before!=count||strcmp(err,error?error:"")||diagnostics!=(error!=0)){
                fprintf(stderr,"FAIL %s rc=%d len=%u stores=%d err='%s'\n",src,rc,out.len,stores-before,err);exit(1);}
        if(expect&&quoted>=0)for(i=0;i<out.len;++i)if(dsh_mask_test(&q,i)!=quoted){fprintf(stderr,"QUOTE %s %u\n",src,i);exit(1);}
}
int main(void)
{
        set(0,0);set(1,0);set(2,0);
#if DSH_MINIMAL_PROFILE
        check("$[A:-X]",0,-1,0,0);
        check("$[A:=X]",0,-1,0,0);
        check("$[A:+X]",0,-1,0,0);
        check("$[A:?X]",0,-1,0,0);
        check("$[A:-$[B:=X]]",0,-1,0,0);
        check("$[A]","",0,0,0);
        set(0,"YES");
        check("$A","YES",0,0,0);
        check("$[A]","YES",0,0,0);
        check("\"$[A]\"","YES",1,0,0);
        check("'$[A:=NO]'","$[A:=NO]",1,0,0);
        check("$[A:-X]",0,-1,0,0);
        check("$[A",0,-1,0,0);
        puts("Minimal parameter expansion: 12 cases PASS");return 0;
#else
        check("$[A:-X]","X",0,0,0);
        check("$[A:+X]","",0,0,0);
        check("$[A:=X]","X",0,1,0);
        check("$[A:=Y]","X",0,0,0);
        check("$[A:+$[B:=YES]]","YES",0,1,0);
        check("$[A:-$[C:=NO]]","X",0,0,0);
        check("$[C]","",0,0,0);
        check("$[A:?$[C:=NO]]","X",0,0,0);
        set(0,"");check("$[A:-Y]","Y",0,0,0);
        check("$[A:=]","",0,1,0);
        check("$[A:?]",0,-1,0,"DSH: PARAMETER: A: UNSET OR EMPTY\n");
        check("\"$[A:?NEED $B]\"",0,-1,0,"DSH: PARAMETER: A: NEED YES\n");
        check("$[A:-$[C:=Z]]","Z",0,1,0);
        check("\"$[A:-*]\"","*",1,0,0);
        check("$[A:-'*']","*",1,0,0);
        check("'$[A:=NO]'","$[A:=NO]",1,0,0);
        check("$[A:-X\\]Y]","X]Y",-1,0,0);
        check("$[A:-$$[]","12[",0,0,0);
        check("$[A:-$[B:-$[C:-$[D:-X]]]]","YES",0,0,0);
        check("$[A:-$[B:-$[C:-$[D:-$[E:-X]]]]]",0,-1,0,0);
        check("$[A:-$[B:=X]",0,-1,0,0);
        check("$[A:X]",0,-1,0,0);
        check("$[:=X]",0,-1,0,0);
        refuse=1;check("$[A:=VALUE]",0,-1,0,0);refuse=0;
        if(vars[0].len)return 2;
        set(1,"ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ01");
        check("PRE$[A:=$B]",0,-1,0,0);
        if(vars[0].len)return 3;
        puts("Standard parameter expansion: 25 cases PASS");return 0;
#endif
}
