/* Compare direct emission with the original grammar's AST. No native
 * pointers are stored in the output. Relocation copies the complete
 * body, then independently compares every reachable node and record. */
#include "daimos-dsh-ir-wire-20261207-v59.h"
#include "dsh_lex.h"
#if !defined(__PDP10__) && !defined(__COMPILER_KCC__)
#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#endif

kword_t __test_exit;
#define PAYLOAD (DSH_LEX_MAX_TOKENS*16U)
static struct dsh_line line;
static dsh_record ta[32],tb[32];
static kword_t pa[PAYLOAD],pb[PAYLOAD];
static struct dsh_node ast[DSH_PARSE_MAX_NODES];
static kword_t buffer[IR57_MAX_WORDS+2U], moved[IR57_MAX_WORDS+2U];
static unsigned long cases, parsed, old_total, new_total;
static unsigned int seen;
static unsigned int starts[DSH_PARSE_MAX_NODES];
static unsigned int low, high, occupied;
static kword_t saved[PAYLOAD];
static dsh_record saved_index[32];
static unsigned long subtree_checks, smaller, equal, larger;
static int max_extra, max_saved;

static int record_eq(const kword_t *a, const kword_t *b, unsigned int avail)
{
        unsigned int i,n=dsh_record_words(a);
        if(n>avail) return 0;
        for(i=0;i<n;++i) if(a[i]!=b[i]) return 0;
        return 1;
}

/* Count disjoint header and operand words in the reachable subtree. */
static void extent_add(unsigned int start,unsigned int end)
{
        if(start<low) low=start;
        if(end>high) high=end;
        occupied+=end-start;
}

/* Index pairs and types are checked independently of allocation order.
 * Only valid parser-generated input is compared, not untrusted wire. */
static int same_tree(const kword_t *body,unsigned int words,
    unsigned int pc,unsigned int node,unsigned int used)
{
        const struct dsh_node *n;
        unsigned int i,argc,child,off,pos,shift;
        kword_t h;
        if(node>=used || pc>=words || pc==0U ||
            (seen&(1U<<node))) return 0;
        seen|=1U<<node;
        starts[node]=pc;
        n=&ast[node]; h=body[pc];
        argc=n->type==DSH_N_IF?0U:IR57_ARGC(h);
        if(IR57_TYPE(h)!=(unsigned int)n->type || argc!=n->argc)
                return 0;
        pos=pc+1U;
        for(i=0;i<argc;++i) {
                if(pos>=words || !record_eq(n->args[i],body+pos,words-pos))
                        return 0;
                pos+=dsh_record_words(n->args[i]);
        }
        if(n->type==DSH_N_SIMPLE) {
                if(IR57_FLAGS(h)!=n->child[DSH_NODE_FLAGS]) return 0;
                for(i=0;i<2U;++i)
                        if(n->redir[i]) {
                                if(pos>=words ||
                                    !record_eq(n->redir[i],body+pos,words-pos))
                                        return 0;
                                pos+=dsh_record_words(n->redir[i]);
                        }
                extent_add(pc,pos);
                return 1;
        }
        extent_add(pc,pos);
        for(i=0;i<(n->type==DSH_N_IF?3U:2U);++i) {
                shift=(n->type==DSH_N_IF?5U:10U)+10U*i;
                child=n->child[i];
                off=IR57_CHILD(body,pc,shift);
                if(child==DSH_NONE) {
                        if(off!=DSH_NONE) return 0;
                } else if(!same_tree(body,words,off,child,used))
                        return 0;
        }
        return 1;
}

static int compare_tokens(unsigned int na,unsigned int nb,
    unsigned int wa,unsigned int wb,unsigned int maxnodes)
{
        unsigned int i,ra,rb,ua,ub,aa,ab,words;
        unsigned int extent,oldwords,oldcap,pc,len,start;
        int delta,a,b;
        struct dsh_parse_diag da,db;
        if(na!=nb || wa!=wb) return 2;
        for(i=0;i<wb;++i) saved[i]=pb[i];
        for(i=0;i<nb;++i) saved_index[i]=tb[i];
        a=dsh_parse_tokens_diag(ta,na,ast,maxnodes,ta,&ra,&ua,&aa,&da);
        /* Bound derived from input payload + at most one word/node.
         * No reserve proportional to worst-case 8-word AST stride. */
        extent=wb+maxnodes+1U;
        buffer[0]=012345UL;buffer[extent+1U]=076543UL;
        b=ir57_parse(tb,nb,buffer+1U,extent,maxnodes,&rb,&ub,&ab,&words,&db);
        if(a!=b || da.code!=db.code || da.token!=db.token ||
            da.expect!=db.expect || buffer[0]!=012345UL ||
            buffer[extent+1U]!=076543UL) return 3;
        for(i=0;i<wb;++i) if(saved[i]!=pb[i]) return 9;
        for(i=0;i<nb;++i) if(saved_index[i]!=tb[i]) return 10;
        if(a!=DSH_OK) return 0;
        if(ua!=ub || aa!=ab || words>extent || buffer[1]!=words)
                return 4;
        seen=0;low=words;high=occupied=0U;
        if(!same_tree(buffer+1U,words,rb,ra,ua)) return 5;
        if(seen!=((1U<<ua)-1U) || low!=1U || high!=words || occupied!=words-1U) return 6;
        for(i=0;i<words;++i) moved[i+2U]=buffer[i+1U];
        seen=0;low=words;high=occupied=0U;
        if(!same_tree(moved+2U,words,rb,ra,ua)) return 7;
        if(ir59_validate(buffer+1U,words,rb,&extent) || extent!=ua) return 16;
        /* Every subtree can be sliced into its own body, with a new
         * length header and new root offset, without rewriting links.
         * Recompute original starts before each check, because the
         * comparator also records starts in the copied body. */
        for(i=0;i<ua;++i) {
                unsigned int j,submask;
                seen=0;low=words;high=occupied=0U;
                if(!same_tree(buffer+1U,words,rb,ra,ua)) return 11;
                pc=starts[i];
                seen=0;low=words;high=occupied=0U;
                if(!same_tree(buffer+1U,words,pc,i,ua) ||
                    occupied!=high-low) return 12;
                start=low;len=high-low;
                submask=seen;
                moved[1]=len+1U;
                for(j=0;j<len;++j) moved[j+2U]=buffer[start+j+1U];
                seen=0;low=len+1U;high=occupied=0U;
                if(!same_tree(moved+1U,len+1U,pc-start+1U,i,ua) ||
                    seen!=submask || low!=1U || high!=len+1U ||
                    occupied!=len) return 13;
                if(ast[i].type!=DSH_N_CASE_ARM &&
                    ir59_validate(moved+1U,len+1U,pc-start+1U,0)) return 17;
                ++subtree_checks;
        }
        /* The shared token allocation is identical for both parsers.
         * Compare only their additional allocations while parsing:
         * V54 reserves an eight-word node array; V57 reserves input
         * payload + one header per possible node + length. */
        if(nb) {
                oldcap=2U*nb;
                if(oldcap>maxnodes) oldcap=maxnodes;
                delta=(int)(wb+oldcap+1U)-(int)(8U*oldcap);
                if(delta>0) { ++larger;if(delta>max_extra)max_extra=delta; }
                else if(delta<0) { ++smaller;if(-delta>max_saved)max_saved=-delta; }
                else ++equal;
        }
        /* Compare native payload consumption (not host sizeof). */
        oldwords=8U*ua+aa;
        for(i=0;i<ua;++i) {
                unsigned int j;
                for(j=0;j<ast[i].argc;++j)
                        oldwords+=dsh_record_words(ast[i].args[j]);
                if(ast[i].type==DSH_N_SIMPLE)
                        for(j=0;j<2U;++j)
                                if(ast[i].redir[j])
                                        oldwords+=dsh_record_words(ast[i].redir[j]);
        }
        ++parsed;old_total+=oldwords;new_total+=words;
        /* Every possible truncation with the size field adjusted. */
        for(i=1U;i<words;++i) {
                buffer[1]=i;
                if(!ir59_validate(buffer+1U,i,rb,0)) return 18;
        }
        buffer[1]=words;
        if(!ir59_validate(buffer+1U,words,0U,0) ||
            !ir59_validate(buffer+1U,words,words,0)) return 19;
        /* A too-small output must refuse without writing past extent. */
        buffer[words]=076543UL;
        b=ir57_parse(tb,nb,buffer+1U,words-1U,maxnodes,
            &rb,&ub,&ab,&extent,&db);
        if(b==DSH_OK || buffer[words]!=076543UL) return 8;
        return 0;
}

static int compare(const char *text,unsigned int cap,unsigned int maxnodes)
{
        unsigned int i,na,nb,wa,wb;
        int a,b;
        ++cases;
        dsh_line_clear(&line);
        for(i=0;text[i];++i) {
                if(i>=DSH_LINE_MAX_CHARS || text[i]<040 || text[i]>0137)
                        return 1;
                line.words[i/6U]|=(kword_t)(text[i]-040)<<(30U-6U*(i%6U));
        }
        line.len=i;
        a=dsh_lex_s6_line(&line,ta,cap,&na,0,pa,&wa);
        if(a!=DSH_OK) return 0;
        b=dsh_lex_s6_line(&line,tb,cap,&nb,0,pb,&wb);
        if(b!=a || na!=nb || wa!=wb) return 2;
        return compare_tokens(na,nb,wa,wb,maxnodes);
}

/* Mirror the source collector's separator insertion, with real lexer
 * output from each line. Seven long commands fit the existing global
 * 32-token/16-node limits, but exceed the one-line payload bound. */
static int multiline(void)
{
        unsigned int part,i,j,n,words,nt=0U,used=0U,extent;
        char text[135];
        int rc;
        for(part=0U;part<9U;++part) {
                if(part==0U) {
                        text[0]='B';text[1]='E';text[2]='G';
                        text[3]='I';text[4]='N';text[5]=0;
                } else if(part==8U) {
                        text[0]='E';text[1]='N';text[2]='D';text[3]=0;
                } else {
                        text[0]='E';text[1]='C';text[2]='H';text[3]='O';text[4]=' ';
                        for(i=5U;i<69U;++i) text[i]='A';
                        text[69]=' ';
                        for(i=70U;i<134U;++i) text[i]='B';
                        text[134]=0;
                }
                if(nt) {
                        ta[nt++]=pa+used;
                        pa[used++]=(kword_t)DSH_T_SEMI<<DSH_RECORD_TYPE_SHIFT;
                }
                dsh_line_clear(&line);
                for(i=0U;text[i];++i)
                        line.words[i/6U]|=(kword_t)(text[i]-040)<<(30U-6U*(i%6U));
                line.len=i;
                rc=dsh_lex_s6_line(&line,ta+nt,32U-nt,&n,0,pa+used,&words);
                if(rc!=DSH_OK) return 14;
                nt+=n;used+=words;
        }
        for(j=0;j<used;++j) pb[j]=pa[j];
        for(j=0;j<nt;++j) tb[j]=pb+(ta[j]-pa);
        ++cases;
        extent=used+17U;
#if !defined(__PDP10__) && !defined(__COMPILER_KCC__)
        printf("Multiline input: %u tokens, %u payload words; old reserve 128, new reserve %u\n",
            nt,used,extent);
#else
        (void)extent;
#endif
        rc=compare_tokens(nt,nt,used,used,16U);
        if(rc) return rc;
        if(nt!=31U || used<=128U) return 15;
        return 0;
}

static const char *const grammar[]={
    "", "TRUE","ECHO A B C","ECHO '' \"A B\" \\$X",
    "ECHO A < IN > OUT", "ECHO > A >> B C > D < X < Y",
    "ECHO $(ECHO X)", "TRUE; FALSE; TRUE",
    "TRUE AND FALSE OR TRUE", "NOT FALSE",
    "ECHO A ! CAT ! CAT","IF TRUE THEN ECHO YES FI",
    "IF FALSE THEN ECHO NO ELSE ECHO YES FI",
    "FOR X IN A B C DO ECHO $X DONE","FOR X IN DO TRUE DONE",
    "WHILE FALSE DO TRUE DONE","UNTIL TRUE DO FALSE DONE",
    "CASE A IN WHEN B DO FALSE WHEN A DO TRUE ESAC",
    "CASE A IN WHEN A B DO ECHO A ESAC",
    "DEF F DO IF TRUE THEN ECHO YES ELSE ECHO NO FI DONE",
    "BEGIN ECHO A; ECHO B END","BEGIN ECHO A END &",
    "BEGIN IF TRUE THEN ECHO \"$A\" > OUT FI END &",
    "TRUE &","( TRUE; FALSE )","ECHO A ! CAT ! CAT ! CAT ! CAT ! CAT ! CAT ! CAT",
    "ECHO A; ECHO B; ECHO C; ECHO D; ECHO E; ECHO F; ECHO G; TRUE",
    "ECHO ABCDEFGHIJKLMNOPQRSTUVWXYZABCDEFGHIJKLMNOPQRSTUVWXYZABCDEFGHIJKL",
    "IF THEN","ECHO >","ECHO $( )","ECHO $( ECHO 'A' )",
    "TRUE !","TRUE AND","BEGIN TRUE","CASE A IN ESAC",
    "TRUE & ; & FALSE","ECHO A''","ECHO $(A) $(B)",
    "CASE A IN WHEN B DO TRUE WHEN C DO FALSE WHEN A DO TRUE ESAC",
    0
};
#if !defined(__PDP10__) && !defined(__COMPILER_KCC__)
static uint32_t seed=UINT32_C(0x57d5a5);
static unsigned int next(unsigned int n)
{
        seed=seed*UINT32_C(1664525)+UINT32_C(1013904223);
        return (unsigned int)((seed>>8)%n);
}
#endif
int main(void)
{
        unsigned int i,j,k;
        int rc;
        rc=multiline();
        if(rc) return 9000+rc;
        for(i=0;grammar[i];++i) {
#if defined(__PDP10__) || defined(__COMPILER_KCC__)
                j=32U;k=16U;
                rc=compare(grammar[i],j,k);
                if(rc) return 100U*i+rc;
#else
                for(j=0;j<=32U;++j)
                        for(k=0;k<=16U;++k)
                                if((rc=compare(grammar[i],j,k))) {
                                        printf("FAIL %u/%u/%u rc=%d %s\n",i,j,k,rc,grammar[i]);
                                        return 1;
                                }
#endif
        }
#if !defined(__PDP10__) && !defined(__COMPILER_KCC__)
        {
                static const char alphabet[]="A ;&!<>()$'\"\\#";
                static const char *const parts[]={"ECHO","A","TRUE","IF","THEN","ELSE",
                    "FI","WHILE","UNTIL","DO","DONE","FOR","IN","DEF","CASE","WHEN",
                    "ESAC","BEGIN","END","AND","OR","NOT",";","&","!","<",">",">>",
                    "(",")","$( ECHO X )","'IF'","\"A B\"","''","$A","\\$A","# END"};
                char input[181];unsigned int n,m,v,p,l;
                for(n=0U,m=1U;n<=4U;++n,m*=sizeof(alphabet)-1U)
                        for(i=0U;i<m;++i) {
                                v=i;
                                for(j=0U;j<n;++j) {
                                        input[j]=alphabet[v%(sizeof(alphabet)-1U)];
                                        v/=sizeof(alphabet)-1U;
                                }
                                input[n]=0;
                                if(compare(input,32U,16U) || compare(input,i%4U,i%3U)) {
                                        printf("FAIL short %s\n",input);return 2;
                                }
                        }
                for(i=0U;i<30000U;++i) {
                        n=next(181U);
                        for(j=0U;j<n;++j) input[j]=(char)(040+next(64U));
                        input[n]=0;
                        if(compare(input,next(33U),next(17U))) {
                                printf("FAIL random %s\n",input);return 3;
                        }
                        n=0U;m=next(33U);
                        for(j=0U;j<m;++j) {
                                p=next(sizeof(parts)/sizeof(parts[0]));l=strlen(parts[p]);
                                if(n+l+1U>180U) break;
                                if(n)input[n++]=' ';
                                memcpy(input+n,parts[p],l);n+=l;
                        }
                        input[n]=0;
                        if(compare(input,32U,16U)) {
                                printf("FAIL words %s\n",input);return 4;
                        }
                }
        }
        printf("PASS %lu cases, %lu parsed, payload %lu -> %lu words\n",
            cases,parsed,old_total,new_total);
        printf("PASS %lu independently relocated subtrees; input unchanged\n",subtree_checks);
        printf("Parse reserve: smaller %lu, equal %lu, larger %lu; max saved %d, max extra %d words\n",
            smaller,equal,larger,max_saved,max_extra);
#endif
        return 0;
}
