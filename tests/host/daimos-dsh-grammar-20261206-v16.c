/* Shared grammar classification and table-driven source emission. */
#include <stdio.h>
#include <string.h>
#include "dsh_exec.c"
#include "dsh-record-test-v27.h"

static char output[512];
static unsigned int written, fail_at;

int u_putc(int fd, int ch)
{
        (void)fd;
        if (written >= fail_at || written + 1U >= sizeof(output))
                return -1;
        output[written++] = (char)ch;
        output[written] = 0;
        return 0;
}

int u_crlf(int fd)
{
        return u_putc(fd, '\n');
}

static int line_make(struct dsh_line *line, const char *s)
{
        unsigned int i;
        dsh_line_clear(line);
        for (i = 0U; s[i]; ++i) {
                if (i >= DSH_LINE_MAX_CHARS || s[i] < 040 || s[i] > 0137)
                        return -1;
                line->words[i / 6U] |= (kword_t)(s[i] - 040) <<
                    (30U - 6U * (i % 6U));
        }
        line->len = i;
        return 0;
}

static int emit(const char *source, const char *expected, int fail)
{
        struct dsh_line line;
        dsh_record tokens[DSH_LEX_MAX_TOKENS];
        kword_t payload[DSH_LEX_MAX_TOKENS * 16U];
        unsigned int words;
        struct dsh_node nodes[DSH_PARSE_MAX_NODES];
        dsh_record args[DSH_LEX_MAX_TOKENS];
        struct dsh_emit out;
        unsigned int count, root, used;
        int rc;

        if (line_make(&line, source) ||
            dsh_lex_s6_line(&line, tokens, DSH_LEX_MAX_TOKENS, &count, 0, payload, &words) ||
            dsh_parse_tokens(tokens, count, nodes, DSH_PARSE_MAX_NODES,
                args, &root, &used, 0)) {
                fprintf(stderr, "parse failed: %s\n", source);
                return 1;
        }
        written = 0U;
        output[0] = 0;
        fail_at = fail ? 3U : sizeof(output) - 1U;
        out.fd = 1;
        out.chars = 0U;
        rc = dsh_emit_node(&out, nodes, root);
        if (fail || expected == 0)
                return rc == 0;
        if (rc || strcmp(output, expected) != 0) {
                fprintf(stderr, "emit mismatch: %s\nwant: %s\ngot: %s\n",
                    source, expected, output);
                return 1;
        }
        return 0;
}

int main(void)
{
        static const struct { const char *text; unsigned int id; } keys[] = {
                { "IF", DSH_K_IF }, { "FOR", DSH_K_FOR },
                { "WHILE", DSH_K_WHILE }, { "UNTIL", DSH_K_UNTIL },
                { "DEF", DSH_K_DEF }, { "CASE", DSH_K_CASE },
                { "BEGIN", DSH_K_BEGIN }, { "FI", DSH_K_FI },
                { "DONE", DSH_K_DONE }, { "ESAC", DSH_K_ESAC },
                { "END", DSH_K_END }, { "AND", DSH_K_AND },
                { "DO", DSH_K_DO }, { "ELSE", DSH_K_ELSE },
                { "IN", DSH_K_IN }, { "NOT", DSH_K_NOT },
                { "OR", DSH_K_OR }, { "THEN", DSH_K_THEN },
                { "WHEN", DSH_K_WHEN }, { "", 0 }, { "IF ", 0 },
                { "IFF", 0 }, { "I", 0 }, { "IFLONG", 0 }
        };
        static const struct { const char *source, *expected; } cases[] = {
                { "ECHO A", "ECHO A" },
                { "ECHO A; ECHO B", "ECHO A;\nECHO B" },
                { "TRUE AND FALSE", "TRUE AND FALSE" },
                { "FALSE OR TRUE", "FALSE OR TRUE" },
                { "ECHO A ! CAT", "ECHO A ! CAT" },
                { "NOT TRUE", "NOT TRUE" },
                { "IF TRUE THEN ECHO A FI", "IF TRUE THEN ECHO A FI" },
                { "IF FALSE THEN ECHO A ELSE ECHO B FI", "IF FALSE THEN ECHO A ELSE ECHO B FI" },
                { "FOR I IN A B DO ECHO $I DONE", "FOR I IN A B DO ECHO $I DONE" },
                { "WHILE FALSE DO ECHO A DONE", "WHILE FALSE DO ECHO A DONE" },
                { "UNTIL TRUE DO ECHO A DONE", "UNTIL TRUE DO ECHO A DONE" },
                { "DEF F DO RETURN 7 DONE", "DEF F DO RETURN 7 DONE" },
                { "CASE A IN WHEN A B DO ECHO YES WHEN C DO ECHO NO ESAC", "CASE A IN WHEN A B DO ECHO YES WHEN C DO ECHO NO ESAC" },
                { "BEGIN ECHO A END", "BEGIN ECHO A END" },
                { "ECHO A &", "ECHO A &" },
                { "CAT < /A >> /B", "CAT < '/A' >> '/B'" },
                { "ECHO 'IF' \"$X\" ''", "ECHO \\I\\F \"$X\" ''" },
                { "ECHO $(ECHO X)", "ECHO $(ECHO X)" },
                { "ECHO A $(ECHO X) B", "ECHO A $(ECHO X) B" },
                { "ECHO I''F D\"\"ONE", "ECHO ''IF ''DONE" },
                { "ECHO A''B $''X", "ECHO ''AB ''$X" }
        };
        struct dsh_token t;
        struct dsh_script script = DSH_SCRIPT_INIT;
        struct dsh_line line;
        dsh_record tokens[DSH_LEX_MAX_TOKENS];
        kword_t payload[DSH_LEX_MAX_TOKENS * 16U];
        unsigned int words;
        unsigned int i, j, count;

        if (dsh_tok_kw(0) != 0U) return 1;
        for (i = 0U; i < sizeof(keys)/sizeof(keys[0]); ++i) {
                dsh_token_clear(&t);
                t.type = DSH_T_WORD;
                for (j = 0U; keys[i].text[j]; ++j)
                        if (dsh_s6_append(&t.text, keys[i].text[j])) return 2;
                if (dsh_tok_kw(&t) != keys[i].id) return 3;
                t.type |= DSH_T_QUOTED;
                if (dsh_tok_kw(&t)) return 4;
                t.type = DSH_T_PIPE;
                if (dsh_tok_kw(&t)) return 5;
        }
        /* Escape each reserved word using the real lexer; the emitter
         * produces the same syntax for fully literal keyword arguments. */
        for (i = 0U; i < 19U; ++i) {
                char escaped[12];
                unsigned int k;
                for (j = k = 0U; keys[i].text[j]; ++j) {
                        escaped[k++] = '\\';
                        escaped[k++] = keys[i].text[j];
                }
                escaped[k] = 0;
                if (line_make(&line, escaped) ||
                    dsh_lex_s6_line(&line, tokens, 32U, &count, 0, payload, &words) ||
                    count != 1U || !DSH_RECORD_QUOTED(tokens[0]) ||
                    dsh_record_kw(tokens[0]) ||
                    !dsh_test_record_eq(tokens[0], keys[i].text)) return 10;
        }
        if (line_make(&line, "ECHO \\IF \\DONE \\END \\AND \\OR") ||
            dsh_lex_s6_line(&line, tokens, 32U, &count, 0, payload, &words) ||
            dsh_script_depth(&script,tokens,count) || script.depth != 0U) return 11;
        {
                struct dsh_node nodes[DSH_PARSE_MAX_NODES];
                dsh_record args[DSH_LEX_MAX_TOKENS];
                unsigned int root, used;
                if (dsh_parse_tokens(tokens,count,nodes,DSH_PARSE_MAX_NODES,args,&root,&used, 0) ||
                    nodes[root].type != DSH_N_SIMPLE || nodes[root].argc != 6U) return 12;
                /* Existing bounded substitution accepts only unquoted words.
                 * It must reject escaped words rather than flatten their masks. */
                if (line_make(&line,"ECHO $(ECHO A\\ B)") ||
                    dsh_lex_s6_line(&line,tokens,32U,&count,0, payload, &words) ||
                    dsh_parse_tokens(tokens,count,nodes,DSH_PARSE_MAX_NODES,args,&root,&used, 0) != DSH_E_SYNTAX) return 13;
        }
        if (line_make(&line, "IF TRUE THEN") ||
            dsh_lex_s6_line(&line, tokens, 32U, &count, 0, payload, &words) ||
            dsh_script_depth(&script,tokens,count) || script.depth != 1U) return 6;
        if (line_make(&line, "ECHO 'FI'; FOR I IN A DO") ||
            dsh_lex_s6_line(&line,tokens,32U,&count,0, payload, &words) ||
            dsh_script_depth(&script,tokens,count) || script.depth != 2U) return 7;
        if (line_make(&line,"DONE FI") ||
            dsh_lex_s6_line(&line,tokens,32U,&count,0, payload, &words) ||
            dsh_script_depth(&script,tokens,count) || script.depth != 0U ||
            dsh_script_depth(&script,tokens,count) != DSH_E_SYNTAX) return 8;
        for (i = 0U; i < sizeof(cases)/sizeof(cases[0]); ++i)
                if (emit(cases[i].source, cases[i].expected, 0) ||
                    emit(cases[i].source, cases[i].expected, 1)) {
                        fprintf(stderr, "case %u failed: %s (%s)\n", i, cases[i].source, output);
                        return 9;
                }
        puts("DSH grammar: 24 keyword cases, 19 escaped keywords, 21 emit cases and failure paths PASS");
        return 0;
}
