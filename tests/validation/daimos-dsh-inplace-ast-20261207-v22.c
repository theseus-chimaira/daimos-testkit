/* Compare the separate and in-place parser contracts on the native ABI.
 * No host byte-size assumptions. Guard both ends of all record arenas. */
#include "dsh_parse.h"
#include "dsh_lex.h"

static struct dsh_line line;
static struct { kword_t lo; dsh_record t[32]; kword_t hi; } input, inplace, args;
static struct { kword_t lo; struct dsh_node n[16]; kword_t hi; } separate, compact;
static struct { kword_t lo; kword_t data[512]; kword_t hi; } data1,data2;
static const kword_t guard = 012345670123UL;
int u_putc(int fd,int ch) { (void)fd; (void)ch; return 0; }

static int make_line(const char *s)
{
        unsigned int i;
        dsh_line_clear(&line);
        for (i=0U; *s; ++s,++i) {
                if (i>=DSH_LINE_MAX_CHARS || *s<040 || *s>0137) return -1;
                line.words[i/6U] |= (kword_t)(*s-040) << (30U-6U*(i%6U));
        }
        line.len=i;
        return 0;
}
static int same_record(const kword_t *a,const kword_t *b)
{
        unsigned int i,n;
        n=dsh_record_words(a);
        if(n!=dsh_record_words(b)) return 0;
        for(i=0U;i<n;++i) if(a[i]!=b[i]) return 0;
        return 1;
}
static int text_eq(const kword_t *record,const char *s)
{
        struct dsh_s6 value;
        return dsh_s6_from_counted(&value,record)==0 && dsh_s6_eq_text(&value,s);
}
static int same_nodes(unsigned int count,unsigned int used)
{
        const struct dsh_node *a,*b;
        unsigned int i,j;
        for(i=0U;i<used;++i) {
                a=&separate.n[i]; b=&compact.n[i];
                if(a->type!=b->type || a->child[DSH_CHILD_LEFT]!=b->child[DSH_CHILD_LEFT] || a->child[DSH_CHILD_RIGHT]!=b->child[DSH_CHILD_RIGHT] ||
                    a->child[DSH_CHILD_EXTRA]!=b->child[DSH_CHILD_EXTRA] || a->argc!=b->argc) return 0;
                if(b->args<inplace.t || b->args+b->argc>inplace.t+count) return 0;
                for(j=0U;j<a->argc;++j) {
                        if(!same_record(a->args[j],b->args[j])) return 0;
                }
                for(j=0U;j<2U;++j) {
                        if((a->redir[j]==0)!=(b->redir[j]==0)) return 0;
                        if(a->redir[j] && !same_record(a->redir[j],b->redir[j])) return 0;
                }
        }
        return 1;
}
int main(void)
{
        static const char *const cases[]={
                "", "ECHO A", "ECHO I''F \\AND '*'",
                "ECHO A < IN B > OUT C >> LAST", "< IN > OUT ECHO A",
                "ECHO > A < B > C D < E F", "ECHO $(ECHO SUB) > OUT X < IN",
                "ECHO < IN $(ECHO SUB) X > OUT", "$(ECHO ECHO) A > OUT",
                "IF TRUE THEN ECHO A > OUT ELSE ECHO B < IN FI",
                "FOR I IN A B DO ECHO $I > OUT DONE",
                "CASE A IN WHEN A B DO ECHO YES WHEN C DO ECHO NO ESAC",
                "DEF F DO BEGIN ECHO $1 > OUT; CAT < IN END DONE",
                "WHILE FALSE DO ECHO A DONE", "UNTIL TRUE DO ECHO A DONE",
                "BEGIN TRUE AND ECHO A; FALSE OR ECHO B END &",
                "( ECHO A ! CAT )", "NOT FALSE", "ECHO A; ECHO B; ECHO C",
                "ECHO A B C D E F G H I J K L M N O P Q R S T U V W",
                "ECHO A B C D E F G H I J K L M N O P Q R S T U V W X",
                "ECHO A >", "IF TRUE THEN ECHO A", "ECHO $(ECHO X",
                "ECHO $(ECHO X) $(ECHO Y)", "FOR I IN A B DO DONE",
                "CASE A IN WHEN DO TRUE ESAC", "< IN", "ECHO A !", 0
        };
        unsigned int c,cap,count,i,words,j,ar,br,au,bu,aa,ba,expected;
        int rc1,rc2;
        struct dsh_parse_diag da,db;
        data1.lo=data1.hi=data2.lo=data2.hi=guard;
        input.lo=input.hi=inplace.lo=inplace.hi=args.lo=args.hi=guard;
        separate.lo=separate.hi=compact.lo=compact.hi=guard;
        for(c=0U;cases[c];++c) {
                if(make_line(cases[c])) return 1;
                for(cap=0U;cap<=16U;++cap) {
                        for(i=0U;i<32U;++i) inplace.t[i]=0;
                        if(dsh_lex_s6_line(&line,input.t,32U,&count,0,data1.data,&words) ||
                            dsh_lex_s6_line(&line,inplace.t,32U,&count,0,data2.data,&words)) return 1;
                        ar=br=au=bu=aa=ba=DSH_NONE;
                        rc1=dsh_parse_tokens_diag(input.t,count,separate.n,cap,args.t,&ar,&au,&aa,&da);
                        rc2=dsh_parse_tokens_diag(inplace.t,count,compact.n,cap,inplace.t,&br,&bu,&ba,&db);
                        if(rc1!=rc2 || da.code!=db.code || da.token!=db.token || da.expect!=db.expect) return 100+c;
                        if(!rc1) {
                                expected=0U;
                                for(j=0U;j<au;++j) {
                                        expected+=separate.n[j].argc;
                                }
                                if(ar!=br || au!=bu || aa!=expected || ba!=expected || ba>count ||
                                    !same_nodes(ba,au)) return 200+c;
                                for(j=ba;j<count;++j) inplace.t[j]=0;
                                if(!same_nodes(ba,au)) return 600+c;
                        } else if(aa!=DSH_NONE || ba!=DSH_NONE) return 700+c;
                        if(input.lo!=guard || input.hi!=guard || inplace.lo!=guard || inplace.hi!=guard ||
                            args.lo!=guard || args.hi!=guard || separate.lo!=guard || separate.hi!=guard ||
                            compact.lo!=guard || compact.hi!=guard || data1.lo!=guard || data1.hi!=guard || data2.lo!=guard || data2.hi!=guard) return 300+c;
                        for(i=count;i<32U;++i) if(inplace.t[i]) return 400+c;
                }
        }
        /* Independent checks: in-place redirection insertion must retain
         * both paths and every ordinary argument across repeated redirects. */
        if(make_line("ECHO A < IN B > OUT C >> LAST") || dsh_lex_s6_line(&line,inplace.t,32U,&count,0,data2.data,&words) ||
            dsh_parse_tokens(inplace.t,count,compact.n,16U,inplace.t,&br,&bu, 0) || bu!=1U ||
            compact.n[br].argc!=4U || !text_eq(compact.n[br].args[0],"ECHO") ||
            !text_eq(compact.n[br].args[1],"A") || !text_eq(compact.n[br].args[2],"B") ||
            !text_eq(compact.n[br].args[3],"C") || !text_eq(compact.n[br].redir[0],"IN") ||
            !text_eq(compact.n[br].redir[1],"LAST") || (compact.n[br].child[DSH_NODE_FLAGS]&7U)!=7U) return 500;
        return 0;
}
