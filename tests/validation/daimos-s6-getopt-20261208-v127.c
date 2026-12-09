/* Independent expected-result checks; no dependency on DSH or its heap. */
#include "s6_getopt-v1.h"
kword_t __test_exit;
static kword_t a[11], b[11], c[11];
static void pack(struct s6opt_word *w,kword_t *p,const char *s)
{
        unsigned int i,n=0U;
        for(i=0;i<11U;++i)p[i]=0;
        while(s[n]){p[n/6U]|=(kword_t)(s[n]-32)<<(30U-6U*(n%6U));++n;}
        w->words=p;w->len=n;
}
static int test(const char *spec,const char *word,const char *next,
    unsigned int offset,int kind,int option,unsigned int advance,
    unsigned int new_offset,const char *arg,int silent)
{
        struct s6opt_word x,y,z;
        struct s6opt_result r;
        unsigned int i,j;
        int rc;
        pack(&x,a,spec);
        if(word)pack(&y,b,word);
        if(next)pack(&z,c,next);
        r.offset=offset;
        rc=s6_getopt_v1(&x,word?&y:0,next?&z:0,&r);
        if(rc!=kind)return 1;
        if(kind==S6OPT_BAD)return 0;
        if(r.option!=option||r.advance!=advance||r.offset!=new_offset||r.silent!=silent)return 2;
        if(!arg)return r.arg.words!=0?3:0;
        if(!r.arg.words || (r.arg.words!=b && r.arg.words!=c))return 4;
        for(i=0;arg[i];++i){
                if(i>=r.arg.len)return 5;
                j=r.first+i;
                if(((r.arg.words[j/6U]>>(30U-6U*(j%6U)))&077UL)!=(kword_t)(arg[i]-32))return 6;
        }
        return i!=r.arg.len?7:0;
}
#define T(spec,word,next,off,k,o,a,n,arg,s) \
        do { if(test(spec,word,next,off,k,o,a,n,arg,s))return __LINE__; } while(0)
int main(void)
{
        T("AB:","-ABDATA","TAIL",0,S6OPT_OPTION,'A',0,2,0,0);
        T("AB:","-ABDATA","TAIL",2,S6OPT_OPTION,'B',1,0,"DATA",0);
        T("AB:","-AB","VALUE",2,S6OPT_OPTION,'B',2,0,"VALUE",0);
        T("B:","-B","",0,S6OPT_OPTION,'B',2,0,"",0);
        T("B:","-B","-A",0,S6OPT_OPTION,'B',2,0,"-A",0);
        T("B:","-B",0,0,S6OPT_MISSING,'B',1,0,0,0);
        T(":B:","-B",0,0,S6OPT_MISSING,'B',1,0,0,1);
        T("A","-QA",0,0,S6OPT_UNKNOWN,'Q',0,2,0,0);
        T(":A","-QA",0,0,S6OPT_UNKNOWN,'Q',0,2,0,1);
        T("A","-QA",0,2,S6OPT_OPTION,'A',1,0,0,0);
        T("A","--","-A",0,S6OPT_END,'?',1,S6OPT_END_OFFSET,0,0);
        T("A","-A",0,S6OPT_END_OFFSET,S6OPT_END,'?',0,S6OPT_END_OFFSET,0,0);
        T("A","-",0,0,S6OPT_END,'?',0,S6OPT_END_OFFSET,0,0);
        T("A","VALUE","-A",0,S6OPT_END,'?',0,S6OPT_END_OFFSET,0,0);
        T("A",0,0,0,S6OPT_END,'?',0,S6OPT_END_OFFSET,0,0);
        T("A","",0,0,S6OPT_END,'?',0,S6OPT_END_OFFSET,0,0);
        T("A::","-A",0,0,S6OPT_BAD,0,0,0,0,0);
        T("?","-A",0,0,S6OPT_BAD,0,0,0,0,0);
        T("A","-A",0,4,S6OPT_BAD,0,0,0,0,0);
        T("","-A",0,0,S6OPT_UNKNOWN,'A',1,0,0,0);
        T("A1:","-1VALUE",0,0,S6OPT_OPTION,'1',1,0,"VALUE",0);
        T("ABCDE:","-ABCDE0123456789",0,5,S6OPT_OPTION,'E',1,0,"0123456789",0);
        T("ABCDE:","-ABCDE", "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789ABCDEFGHIJKLMNOPQR",5,S6OPT_OPTION,'E',2,0,"0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789ABCDEFGHIJKLMNOPQR",0);
        return 0;
}
