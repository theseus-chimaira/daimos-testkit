/* Host-only ownership/failure-injection fixture for the actual generated
 * V63 script collector/executor functions. The allocator is a mock with
 * logical extents and guards, not a substitute for guest allocator tests.
 * Compare execution input to the indexed V62 parser's exact body.
 */
#include "daimos-dsh-flat-arena-20261207-v63.h"
#include "dsh_lex.h"
#include "dsh_heap.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define GUARD 012345670123UL
#define CHECK(e) do { if(!(e)) { fprintf(stderr,"FAIL line %d: %s\n",__LINE__,#e); exit(1); } } while(0)
struct block {
        kword_t data[PF62_MAX_WORDS+2U];
        unsigned int words,live;
};
static struct block blocks[3];
static unsigned int allocated,peak,grow_fail,alloc_fail,exec_calls;
static unsigned int expected_words,expected_nodes;
static kword_t expected[PF62_MAX_WORDS],payload[PF62_MAX_WORDS];
static dsh_record tokens[DSH_SCRIPT_MAX_TOKENS];
static struct dsh_state state;
static struct dsh_script *dsh_script_workspace;
static unsigned int dsh_nodes_active;
union dsh_transient_v43 dsh_transient_v43;
#define dsh_run_block (dsh_transient_v43.run)

static struct block *find(kword_t *p)
{
        unsigned int i;
        for(i=0;i<3U;++i)
                if(blocks[i].live && blocks[i].data+1U==p)
                        return blocks+i;
        CHECK(0);
        return 0;
}
static void guards(struct block *b)
{
        CHECK(b->data[0]==GUARD && b->data[b->words+1U]==GUARD);
}
static void extent(struct block *b,unsigned int n)
{
        CHECK(n && n<=PF62_MAX_WORDS);
        b->words=n;
        b->data[0]=b->data[n+1U]=GUARD;
}
kword_t *dsh_heap_alloc(unsigned int n)
{
        unsigned int i;
        if(alloc_fail)return 0;
        for(i=0;i<3U;++i)if(!blocks[i].live) {
                extent(blocks+i,n);
                blocks[i].live=1U;
                allocated+=n+2U;
                if(allocated>peak)peak=allocated;
                return blocks[i].data+1U;
        }
        CHECK(0);
        return 0;
}
int dsh_heap_grow(kword_t *p,unsigned int n)
{
        struct block *b;
        if(!p || grow_fail)return 0;
        b=find(p);guards(b);
        if(n>b->words) {
                allocated+=n-b->words;
                extent(b,n);
                if(allocated>peak)peak=allocated;
        }
        return 1;
}
void dsh_heap_trim(kword_t *p,unsigned int n)
{
        struct block *b=find(p);
        guards(b);
        CHECK(n && n<=b->words);
        allocated-=b->words-n;
        extent(b,n);
}
void dsh_heap_free(kword_t *p)
{
        struct block *b;
        if(!p)return;
        b=find(p);guards(b);
        allocated-=b->words+2U;
        b->live=0U;
}
static int dsh_exec_node(struct dsh_state *st,const kword_t *root)
{
        unsigned int i;
        const kword_t *body=PF62_START(root);
        CHECK(st==&state && dsh_nodes_active==expected_nodes);
        CHECK(dsh_script_workspace && dsh_script_workspace->tokens==0);
        CHECK(PF62_SPAN(*root)==expected_words);
        CHECK(!pf62_validate(body,expected_words));
        for(i=0;i<expected_words;++i)CHECK(body[i]==expected[i]);
        ++exec_calls;
        return 0;
}
#include "owner-functions-v63.inc"

static void line_set(const char *text)
{
        unsigned int i;
        dsh_line_clear(&dsh_input_line);
        for(i=0;text[i];++i) {
                CHECK(i<DSH_LINE_MAX_CHARS && text[i]>=040 && text[i]<=0137);
                dsh_input_line.words[i/6U]|=(kword_t)(text[i]-040)<<(30U-6U*(i%6U));
        }
        dsh_input_line.len=i;
}
static void prepare(const char *const *lines)
{
        unsigned int i,n=0,w=0,nn,ww,root,args;
        for(i=0;lines[i];++i) {
                if(n) {
                        tokens[n++]=payload+w;
                        payload[w++]=(kword_t)DSH_T_SEMI<<DSH_RECORD_TYPE_SHIFT;
                }
                line_set(lines[i]);
                CHECK(dsh_lex_s6_line(&dsh_input_line,tokens+n,
                    DSH_SCRIPT_MAX_TOKENS-n,&nn,0,payload+w,&ww)==DSH_OK);
                n+=nn;w+=ww;
        }
        CHECK(pf62_parse(tokens,n,expected,PF62_MAX_WORDS,16U,&root,
            &expected_nodes,&args,&expected_words,0)==DSH_OK);
        CHECK(root+1U==expected_words);
}
static void run(const char *const *lines,unsigned int fragmented)
{
        unsigned int i,more;
        int status;
        struct dsh_script script=DSH_SCRIPT_INIT;
        prepare(lines);
        peak=exec_calls=0U;grow_fail=fragmented;
        for(i=0;lines[i];++i) {
                line_set(lines[i]);
                CHECK(dsh_script_feed(&state,&script,&dsh_input_line,
                    &status,&more)==DSH_OK);
                CHECK(more==(lines[i+1U]!=0));
        }
        CHECK(!allocated && exec_calls==1U && !script.tokens);
        printf("PASS fragmented=%u, peak allocation words=%u, body=%u\n",
            fragmented,peak,expected_words);
}
int main(void)
{
        static const char *const single[]={
            "ECHO > AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC",0
        };
        static const char *const multi[]={
            "BEGIN","ECHO AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB",
            "ECHO AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB",
            "ECHO AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB",
            "ECHO AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB",
            "ECHO AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB",
            "ECHO AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB",
            "ECHO AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB","END",0
        };
        static const char *const redir[]={"ECHO > A < B $(ECHO X) C >> D < E",0};
        struct dsh_script script=DSH_SCRIPT_INIT;
        unsigned int more;
        int status;
        run(single,0U);run(single,1U);
        run(multi,0U);run(multi,1U);
        run(redir,0U);run(redir,1U);
        /* Failed separate output allocation retains lexer ownership.
         * The caller may retry or discard exactly once. */
        grow_fail=1U;
        line_set("ECHO OK");
        CHECK(dsh_script_append(&script,&dsh_input_line)==DSH_OK);
        alloc_fail=1U;
        CHECK(dsh_script_execute(&state,&script,&status)==DSH_E_OVERFLOW);
        CHECK(script.tokens && allocated);
        alloc_fail=0U;dsh_script_init(&script);
        CHECK(!allocated);
        /* Syntax errors after a destructive parse still free once. */
        grow_fail=0U;
        line_set("ECHO >");
        CHECK(dsh_script_feed(&state,&script,&dsh_input_line,&status,&more)==DSH_E_SYNTAX);
        CHECK(!allocated && !script.tokens);
        grow_fail=1U;
        line_set("ECHO >");
        CHECK(dsh_script_feed(&state,&script,&dsh_input_line,&status,&more)==DSH_E_SYNTAX);
        CHECK(!allocated && !script.tokens);
        puts("PASS ownership, refusal, cleanup");
        return 0;
}
