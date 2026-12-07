/* Compare exact packed lexer output, parser diagnostics and AST structure
 * with the retained V50 source. No comparison depends on host pointers
 * or struct padding. Exercise count-only, fill, and in-place parsing. */
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include "dsh_lex.h"
#include "dsh_parse.h"

extern int old_lex(const struct dsh_line *, dsh_record *, unsigned int,
    unsigned int *, int *, kword_t *, unsigned int *);
extern int old_parse(const dsh_record *, unsigned int, struct dsh_node *,
    unsigned int, dsh_record *, unsigned int *, unsigned int *,
    unsigned int *, struct dsh_parse_diag *);

#define PAYLOAD_WORDS (DSH_LEX_MAX_TOKENS * 16U)
struct result {
        kword_t payload[PAYLOAD_WORDS+1U];
        dsh_record tokens[DSH_LEX_MAX_TOKENS+1U];
        struct dsh_node nodes[DSH_PARSE_MAX_NODES+1U];
        struct dsh_parse_diag diag;
        unsigned int count, words, root, used, args;
        int rc, err;
};

static unsigned long cases, parsed;
static void check(int ok, const char *input, const char *where)
{
        if (!ok) {
                fprintf(stderr, "FAIL %s case %lu: [%s]\n", where, cases, input);
                exit(1);
        }
}

static void make_line(struct dsh_line *line, const char *input)
{
        unsigned int i;
        dsh_line_clear(line);
        for (i=0U; input[i]; ++i) {
                check(i<DSH_LINE_MAX_CHARS && input[i]>=040 &&
                    input[i]<=0137,input,"line");
                line->words[i/6U] |= (kword_t)(input[i]-040) <<
                    (30U-6U*(i%6U));
        }
        line->len=i;
}

static long offset(const kword_t *p, const kword_t *base)
{
        return p ? (long)(p-base) : -1L;
}

static void compare(const char *input, unsigned int tokmax,
    unsigned int nodemax)
{
        struct dsh_line line;
        struct result a,b;
        unsigned int i,n,w;
        int rc,err;
        ++cases;
        make_line(&line,input);
        memset(&a,0,sizeof(a)); memset(&b,0,sizeof(b));
        a.payload[PAYLOAD_WORDS]=b.payload[PAYLOAD_WORDS]=012345UL;
        a.rc=old_lex(&line,a.tokens,tokmax,&a.count,&a.err,
            a.payload,&a.words);
        b.rc=dsh_lex_s6_line(&line,b.tokens,tokmax,&b.count,&b.err,
            b.payload,&b.words);
        check(a.rc==b.rc && a.count==b.count && a.words==b.words &&
            a.err==b.err,input,"lex");
        check(memcmp(a.payload,b.payload,sizeof(a.payload))==0 &&
            b.payload[PAYLOAD_WORDS]==012345UL,input,"payload");
        for (i=0U;i<a.count;++i)
                check(offset(a.tokens[i],a.payload)==
                    offset(b.tokens[i],b.payload),input,"token");
        rc=dsh_lex_s6_line(&line,0,tokmax,&n,&err,0,&w);
        check(rc==b.rc && n==b.count && w==b.words && err==b.err,
            input,"count only");
        if (a.rc!=DSH_OK) return;
        ++parsed;
        a.rc=old_parse(a.tokens,a.count,a.nodes,nodemax,a.tokens,
            &a.root,&a.used,&a.args,&a.diag);
        b.rc=dsh_parse_tokens_diag(b.tokens,b.count,b.nodes,nodemax,b.tokens,
            &b.root,&b.used,&b.args,&b.diag);
        check(a.rc==b.rc && a.root==b.root && a.used==b.used &&
            a.args==b.args && a.diag.code==b.diag.code &&
            a.diag.token==b.diag.token && a.diag.expect==b.diag.expect,
            input,"parse result");
        check(memcmp(a.payload,b.payload,sizeof(a.payload))==0,
            input,"parse payload");
        for (i=0U;i<DSH_LEX_MAX_TOKENS+1U;++i)
                check(offset(a.tokens[i],a.payload)==
                    offset(b.tokens[i],b.payload),input,"parse index");
        for (i=0U;i<DSH_PARSE_MAX_NODES+1U;++i) {
                struct dsh_node *x=&a.nodes[i],*y=&b.nodes[i];
                check(x->type==y->type && x->child[DSH_CHILD_LEFT]==y->child[DSH_CHILD_LEFT] &&
                    x->child[DSH_CHILD_RIGHT]==y->child[DSH_CHILD_RIGHT] && x->child[DSH_CHILD_EXTRA]==y->child[DSH_CHILD_EXTRA] &&
                    x->argc==y->argc &&
                    offset(x->redir[0],a.payload)==offset(y->redir[0],b.payload) &&
                    offset(x->redir[1],a.payload)==offset(y->redir[1],b.payload) &&
                    (x->args ? x->args-a.tokens : -1)==
                    (y->args ? y->args-b.tokens : -1),input,"node");
        }
}

static uint32_t seed=UINT32_C(0x51d5a5);
static unsigned int next(unsigned int n)
{
        seed=seed*UINT32_C(1664525)+UINT32_C(1013904223);
        return (unsigned int)((seed>>8)%n);
}

int main(void)
{
        static const char alphabet[]="A ;&!<>()$'\"\\#";
        static const char *words[]={"ECHO","A","TRUE","FALSE","IF","THEN",
            "ELSE","FI","WHILE","UNTIL","DO","DONE","FOR","IN","DEF",
            "CASE","WHEN","ESAC","BEGIN","END","AND","OR","NOT",";","&",
            "!","<",">",">>","(",")","$( ECHO X )","'IF'","\"A B\"","''",
            "$A","\\$A","# END"};
        static const char *grammar[]={
            "", "ECHO A", "IF TRUE THEN ECHO Y ELSE ECHO N FI",
            "FOR A IN B C DO ECHO $A DONE", "DEF F DO TRUE DONE",
            "CASE A IN WHEN B DO FALSE WHEN A DO TRUE ESAC",
            "NOT TRUE ! FALSE AND TRUE OR FALSE",
            "BEGIN ECHO A; ECHO B END &", "( TRUE; FALSE )",
            "ECHO $( ECHO A ) > X", "ECHO A ! CAT ! CAT ! CAT ! CAT ! CAT ! CAT ! CAT",
            "TRUE; FALSE; TRUE; FALSE; TRUE; FALSE; TRUE; FALSE",
            "IF THEN", "ECHO >", "ECHO $( )", "ECHO $( ECHO 'A' )",
            "TRUE !", "TRUE AND", "BEGIN TRUE", "CASE A IN ESAC",
            "FOR X IN DO TRUE DONE", "TRUE & ; & FALSE", "ECHO A''"
        };
        char input[DSH_LINE_MAX_CHARS+1U];
        unsigned int i,j,n,k,v,m,cap;
        /* All strings through four characters in the operator/quote alphabet. */
        for (n=0U,m=1U;n<=4U;++n,m*=sizeof(alphabet)-1U)
                for (i=0U;i<m;++i) {
                        v=i;
                        for(j=0U;j<n;++j) {
                                input[j]=alphabet[v%(sizeof(alphabet)-1U)];
                                v/=sizeof(alphabet)-1U;
                        }
                        input[n]=0;
                        compare(input,32U,16U);
                        compare(input,i%4U,i%3U);
                }
        for (i=0U;i<sizeof(grammar)/sizeof(grammar[0]);++i)
                for (j=0U;j<=32U;++j)
                        for (k=0U;k<=16U;++k)
                                compare(grammar[i],j,k);
        for (i=0U;i<=180U;++i) {
                memset(input,'A',i); input[i]=0; compare(input,32U,16U);
                memset(input,' ',i); input[i]=0; compare(input,32U,16U);
                if (i>=2U) {
                        input[0]=input[i-1U]='\'';
                        compare(input,32U,16U);
                }
        }
        for (i=0U;i<30000U;++i) {
                n=next(181U);
                for (j=0U;j<n;++j) input[j]=(char)(040+next(64U));
                input[n]=0;
                compare(input, next(33U), next(17U));
                n=0U; cap=next(33U);
                for (j=0U;j<cap;++j) {
                        const char *word=words[next(sizeof(words)/sizeof(words[0]))];
                        k=(unsigned int)strlen(word);
                        if (n+k+1U>180U) break;
                        if(n)input[n++]=' ';
                        memcpy(input+n,word,k); n+=k;
                }
                input[n]=0;
                compare(input,32U,16U);
        }
        printf("PASS V50/V51 lexer/parser exact equivalence: %lu cases, %lu parsed\n",
            cases,parsed);
        return 0;
}
