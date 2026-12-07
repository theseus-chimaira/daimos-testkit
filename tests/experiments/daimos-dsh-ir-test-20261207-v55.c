/* Exercise the V55 format with actual V54 lexer/parser output.
 * The independent comparator follows the source tree and verifies
 * each serialized record and link; the codec itself does not execute. */
#include "daimos-dsh-ir-20261207-v55.h"
#include "dsh_lex.h"
#if !defined(__PDP10__) && !defined(__COMPILER_KCC__)
#include <stdio.h>
#endif

kword_t __test_exit;
static struct dsh_line line;
static dsh_record tokens[DSH_SCRIPT_MAX_TOKENS];
static struct dsh_node nodes[DSH_PARSE_MAX_NODES];
static kword_t payload[DSH_SCRIPT_MAX_TOKENS*16U];
static kword_t wire[IR55_MAX_WORDS+2U];
static kword_t *const body=wire+1U;
static unsigned int old_total, new_total, cases, old_nodes, new_nodes;

static int
same_record(const kword_t *record, unsigned int *pos,
    unsigned int *old_words)
{
        unsigned int i,n=dsh_record_words(record);
        for(i=0U;i<n;++i)
                if(body[*pos+i]!=record[i])
                        return -1;
        *pos+=n;
        *old_words+=n;
        return 0;
}

static int
same_node(unsigned int index, unsigned int *pos,
    unsigned int *old_words, unsigned int *nnode)
{
        const struct dsh_node *n=&nodes[index];
        kword_t h=body[(*pos)++];
        unsigned int i,off,shift;
        ++*nnode;
        *old_words+=8U+n->argc;
        if(IR55_TYPE(h)!=(unsigned int)n->type ||
            (n->type!=DSH_N_IF && IR55_ARGC(h)!=n->argc))
                return -1;
        for(i=0U;i<n->argc;++i)
                if(same_record(n->args[i],pos,old_words))
                        return -1;
        if(n->type==DSH_N_SIMPLE) {
                if(IR55_FLAGS(h)!=n->child[DSH_NODE_FLAGS])
                        return -1;
                for(i=0U;i<2U;++i)
                        if(n->redir[i] && same_record(n->redir[i],pos,old_words))
                                return -1;
                return 0;
        }
        for(i=0U;i<(n->type==DSH_N_IF?3U:2U);++i) {
                shift=(n->type==DSH_N_IF?5U:10U)+10U*i;
                off=IR55_OFF(h,shift);
                if(n->child[i]==DSH_NONE) {
                        if(off) return -1;
                } else if(off!=*pos ||
                    same_node(n->child[i],pos,old_words,nnode))
                        return -1;
        }
        return 0;
}

static int
check_root(unsigned int used,unsigned int root)
{
        unsigned int pos,old_words,nnode,i;
        int n,got;
        kword_t h;
        n=ir55_encode(nodes,used,root,0,IR55_MAX_WORDS);
        if(n<2) return 3;
        wire[0]=012345UL; wire[n+1]=076543UL;
        got=ir55_encode(nodes,used,root,body,(unsigned int)n);
        if(got!=n || wire[0]!=012345UL || wire[n+1]!=076543UL ||
            ir55_validate(body,(unsigned int)n)) return 4;
        pos=1U; old_words=nnode=0U;
        if(same_node(root,&pos,&old_words,&nnode) || pos!=(unsigned int)n)
                return 5;
        /* Every truncation must fail, even with an adjusted length. */
        for(i=0U;i<(unsigned int)n;++i) {
                body[0]=i;
                if(ir55_validate(body,i)==0) return 6;
        }
        body[0]=(unsigned int)n;
        h=body[1]; body[1]=h|0400000000000UL;
        if(ir55_validate(body,(unsigned int)n)==0) return 7;
        body[1]=h;
        if(ir55_encode(nodes,used,root,0,(unsigned int)n-1U)>=0)
                return 8;
        if(nnode==0U || old_words<(unsigned int)n) return 9;
        ++cases; old_total+=old_words; new_total+=(unsigned int)n;
        old_nodes+=nnode; new_nodes+=nnode;
#if !defined(__PDP10__) && !defined(__COMPILER_KCC__)
        printf("body %u: nodes=%u old=%u compact=%u\n",cases,nnode,old_words,(unsigned int)n);
#endif
        return 0;
}

static int
check_line(const char *text)
{
        unsigned int i,nt,words,root,used,ac;
        int rc;
        dsh_line_clear(&line);
        for(i=0U;text[i];++i) {
                if(i>=DSH_LINE_MAX_CHARS || text[i]<040 || text[i]>0137)
                        return 1;
                line.words[i/6U]|=(kword_t)(text[i]-040)<<(30U-6U*(i%6U));
        }
        line.len=i;
        if(dsh_lex_s6_line(&line,tokens,DSH_SCRIPT_MAX_TOKENS,&nt,0,
            payload,&words) ||
            dsh_parse_tokens(tokens,nt,nodes,DSH_PARSE_MAX_NODES,tokens,
                &root,&used,&ac)) return 2;
        rc=check_root(used,root);
        if(rc) return rc;
        /* Also lower a function/group body, not the entire source arena. */
        if(nodes[root].type==DSH_N_DEF || nodes[root].type==DSH_N_GROUP)
                return check_root(used,nodes[root].child[DSH_CHILD_LEFT]);
        return 0;
}

int
main(void)
{
        static const char *const inputs[]={
                "", "TRUE", "ECHO A B C", "ECHO '' \"A B\" \\$X",
                "ECHO A < IN > OUT", "ECHO A >> OUT",
                "ECHO $(ECHO X)", "TRUE; FALSE; TRUE",
                "TRUE AND FALSE OR TRUE", "NOT FALSE",
                "ECHO A ! CAT ! CAT", "IF TRUE THEN ECHO YES FI",
                "IF FALSE THEN ECHO NO ELSE ECHO YES FI",
                "FOR X IN A B C DO ECHO $X DONE",
                "WHILE FALSE DO TRUE DONE", "UNTIL TRUE DO FALSE DONE",
                "CASE A IN WHEN B DO FALSE WHEN A DO TRUE ESAC",
                "CASE A IN WHEN A B DO ECHO A ESAC",
                "DEF F DO IF TRUE THEN ECHO YES ELSE ECHO NO FI DONE",
                "BEGIN ECHO A; ECHO B END", "BEGIN ECHO A END &",
                "BEGIN IF TRUE THEN ECHO \"$A\" > OUT FI END &",
                "TRUE &", "( TRUE; FALSE )",
                "ECHO A ! CAT ! CAT ! CAT ! CAT ! CAT ! CAT ! CAT",
                "ECHO A; ECHO B; ECHO C; ECHO D; ECHO E; ECHO F; ECHO G; TRUE",
                "ECHO ABCDEFGHIJKLMNOPQRSTUVWXYZABCDEFGHIJKLMNOPQRSTUVWXYZABCDEFGHIJKL",
                0
        };
        unsigned int i;
        int rc;
        for(i=0U;inputs[i];++i) {
                rc=check_line(inputs[i]);
                if(rc) {
#if !defined(__PDP10__) && !defined(__COMPILER_KCC__)
                        printf("FAIL input %u rc %d: %s\n",i,rc,inputs[i]);
#endif
                        return (int)(100U*i+(unsigned int)rc);
                }
        }
        /* Negative source and wire controls: cycle, invalid node type,
         * backwards or absent required link, malformed record and tail. */
        dsh_node_clear(&nodes[0],DSH_N_NOT);
        nodes[0].child[DSH_CHILD_LEFT]=0U;
        if(ir55_encode(nodes,1U,0U,body,IR55_MAX_WORDS)>=0) return 3001;
        body[0]=3; body[1]=DSH_N_NOT|(1UL<<10U); body[2]=DSH_N_EMPTY;
        if(!ir55_validate(body,3U)) return 3002;
        body[1]=DSH_N_NOT;
        if(!ir55_validate(body,3U)) return 3003;
        body[0]=2;body[1]=DSH_N_SUBST;
        if(!ir55_validate(body,2U)) return 3004;
        body[0]=3;body[1]=DSH_N_SIMPLE|(1UL<<5U);
        body[2]=65UL|((kword_t)DSH_T_WORD<<DSH_RECORD_TYPE_SHIFT);
        if(!ir55_validate(body,3U)) return 3005;
        body[2]=(kword_t)DSH_T_WORD<<DSH_RECORD_TYPE_SHIFT;
        if(ir55_validate(body,3U)) return 3006;
        body[2]|=020UL<<DSH_RECORD_MASK_SHIFT;
        if(!ir55_validate(body,3U)) return 3007;
        body[0]=3;body[1]=DSH_N_EMPTY;body[2]=DSH_N_EMPTY;
        if(!ir55_validate(body,3U)) return 3008;
#if !defined(__PDP10__) && !defined(__COMPILER_KCC__)
        printf("PASS %u bodies, %u nodes, %u old words -> %u compact words\n",
            cases,old_nodes,old_total,new_total);
#endif
        return 0;
}
