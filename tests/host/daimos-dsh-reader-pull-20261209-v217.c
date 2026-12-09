/* Compare direct postfix emission with an independent lowering of
 * V54 parser output. Check the compact dispatcher contract (null diagnostics), every record,
 * subtree relocation, bounded writes and malformed header refusal. */
#include "dsh_exec.c"
int dsh_lex_index_oracle_v198(const struct dsh_line *,dsh_record *,unsigned int,unsigned int *,int *,kword_t *,unsigned int *);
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
static dsh_record ta[32],tb[32];
static kword_t pa[PAYLOAD],pb[PAYLOAD];
static struct dsh_node ast[DSH_PARSE_MAX_NODES];
static kword_t buffer[PF62_MAX_WORDS+2U], moved[PF62_MAX_WORDS+2U];
static unsigned long cases,parsed,old_total,new_total,subtree_checks,negatives;
static kword_t direct[PF62_MAX_WORDS+2U];
static kword_t scratch[PF63_SCRATCH_WORDS+2U], flat[PAYLOAD];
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

/* Private reader ABI from V217. Only the reader and heap are mocked.
 * The parser itself is compiled from the actual private tree. */
struct dsh_pull_v217 {
        struct dsh_state *st;
        struct dsh_script *script;
        struct u_text_reader *reader;
        const struct dsh_line *line;
        int mode,read_rc;
};
int dsh_parse_reader_v217(struct dsh_pull_v217 *,unsigned int,
    unsigned int *,unsigned int *);
static kword_t raw_v216[32U*31U];
static unsigned int raw_used_v216;
static void save_raw_v216(const struct dsh_line *line)
{
        unsigned int i,n=(line->len+5U)/6U;
        raw_v216[raw_used_v216++]=line->len;
        for(i=0;i<n;++i) raw_v216[raw_used_v216++]=line->words[i];
}
static struct dsh_line reader_line;
static unsigned int raw_pos_v217,heap_mode_v217;
static unsigned int heap_live_v217,heap_peak_v217;
static unsigned int heap_allocs_v217,heap_grows_v217;
int dsh_lex_next_v216(const struct dsh_line *,unsigned int *,kword_t *);
static void account_line_v217(struct dsh_script *script)
{
        kword_t token[PF63_RECORD_WORDS];
        unsigned int pos=0,nt=0,words=0;
        int n;
        while((n=dsh_lex_next_v216(&reader_line,&pos,token))>0) {
                ++nt;
                words+=(unsigned int)n;
        }
        if(n<0) abort();
        if(nt && script->ntokens) {++script->ntokens;++script->words;}
        script->ntokens+=nt;
        script->words+=words;
}


static void next_line_v217(void)
{
        unsigned int i,n;
        reader_line.len=(unsigned int)raw_v216[raw_pos_v217++];
        n=(reader_line.len+5U)/6U;
        for(i=0;i<n;++i) reader_line.words[i]=raw_v216[raw_pos_v217++];
}

int dsh_pull_line_v217(struct dsh_pull_v217 *in)
{
        if(raw_pos_v217>=raw_used_v216) return DSH_E_SYNTAX;
        next_line_v217();
        account_line_v217(in->script);
        in->script->depth=raw_pos_v217<raw_used_v216;
        in->line=&reader_line;
        return 1;
}

/* Mock the existing heap API. Mode zero always relocates; mode one
 * allows in-place growth. Count logical live extents, not host malloc. */
kword_t *dsh_heap_alloc(unsigned int n)
{
        kword_t *p=calloc(PF62_MAX_WORDS+2U,sizeof(kword_t));
        ++heap_allocs_v217;
        if(!p) return 0;
        p[0]=n;
        p[n+1U]=076543UL;
        heap_live_v217+=n+1U;
        if(heap_live_v217>heap_peak_v217) heap_peak_v217=heap_live_v217;
        return p+1U;
}
void dsh_heap_free(kword_t *p)
{
        if(p) {
                unsigned int n=(unsigned int)p[-1];
                if(p[n]!=076543UL) abort();
                heap_live_v217-=n+1U;
                free(p-1U);
        }
}
int dsh_heap_grow(kword_t *p,unsigned int n)
{
        unsigned int old;
        ++heap_grows_v217;
        if(!p || !heap_mode_v217) return 0;
        old=(unsigned int)p[-1];
        if(p[old]!=076543UL) abort();
        if(n<=old) return 1;
        heap_live_v217+=n-old;
        if(heap_live_v217>heap_peak_v217) heap_peak_v217=heap_live_v217;
        p[old]=0;
        p[-1]=n;
        p[n]=076543UL;
        return 1;
}

static int compare_tokens(unsigned int na,unsigned int nb,
    unsigned int wa,unsigned int wb,unsigned int maxnodes)
{
        unsigned int ra,ua,aa,i,j,words,len,oldwords,rb,ub,ab,wb2,cap;
        struct dsh_parse_diag da;
        const kword_t *root,*p;
        kword_t h;
        int n,a,b,c;
        if(na!=nb || wa!=wb)return 2;
        a=dsh_parse_tokens_diag(ta,na,ast,maxnodes,ta,&ra,&ua,&aa,&da);
        cap=wb+maxnodes;
        if(!cap)cap=1U;
        if(cap>PF62_MAX_WORDS)cap=PF62_MAX_WORDS;
        direct[0]=012345UL;direct[cap+1U]=076543UL;
        scratch[0]=012345UL;scratch[PF63_SCRATCH_WORDS+1U]=076543UL;
        for(i=0;i<wb;++i)direct[1U+maxnodes+i]=pb[i];
        b=dsh_parse_postfix_v197(direct+1U+maxnodes,nb,direct+1U,cap,maxnodes,
            &rb,&ub,&ab,&wb2,0,scratch+1U);
        if(scratch[0]!=012345UL || scratch[PF63_SCRATCH_WORDS+1U]!=076543UL)return 19;
        if(a!=b || direct[0]!=012345UL ||
            direct[cap+1U]!=076543UL)return 14;
        c=dsh_parse_postfix_v197(pb,nb,moved+1U,cap,maxnodes,&i,&j,&len,&oldwords,0,scratch+1U);
        if(c!=b)return 20;
        if(nb) {
                unsigned int r,u,k,m;
                for(m=0;m<2U;++m) {
                        struct dsh_script script=DSH_SCRIPT_INIT;
                        struct dsh_pull_v217 in;
                        raw_pos_v217=0;
                        next_line_v217();
                        account_line_v217(&script);
                        script.depth=raw_pos_v217<raw_used_v216;
                        in.st=0;in.reader=0;in.script=&script;
                        in.line=&reader_line;in.mode=script.depth?0:2;
                        in.read_rc=0;
                        heap_mode_v217=m;
                        heap_live_v217=heap_peak_v217=0;
                        heap_allocs_v217=heap_grows_v217=0;
                        c=dsh_parse_reader_v217(&in,maxnodes,&r,&u);
                        if(c!=b) {dsh_heap_free(script.tokens);return 26;}
                        if(c==DSH_OK) {
                                if(r!=rb || u!=ub) return 27;
                                for(k=0;k<=r;++k)
                                        if(script.tokens[k]!=direct[k+1U]) return 28;
                        }
                        if(nb==31U && wb==194U && raw_used_v216==172U)
                                printf("V217 multiline mode %u: peak %u live heap words, alloc %u, grow %u\n",
                                    m,heap_peak_v217,heap_allocs_v217,heap_grows_v217);
                        dsh_heap_free(script.tokens);
                        if(heap_live_v217) return 29;
                }
        }

        if(a!=DSH_OK)return 0;
        if(i!=rb || j!=ub || len!=ab || oldwords!=wb2)return 21;
        for(i=0;i<wb2;++i)if(moved[i+1U]!=direct[i+1U])return 22;
        saved_total+=nb+wb;
        if(ua!=ub || aa!=ab || rb+1U!=wb2)return 15;
        buffer[0]=012345UL;
        buffer[PF62_MAX_WORDS+1U]=076543UL;
        n=pf62_encode(ast,ua,ra,buffer+1U,PF62_MAX_WORDS);
        if(n<1 || buffer[0]!=012345UL ||
            buffer[PF62_MAX_WORDS+1U]!=076543UL)return 3;
        words=(unsigned int)n;root=buffer+words;
        if(words!=wb2)return 16;
        for(i=0;i<words;++i)if(buffer[i+1U]!=direct[i+1U])return 17;
        direct[words]=076543UL;
        if(dsh_parse_postfix_v197(pb,nb,direct+1U,words-1U,maxnodes,
            &rb,&ub,&ab,&wb2,0,scratch+1U)==DSH_OK || direct[words]!=076543UL)return 18;
        if(pf62_validate(buffer+1U,words))return 4;
        seen=0U;
        if(!same_tree(root,ra,ua) || seen!=((1U<<ua)-1U))return 5;
        for(i=0;i<ua;++i) {
                seen=0U;
                if(!same_tree(root,ra,ua))return 6;
                p=PF62_START(starts[i]);len=PF62_SPAN(*starts[i]);
                for(j=0;j<len;++j)moved[j+1U]=p[j];
                if(ast[i].type!=DSH_N_CASE_ARM &&
                    pf62_validate(moved+1U,len))return 7;
                seen=0U;
                if(!same_tree(moved+len,i,ua))return 8;
                ++subtree_checks;
        }
        for(i=0;i<words;++i) {
                /* Keep the original root. A shorter independent prefix
                 * can be a valid tree; framing must detect a short read. */
                if(!pf62_validate(buffer+1U+words-i,i))return 9;
                ++negatives;
        }
        h=buffer[words];
        buffer[words]=h^ (1UL<<15U);
        if(!pf62_validate(buffer+1U,words))return 10;
        buffer[words]=h^ (1UL<<5U);
        if(!pf62_validate(buffer+1U,words))return 11;
        buffer[words]=h|(1UL<<35U);
        if(!pf62_validate(buffer+1U,words))return 12;
        buffer[words]=h;
        negatives+=3U;
        oldwords=words+7U*ua+aa;
        ++parsed;old_total+=oldwords;new_total+=words;
        buffer[words]=076543UL;
        if(pf62_encode(ast,ua,ra,buffer+1U,words-1U)>=0 ||
            buffer[words]!=076543UL)return 13;
        return 0;
}

static int compare(const char *text,unsigned int cap,unsigned int maxnodes)
{
        unsigned int i,na,nb,wa,wb;
        int a,b,x,y;
        ++cases;
        dsh_line_clear(&line);
        for(i=0;text[i];++i) {
                if(i>=DSH_LINE_MAX_CHARS || text[i]<040 || text[i]>0137)
                        return 1;
                line.words[i/6U]|=(kword_t)(text[i]-040)<<(30U-6U*(i%6U));
        }
        line.len=i;
        raw_used_v216=0;save_raw_v216(&line);
        a=dsh_lex_index_oracle_v198(&line,ta,cap,&na,&x,pa,&wa);
        b=dsh_lex_flat_v198(&line,cap,&nb,&y,flat,&wb);
        if(a!=b || na!=nb || wa!=wb || x!=y)return 23;
        for(i=0;i<wa;++i)if(pa[i]!=flat[i])return 24;
        b=dsh_lex_flat_v198(&line,cap,&nb,&y,0,&wb);
        if(b!=a || na!=nb || wa!=wb || x!=y)return 25;
        if(a!=DSH_OK)return 0;
        for(i=0;i<wa;++i)pb[i]=flat[i];
        for(i=0;i<na;++i)tb[i]=pb+(ta[i]-pa);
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
        raw_used_v216=0;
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
                line.len=i;save_raw_v216(&line);
                rc=dsh_lex_index_oracle_v198(&line,ta+nt,32U-nt,&n,0,pa+used,&words);
                if(rc!=DSH_OK) return 14;
                nt+=n;used+=words;
        }
        for(j=0;j<used;++j) pb[j]=pa[j];
        for(j=0;j<nt;++j) tb[j]=pb+(ta[j]-pa);
        ++cases;
        extent=used+16U;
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
    "ECHO A < IN > OUT", "ECHO A < IN > OUT 2>&1", "ECHO A 2>> LOG 1>&2 > OUT", "ECHO A < IN > OUT 2> ERR > EXTRA", "ECHO > A >> B C > D < X < Y",
    "ECHO > AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC",
    "ECHO < AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA > BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC",
    "ECHO > A < B $(ECHO X) C >> D < E",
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
        printf("PASS %lu cases, %lu parsed, payload %lu -> %lu words\n",
            cases,parsed,old_total,new_total);
        printf("PASS %lu relocated subtrees, %lu negative checks, eliminated token payload/index aggregate %lu\n",subtree_checks,negatives,saved_total);
#endif
        return 0;
}
