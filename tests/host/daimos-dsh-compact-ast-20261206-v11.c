/* Exercise the production collector and function-copy traversal with
 * allocation accounting. Native word sizes are measured by target build. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "dsh_exec.c"
#include "dsh-record-test-v27.h"

static unsigned int allocated, live, peak, permit_grow, refuse_alloc, grows;

kword_t *dsh_heap_alloc(unsigned int words)
{
        kword_t *p;
        if (refuse_alloc)
                return 0;
        /* Host fixture reserves backing capacity to model native BRK
         * growth without relocating. Accounting tracks requested words. */
        p = malloc((DSH_SCRIPT_MAX_TOKENS *
            (sizeof(struct dsh_token)/sizeof(kword_t)) + 1U) * sizeof(*p));
        if (p == 0)
                return 0;
        *p = words;
        allocated++;
        live += words;
        if (live > peak)
                peak = live;
        return p + 1;
}
int dsh_heap_grow(kword_t *p, unsigned int words)
{
        if (p == 0 || !permit_grow)
                return 0;
        if (words > p[-1]) {
                live += words - p[-1];
                p[-1] = words;
                if (live > peak) peak = live;
                ++grows;
        }
        return 1;
}
void dsh_heap_free(kword_t *p)
{
        if (p != 0) {
                live -= p[-1];
                free(p - 1);
        }
}

void dsh_heap_trim(kword_t *p,unsigned int words)
{
        if (p && words && words+2U<p[-1]) {
                live-=p[-1]-words;
                p[-1]=words;
        }
}

static int line_make(struct dsh_line *line, const char *s)
{
        unsigned int i;
        dsh_line_clear(line);
        for (i = 0U; s[i] != 0; ++i) {
                if (i >= DSH_LINE_MAX_CHARS || s[i] < 040 || s[i] > 0137)
                        return -1;
                line->words[i / 6U] |= (kword_t)(s[i] - 040) <<
                    (30U - 6U * (i % 6U));
        }
        line->len = i;
        return 0;
}

static int compare_lexer(const char *s, unsigned int cap)
{
        struct dsh_line line;
        dsh_record tokens[DSH_LEX_MAX_TOKENS];
        kword_t payload[DSH_LEX_MAX_TOKENS * 16U];
        unsigned int a, b, aw, bw;
        int x, y, ra, rb;
        if (line_make(&line, s) != 0)
                return 1;
        ra = dsh_lex_s6_line(&line, 0, cap, &a, &x, 0, &aw);
        rb = dsh_lex_s6_line(&line, tokens, cap, &b, &y, payload, &bw);
        return ra != rb || a != b || x != y || aw != bw;
}

int main(void)
{
        struct dsh_script script = DSH_SCRIPT_INIT;
        struct dsh_line line;
        struct dsh_node nodes[DSH_PARSE_MAX_NODES], copied[DSH_PARSE_MAX_NODES];
        dsh_record args[DSH_SCRIPT_MAX_TOKENS];
        kword_t body[DSH_SCRIPT_MAX_TOKENS * 17U];
        unsigned int n, count, root, used, needed, words, index, ac;
        char limit[2U * DSH_SCRIPT_MAX_TOKENS + 4U];
        int rc;
        static const char *const cases[] = {
                "", "  # COMMENT", "ECHO A#B", "'' \"\"", "A>>B", "A!B",
                "ECHO $(ECHO X)", "ECHO 'ABC", "ECHO X\\", "ECHO \\\"",
                "ECHO \"A\\$B\"", "< A B > C D >> E", 0
        };
        for (n = 0U; cases[n]; ++n)
                for (ac = 0U; ac <= DSH_LEX_MAX_TOKENS; ++ac)
                        if (compare_lexer(cases[n], ac)) return 1;
        for (n = 0; n < DSH_SCRIPT_MAX_TOKENS; ++n) {
                limit[2*n] = 'A'; limit[2*n+1] = ' ';
        }
        limit[2*n] = 0;
        if (compare_lexer(limit, DSH_SCRIPT_MAX_TOKENS) ||
            compare_lexer(limit, DSH_SCRIPT_MAX_TOKENS - 1U)) return 2;
        line_make(&line, "ECHO A");
        if (dsh_script_append(&script, &line) || script.ntokens != 2 ||
            live != 6U || allocated != 1U) return 3;
        dsh_script_init(&script);
        if (live) return 4;
        line_make(&line, "# COMMENT");
        if (dsh_script_append(&script, &line) || allocated != 1U) return 5;
        line_make(&line, "IF TRUE THEN");
        if (dsh_script_append(&script, &line) || script.ntokens != 3U) return 6;
        line_make(&line, "");
        if (dsh_script_append(&script, &line) || script.ntokens != 3U) return 7;
        line_make(&line, "ECHO 'BAD");
        if (dsh_script_append(&script, &line) == DSH_OK ||
            script.ntokens != 3U || !dsh_test_record_eq(script.tokens[0], "IF")) return 8;
        line_make(&line, "ECHO OK");
        if (dsh_script_append(&script, &line) || script.ntokens != 6U ||
            DSH_RECORD_TYPE(script.tokens[3]) != DSH_T_SEMI) return 9;
        line_make(&line, "FI");
        if (dsh_script_append(&script, &line) || script.ntokens != 8U ||
            live != 22U) return 10;
        if (dsh_parse_tokens(script.tokens, script.ntokens, nodes,
            DSH_PARSE_MAX_NODES, args, &root, &used, 0) != DSH_OK) return 11;
        dsh_script_init(&script);
        line_make(&line, limit);
        if (dsh_script_append(&script, &line) || script.ntokens != DSH_SCRIPT_MAX_TOKENS) return 12;
        line_make(&line, "A");
        if (dsh_script_append(&script, &line) != DSH_E_OVERFLOW ||
            script.ntokens != DSH_SCRIPT_MAX_TOKENS) return 13;
        dsh_script_init(&script);
        line_make(&line, "ECHO A < IN B > OUT C >> LAST");
        if (dsh_script_append(&script, &line)) return 14;
        count = script.ntokens;
        memset(args, 0x5a, sizeof(args));
        rc = dsh_parse_tokens(script.tokens, count, nodes, DSH_PARSE_MAX_NODES,
            args, &root, &used, 0);
        if (rc || used != 1 || nodes[root].argc != 4 ||
            !dsh_test_record_eq(nodes[root].args[2], "B") ||
            !dsh_test_record_eq(nodes[root].args[3], "C") ||
            !dsh_test_record_eq(nodes[root].redir[DSH_PATH_IN], "IN") ||
            !dsh_test_record_eq(nodes[root].redir[DSH_PATH_OUT], "LAST") ||
            (nodes[root].child[DSH_NODE_FLAGS] & 7U) != 7U) return 15;
        /* Parse in-place before trimming. Re-lex the original source,
         * because a parse may rewrite consumed substitution records. */
        dsh_script_init(&script);
        if (dsh_script_append(&script,&line) ||
            dsh_parse_tokens(script.tokens,script.ntokens,nodes,DSH_PARSE_MAX_NODES,
                script.tokens,&root,&used,&ac)) return 27;
        dsh_trim_records(script.tokens,script.ntokens,ac,nodes,used);
        if(live!=16U || ac!=4U ||
            !dsh_test_record_eq(nodes[root].args[2],"B") ||
            !dsh_test_record_eq(nodes[root].redir[1],"LAST")) return 28;
        needed = words = 0U;
        if (dsh_walk_function_node(0, 0, &needed, &words, nodes, root, 0) ||
            needed != 1U || words != 16U) return 16;
        index = ac = 0U;
        if (dsh_walk_function_node(copied, body, &index, &ac, nodes, root, &n) ||
            index != 1U || ac != 16U) return 17;
        memset(args, 0, sizeof(args));
        memset(nodes, 0, sizeof(nodes));
        dsh_script_init(&script);
        if (live || !dsh_test_record_eq(copied[n].redir[DSH_PATH_IN], "IN") ||
            !dsh_test_record_eq(copied[n].redir[DSH_PATH_OUT], "LAST") ||
            !dsh_test_record_eq(copied[n].args[3], "C")) return 18;
        /* IF must clone all three children in preorder. SIMPLE's
         * overlapping flags word must never be treated as a child. */
        line_make(&line, "IF TRUE THEN ECHO YES > OUT ELSE ECHO NO FI");
        if (dsh_script_append(&script,&line) ||
            dsh_parse_tokens(script.tokens,script.ntokens,nodes,
                DSH_PARSE_MAX_NODES,args,&root,&used,0)) return 38;
        needed=words=index=ac=0U;
        if (dsh_walk_function_node(0,0,&needed,&words,nodes,root,0) ||
            needed!=4U || dsh_walk_function_node(copied,body,&index,&ac,
                nodes,root,&n) || n!=0U || index!=needed || ac!=words)
                return 39;
        memset(nodes,0,sizeof(nodes));
        dsh_script_init(&script);
        if (live || copied[0].type!=DSH_N_IF ||
            copied[0].child[DSH_CHILD_LEFT]!=1U ||
            copied[0].child[DSH_CHILD_RIGHT]!=2U ||
            copied[0].child[DSH_CHILD_EXTRA]!=3U ||
            !dsh_test_record_eq(copied[1].args[0],"TRUE") ||
            !dsh_test_record_eq(copied[2].args[1],"YES") ||
            !dsh_test_record_eq(copied[2].redir[DSH_PATH_OUT],"OUT") ||
            (copied[2].child[DSH_NODE_FLAGS]&DSH_REDIR_OUT)==0U ||
            !dsh_test_record_eq(copied[3].args[1],"NO")) return 40;
        /* Same multiline source, both allocation strategies. */
        for (permit_grow = 0U; permit_grow <= 1U; ++permit_grow) {
                dsh_record *first;
                unsigned int old_allocated = allocated;
                peak = grows = 0U;
                line_make(&line, "IF TRUE THEN");
                if (dsh_script_append(&script, &line)) return 19;
                first = script.tokens;
                line_make(&line, "ECHO OK");
                if (!permit_grow) {
                        refuse_alloc = 1U;
                        if (dsh_script_append(&script, &line) != DSH_E_OVERFLOW ||
                            script.tokens != first || script.ntokens != 3U ||
                            !dsh_test_record_eq(first[0], "IF")) return 20;
                        refuse_alloc = 0U;
                }
                if (dsh_script_append(&script, &line)) return 21;
                line_make(&line, "FI");
                if (dsh_script_append(&script, &line) || script.ntokens != 8U ||
                    live != 22U) return 22;
                if (permit_grow) {
                        if (script.tokens != first || grows != 2U ||
                            allocated != old_allocated+1U || peak!=22U) return 23;
                } else if (allocated != old_allocated+3U || peak!=39U) return 24;
                if (dsh_parse_tokens(script.tokens,script.ntokens,nodes,
                    DSH_PARSE_MAX_NODES,args,&root,&used, 0)) return 25;
                dsh_script_init(&script);
                if (live) return 26;
        }
        /* A stored function owns its exact counted name and its body in
         * one allocation. Source token retirement must not invalidate it. */
        {
                struct dsh_state st = {0};
                struct dsh_s6 name;
                const struct dsh_function_store *fn;
                struct dsh_node *old_body;
                unsigned int old_live, body_words, j;
                kword_t name_record[12];
                dsh_record name_arg = name_record;
                dsh_node_clear(&nodes[0], DSH_N_DEF);
                dsh_node_clear(&nodes[1], DSH_N_EMPTY);
                nodes[0].child[DSH_CHILD_LEFT] = 1U;
                nodes[0].argc = 1U;
                nodes[0].args = &name_arg;
                body_words = sizeof(struct dsh_node)/sizeof(kword_t);
                for (j = 0U; j < DSH_MAX_FUNCS; ++j) {
                        unsigned int width = j == 3U ? 64U : j+1U;
                        dsh_s6_clear(&name);
                        for (n = 0U; n < width; ++n)
                                if (dsh_s6_append(&name, 'A'+j)) return 29;
                        if (dsh_s6_pack(&name, name_record, 12U) ||
                            dsh_define_function(&st,nodes,&nodes[0])) return 30;
                        fn = dsh_find_function(&name);
                        if (!fn || fn != &dsh_functions[j] ||
                            fn->name != (kword_t *)(fn->nodes+1) ||
                            ((kword_t *)fn->nodes)[-1] != body_words+1U+(width+5U)/6U ||
                            fn->nodes[0].type != DSH_N_EMPTY) return 31;
                        memset(name_record,0,sizeof(name_record));
                        if (dsh_find_function(&name) != fn) return 32;
                }
                old_body = dsh_functions[3].nodes;
                old_live = live;
                if (dsh_s6_pack(&name,name_record,12U)) return 33;
                refuse_alloc = 1U;
                if (!dsh_define_function(&st,nodes,&nodes[0]) ||
                    dsh_functions[3].nodes != old_body || live != old_live) return 34;
                refuse_alloc = 0U;
                st.call_depth = 1U;
                if (!dsh_define_function(&st,nodes,&nodes[0]) ||
                    dsh_functions[3].nodes != old_body || live != old_live) return 35;
                st.call_depth = 0U;
                if (dsh_define_function(&st,nodes,&nodes[0]) ||
                    dsh_functions[3].nodes == old_body || live != old_live ||
                    dsh_find_function(&name) != &dsh_functions[3]) return 36;
                dsh_s6_clear(&name);
                if (dsh_s6_append(&name,'Z') || dsh_s6_pack(&name,name_record,12U) ||
                    !dsh_define_function(&st,nodes,&nodes[0]) || live != old_live) return 37;
                for (j = 0U; j < DSH_MAX_FUNCS; ++j)
                        dsh_heap_free((kword_t *)dsh_functions[j].nodes);
                if (live) return 38;
        }
        puts("DSH compact tokens, AST and exact function-name ownership PASS");
        return 0;
}
