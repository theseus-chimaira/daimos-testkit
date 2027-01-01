/* Compare direct postfix emission with an independent lowering of
 * V54 parser output. Check the compact dispatcher contract (null diagnostics), every record,
 * subtree relocation, bounded writes and malformed header refusal. */
/* Use the production validator, with the original fixture reader. */
#define dsh_pull_line dsh_production_pull_line
#include "dsh_exec.c"
#undef dsh_pull_line
int dsh_lex_index_reference(const struct dsh_line *,dsh_record *,unsigned int,unsigned int *,int *,kword_t *,unsigned int *);
int pf62_encode(const struct dsh_node *,unsigned int,unsigned int,kword_t *,unsigned int);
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
static dsh_record ta[32];
static kword_t pa[PAYLOAD];
static struct dsh_node ast[DSH_PARSE_MAX_NODES];
static kword_t buffer[PF62_MAX_WORDS+2U], moved[PF62_MAX_WORDS+2U];
static unsigned long cases,parsed,old_total,new_total,subtree_checks,negatives;
static kword_t flat[PAYLOAD];
static unsigned long empty_cases,capacity_cases,precedence_cases;
static unsigned long empty_nodes,parser_inputs,parser_refusals;
static unsigned long precedence_char,precedence_arg;
static unsigned long saved_total;
static unsigned int seen;
static const kword_t *starts[DSH_PARSE_MAX_NODES];

static int same_tree(const kword_t *root,unsigned int node,unsigned int used)
{
        const struct dsh_node *n;
        const kword_t *p,*r,*child;
        unsigned int i,j,count,old_seen;
        kword_t h;
        if(!root || node>=used || (seen&(1U<<node))) return 0;
        old_seen=seen;
        seen|=1U<<node;
        starts[node]=root;
        n=ast+node;h=*root;p=PF62_START(root);
        if(PF62_TYPE(h)!=(unsigned int)n->type ||
            PF62_ARGC(h)!=n->argc) return 0;
        for(i=0;i<n->argc;++i) {
                r=n->args[i];
                for(j=0;j<dsh_record_words(r);++j) if(*p++!=r[j])return 0;
        }
        if(n->type==DSH_N_SIMPLE) {
                if(PF62_SIMPLE_FLAGS(h)!=n->child[DSH_NODE_FLAGS])return 0;
                for(i=0;i<DSH_REDIR_MAX;++i) if(n->redir[i]) {
                        r=n->redir[i];
                        for(j=0;j<dsh_record_words(r);++j)if(*p++!=r[j])return 0;
                }
                if(p!=root)return 0;
        } else {
                for(i=0;i<3U;++i) {
                        child=pf62_child(root,i);
                        if(n->child[i]==DSH_NONE || (i==2U && n->type!=DSH_N_IF)) {
                                if(child)return 0;
                        } else {
                                if(!child || PF62_START(child)!=p ||
                                    !same_tree(child,n->child[i],used))return 0;
                                p=child+1U;
                        }
                }
                if(p!=root)return 0;
        }
        count=0U;old_seen^=seen;
        while(old_seen){count+=old_seen&1U;old_seen>>=1U;}
        return PF62_COUNT(h)==count;
}

static kword_t raw_lines[32U*31U];
static unsigned int raw_used;
static void save_raw_lines(const struct dsh_line *line)
{
        unsigned int i,n=(line->len+5U)/6U;
        raw_lines[raw_used++]=line->len;
        for(i=0;i<n;++i) raw_lines[raw_used++]=line->words[i];
}
static struct dsh_line reader_line;
static unsigned int raw_pos,heap_mode;
static unsigned int heap_live,heap_peak;
static unsigned int heap_allocs,heap_grows;
int dsh_lex_next(const struct dsh_line *,unsigned int *,kword_t *);
static void next_line(void)
{
        unsigned int i,n;
        reader_line.len=(unsigned int)raw_lines[raw_pos++];
        n=(reader_line.len+5U)/6U;
        for(i=0;i<n;++i) reader_line.words[i]=raw_lines[raw_pos++];
}

int dsh_pull_line(struct dsh_pull *in)
{
        if(raw_pos>=raw_used) return DSH_E_SYNTAX;
        next_line();
        in->line=&reader_line;
        return 1;
}

/* Mock the existing heap API. Mode zero always relocates; mode one
 * allows in-place growth. Count logical live extents, not host malloc. */
kword_t *dsh_heap_alloc(unsigned int n)
{
        kword_t *p=calloc(PF62_MAX_WORDS+2U,sizeof(kword_t));
        ++heap_allocs;
        if(!p) return 0;
        p[0]=n;
        p[n+1U]=076543UL;
        heap_live+=n+1U;
        if(heap_live>heap_peak) heap_peak=heap_live;
        return p+1U;
}
void dsh_heap_free(kword_t *p)
{
        if(p) {
                unsigned int n=(unsigned int)p[-1];
                if(p[n]!=076543UL) abort();
                heap_live-=n+1U;
                free(p-1U);
        }
}
int dsh_heap_grow(kword_t *p,unsigned int n)
{
        unsigned int old;
        ++heap_grows;
        if(!p || !heap_mode) return 0;
        old=(unsigned int)p[-1];
        if(p[old]!=076543UL) abort();
        if(n<=old) return 1;
        heap_live+=n-old;
        if(heap_live>heap_peak) heap_peak=heap_live;
        p[old]=0;
        p[-1]=n;
        p[n]=076543UL;
        return 1;
}

/* Compare directly against the independent AST lowering. The obsolete
 * intermediate flat parser is no longer linked. */
static int compare_tokens(unsigned int nt,unsigned int payload,unsigned int maxnodes)
{
        unsigned int ra=0,ua=0,aa=0,i,j,words=0,len,r,u,k,m;
        struct dsh_parse_diag da;
        const kword_t *root,*p;
        kword_t h;
        int n,a,c;
        ++parser_inputs;
        a=dsh_parse_tokens_diag(ta,nt,ast,maxnodes,ta,&ra,&ua,&aa,&da);
        if(!nt && a!=(maxnodes?DSH_OK:DSH_E_OVERFLOW))return 30;
        if(!nt && a==DSH_OK)++empty_nodes;
        buffer[0]=012345UL;
        buffer[PF62_MAX_WORDS+1U]=076543UL;
        if(a==DSH_OK && nt) {
                n=pf62_encode(ast,ua,ra,buffer+1U,PF62_MAX_WORDS);
                if(n<1 || buffer[0]!=012345UL ||
                    buffer[PF62_MAX_WORDS+1U]!=076543UL)return 3;
                words=(unsigned int)n;
        }
        for(m=0;m<2U;++m) {
                struct dsh_script script=DSH_SCRIPT_INIT;
                struct dsh_pull in;
                raw_pos=0;
                next_line();
                in.st=0;in.fd=0;in.script=&script;
                in.line=&reader_line;in.mode=raw_pos<raw_used?0:2;
                in.read_rc=0;
                heap_mode=m;
                heap_live=heap_peak=0;
                heap_allocs=heap_grows=0;
                r=u=0;
                c=dsh_parse_reader(&in,maxnodes,&r,&u);
                if((nt && c!=a) || (!nt && (c || u || script.tokens || heap_allocs))) {
                        fprintf(stderr,"parser status old=%d current=%d nodes=%u tokens=%u mode=%u\n",a,c,maxnodes,nt,m);
                        dsh_heap_free(script.tokens);return 26;
                }
                if(c==DSH_OK && nt) {
                        if(r+1U!=words || u!=ua || !script.tokens) {
                                dsh_heap_free(script.tokens);return 27;
                        }
                        for(k=0;k<=r;++k)
                                if(script.tokens[k]!=buffer[k+1U]) {
                                        fprintf(stderr,"postfix word %u old=%lo current=%lo\n",k,
                                            (unsigned long)buffer[k+1U],(unsigned long)script.tokens[k]);
                                        dsh_heap_free(script.tokens);return 28;
                                }
                }
                if(nt==31U && payload==194U && raw_used==172U)
                        printf("Multiline mode %u: peak %u live heap words, alloc %u, grow %u\n",
                            m,heap_peak,heap_allocs,heap_grows);
                dsh_heap_free(script.tokens);
                if(heap_live) return 29;
        }
        if(!nt) {++empty_cases;return 0;}
        if(a!=DSH_OK) {++parser_refusals;return 0;}
        saved_total+=nt+payload;
        root=buffer+words;
        if(pf62_validate(buffer+1U,words))return 4;
        seen=0U;
        if(!same_tree(root,ra,ua) || seen!=((1U<<ua)-1U))return 5;
        for(i=0;i<ua;++i) {
                seen=0U;
                if(!same_tree(root,ra,ua))return 6;
                /* A wrong count in any nested header must invalidate the
                 * complete body, even when its span and type are intact. */
                j=(unsigned int)(starts[i]-buffer);
                h=buffer[j];
                buffer[j]=h^(1UL<<15U);
                if(!pf62_validate(buffer+1U,words))return 30;
                buffer[j]=h;
                ++negatives;
                p=PF62_START(starts[i]);len=PF62_SPAN(*starts[i]);
                for(j=0;j<len;++j)moved[j+1U]=p[j];
                if(ast[i].type!=DSH_N_CASE_ARM &&
                    pf62_validate(moved+1U,len))return 7;
                seen=0U;
                if(!same_tree(moved+len,i,ua))return 8;
                ++subtree_checks;
        }
        for(i=0;i<words;++i) {
                if(!pf62_validate(buffer+1U+words-i,i))return 9;
                ++negatives;
        }
        h=buffer[words];
        buffer[words]=h^(1UL<<15U);
        if(!pf62_validate(buffer+1U,words))return 10;
        buffer[words]=h^(1UL<<5U);
        if(!pf62_validate(buffer+1U,words))return 11;
        buffer[words]=h|(1UL<<35U);
        if(!pf62_validate(buffer+1U,words))return 12;
        buffer[words]=h;
        negatives+=3U;
        ++parsed;old_total+=words+7U*ua+aa;new_total+=words;
        buffer[words]=076543UL;
        if(pf62_encode(ast,ua,ra,buffer+1U,words-1U)>=0 ||
            buffer[words]!=076543UL)return 13;
        return 0;
}

static int compare(const char *text,unsigned int cap,unsigned int maxnodes)
{
        unsigned int i,na,nb=0,wa,wb=0,pos=0;
        int a,b;
        kword_t rec[PF63_RECORD_WORDS];
        ++cases;
        dsh_line_clear(&line);
        for(i=0;text[i];++i) {
                if(i>=DSH_LINE_MAX_CHARS || text[i]<040 || text[i]>0137)
                        return 1;
                line.words[i/6U]|=(kword_t)(text[i]-040)<<(30U-6U*(i%6U));
        }
        line.len=i;
        raw_used=0;save_raw_lines(&line);
        a=dsh_lex_index_reference(&line,ta,cap,&na,0,pa,&wa);
        /* The production pull lexer does not accept a token capacity or
         * publish a historical error offset. Apply the old artificial
         * cap outside it, and compare every admitted packed record. */
        while((b=dsh_lex_next(&line,&pos,rec))>0) {
                if(nb==cap) {b=DSH_E_OVERFLOW;break;}
                if(wb+(unsigned int)b>PAYLOAD)return 23;
                for(i=0;i<(unsigned int)b;++i)flat[wb++]=rec[i];
                ++nb;
        }
        if(nb!=na || wb!=wa)return 23;
        for(i=0;i<wa;++i)if(pa[i]!=flat[i])return 24;
        if(a!=b) {
                /* The legacy capped word lexer refuses capacity before
                 * examining the next word. The pull lexer reports its
                 * lexical error first; record that distinct precedence. */
                if(a==DSH_E_OVERFLOW && nb==cap &&
                    (b==DSH_E_CHAR || b==DSH_E_ARG)) {
                        ++precedence_cases;
                        if(b==DSH_E_CHAR)++precedence_char;
                        else ++precedence_arg;
                }
                else {
                        fprintf(stderr,"lexer status old=%d current=%d cap=%u\n",a,b,cap);
                        return 25;
                }
        }
        if(a!=DSH_OK) {
                if(a==DSH_E_OVERFLOW)++capacity_cases;
                return 0;
        }
        return compare_tokens(na,wa,maxnodes);
}

/* Mirror the source collector's separator insertion, with real lexer
 * output from each line. Seven long commands fit the existing global
 * 32-token/16-node limits, but exceed the one-line payload bound. */
static int multiline(void)
{
        unsigned int part,i,n,words,nt=0U,used=0U,extent;
        char text[135];
        int rc;
        raw_used=0;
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
                line.len=i;save_raw_lines(&line);
                rc=dsh_lex_index_reference(&line,ta+nt,32U-nt,&n,0,pa+used,&words);
                if(rc!=DSH_OK) return 14;
                nt+=n;used+=words;
        }
        ++cases;
        extent=used+16U;
#if !defined(__PDP10__) && !defined(__COMPILER_KCC__)
        printf("Multiline input: %u tokens, %u payload words; old reserve 128, new reserve %u\n",
            nt,used,extent);
#else
        (void)extent;
#endif
        rc=compare_tokens(nt,used,16U);
        if(rc) return rc;
        if(nt!=31U || used<=128U) return 15;
        return 0;
}

static const char *const grammar[]={
    "", "TRUE","ECHO A B C","ECHO '' \"A B\" \\$X",
    "ECHO A < IN > OUT", "ECHO A < IN > OUT 2>&1", "ECHO A 2>> LOG 1>&2 > OUT", "ECHO A < IN > OUT 2> ERR > EXTRA", "ECHO > A >> B C > D < X < Y",
    "ECHO > AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC",
    "ECHO < AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA > BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC",
    "ECHO > A < B $(ECHO X) C >> D < E",
    "ECHO $(ECHO X)", "TRUE; FALSE; TRUE",
    "TRUE AND FALSE OR TRUE", "NOT FALSE",
    "ECHO A ! CAT ! CAT","IF TRUE THEN ECHO YES FI",
    "ECHO [!X] ! CAT", "ECHO [! [!AB]", "ECHO '['! CAT",
    "CASE AB IN WHEN [A-Z][!X-Z] DO TRUE ESAC",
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
/* Exercise the validator independently of the parser's admission: locally
 * well-formed subtrees must still obey the aggregate node/record limits. */
static kword_t test_header(unsigned int type,unsigned int span,
    unsigned int nodes,unsigned int argc)
{
        return (kword_t)type | ((kword_t)span<<5U) |
            ((kword_t)nodes<<15U) | ((kword_t)argc<<20U);
}

static int validator_limits(void)
{
        kword_t body[DSH_SCRIPT_MAX_TOKENS+DSH_PARSE_MAX_NODES+4U];
        unsigned int i,n,left,right,cases=0;
        /* Both children are individually within the argument limit. */
        for(right=16U;right<=17U;++right) {
                for(i=0U;i<16U;++i)
                        body[i]=(kword_t)DSH_T_WORD<<DSH_RECORD_TYPE_SHIFT;
                body[i++]=test_header(DSH_N_SIMPLE,17U,1U,16U);
                left=i-1U;
                for(n=0U;n<right;++n)
                        body[i++]=(kword_t)DSH_T_WORD<<DSH_RECORD_TYPE_SHIFT;
                body[i++]=test_header(DSH_N_SIMPLE,right+1U,1U,right);
                body[i]=test_header(DSH_N_LIST,i+1U,3U,0U);
                if((pf62_validate(body,i+1U)!=0)!=(right>16U)) return 1;
                ++cases;
                if(right==16U) {
                        /* The parent count still agrees with the sum of
                         * forged child counts; neither child is valid. */
                        body[left]+=1UL<<15U;
                        body[i-1U]-=1UL<<15U;
                        if(!pf62_validate(body,i+1U)) return 2;
                        ++cases;
                }
        }
        /* The complete 16-node unary chain is admitted; a 17th node is
         * refused even if the body fits the word limit. */
        body[0]=(kword_t)DSH_T_WORD<<DSH_RECORD_TYPE_SHIFT;
        body[1]=test_header(DSH_N_SIMPLE,2U,1U,1U);
        for(i=2U;i<=DSH_PARSE_MAX_NODES;++i)
                body[i]=test_header(DSH_N_NOT,i+1U,i,0U);
        if(pf62_validate(body,DSH_PARSE_MAX_NODES+1U)) return 3;
        ++cases;
        i=DSH_PARSE_MAX_NODES+1U;
        body[i]=test_header(DSH_N_NOT,i+1U,i,0U);
        if(!pf62_validate(body,i+1U)) return 4;
        ++cases;
        /* Forging only the outer count cannot hide the oversized chain. */
        body[i]-=1UL<<15U;
        if(!pf62_validate(body,i+1U)) return 5;
        ++cases;
        printf("PASS %u aggregate validator limit cases\n",cases);
        return 0;
}

int main(void)
{
        unsigned int i,j,k;
        int rc;
        rc=validator_limits();
        if(rc) return 9200+rc;
        rc=multiline();
        if(rc) return 9000+rc;
        /* The largest arm chain fitting the 32-token grammar limit:
         * seven arms plus CASE, 15 nodes. Exercise the new recursion. */
        rc=compare("CASE Z IN WHEN A DO FALSE WHEN B DO FALSE WHEN C DO FALSE WHEN D DO FALSE WHEN E DO FALSE WHEN F DO FALSE WHEN Z DO TRUE ESAC",32U,16U);
        if(rc)return 9100+rc;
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
        printf("Parser inputs %lu, nonempty parser refusals %lu, empty inputs %lu\n",
            parser_inputs,parser_refusals,empty_cases);
        printf("Legacy empty nodes %lu; capped lexical refusals %lu\n",
            empty_nodes,capacity_cases);
        printf("Legacy cap/error precedence differences %lu (character %lu, append %lu)\n",
            precedence_cases,precedence_char,precedence_arg);
        printf("PASS %lu input cases, %lu nonempty parsed, payload %lu -> %lu words\n",
            cases,parsed,old_total,new_total);
        printf("PASS %lu relocated subtrees, %lu negative checks, historical token payload/index aggregate %lu\n",subtree_checks,negatives,saved_total);
#endif
        return 0;
}
