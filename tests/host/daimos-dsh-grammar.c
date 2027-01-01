/* Current keyword and grammar contract; original source cases retained.
 * The former AST source emitter is no longer part of DSH. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "dsh_postfix.h"
/* Keep the actual private postfix validator; supply the test reader
 * to the separately compiled parser translation unit. */
#define dsh_pull_line dsh_production_pull_line
#include "dsh_exec.c"
#undef dsh_pull_line
#include "dsh_heap.h"
#include "dsh-record-test-v27.h"

static unsigned int heap_mode,heap_live,heap_peak,heap_allocs,heap_grows;
static struct dsh_line continuation;
static const char **next_line;
static unsigned int remaining;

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

int dsh_pull_line(struct dsh_pull *in)
{
        if (!remaining || line_make(&continuation,*next_line++))
                return DSH_E_SYNTAX;
        --remaining;
        in->line=&continuation;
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

/* The parser owns its packed body. Exercise both heap growth modes
 * with the same guard and live-extent accounting as the pull oracle. */
static int parse(const char **lines,unsigned int count,int mode,int expected,
    unsigned int type,unsigned int argc)
{
        struct dsh_line first;
        struct dsh_script script=DSH_SCRIPT_INIT;
        struct dsh_pull in;
        unsigned int root=0,used=0;
        int rc,bad;
        if (!count || line_make(&first,lines[0])) return 1;
        memset(&in,0,sizeof(in));
        in.script=&script;
        in.line=&first;
        in.mode=mode;
        next_line=lines+1U;
        remaining=count-1U;
        rc=dsh_parse_reader(&in,DSH_PARSE_MAX_NODES,&root,&used);
        bad=rc!=expected;
        if (!bad && rc==DSH_OK) {
                bad=!script.tokens || !used || root>=PF62_MAX_WORDS;
                if (!bad)
                        bad=pf62_validate(script.tokens,root+1U) ||
                            PF62_TYPE(script.tokens[root])!=type ||
                            PF62_COUNT(script.tokens[root])!=used ||
                            (argc && PF62_ARGC(script.tokens[root])!=argc);
        }
        dsh_heap_free(script.tokens);
        if (heap_live || remaining) bad=1;
        if (bad) fprintf(stderr,"parse FAIL: %s rc=%d expected=%d type=%u argc=%u\n",
            lines[0],rc,expected,type,argc);
        return bad;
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
        static const struct { const char *source; unsigned int type; } cases[] = {
                { "ECHO A", DSH_N_SIMPLE },
                { "ECHO A; ECHO B", DSH_N_LIST },
                { "TRUE AND FALSE", DSH_N_AND },
                { "FALSE OR TRUE", DSH_N_OR },
                { "ECHO A ! CAT", DSH_N_PIPE },
                { "NOT TRUE", DSH_N_NOT },
                { "IF TRUE THEN ECHO A FI", DSH_N_IF },
                { "IF FALSE THEN ECHO A ELSE ECHO B FI", DSH_N_IF },
                { "FOR I IN A B DO ECHO $I DONE", DSH_N_FOR },
                { "WHILE FALSE DO ECHO A DONE", DSH_N_WHILE },
                { "UNTIL TRUE DO ECHO A DONE", DSH_N_UNTIL },
                { "DEF F DO RETURN 7 DONE", DSH_N_DEF },
                { "CASE A IN WHEN A B DO ECHO YES WHEN C DO ECHO NO ESAC", DSH_N_CASE },
                { "CASE AB IN WHEN [A-Z][!X-Z] DO ECHO YES ESAC", DSH_N_CASE },
                { "ECHO [!X] ! CAT", DSH_N_PIPE },
                { "BEGIN ECHO A END", DSH_N_GROUP },
                { "ECHO A &", DSH_N_BG },
                { "CAT < /A >> /B", DSH_N_SIMPLE },
                { "ECHO 'IF' \"$X\" ''", DSH_N_SIMPLE },
                { "ECHO $(ECHO X)", DSH_N_SIMPLE },
                { "ECHO A $(ECHO X) B", DSH_N_SIMPLE },
                { "ECHO I''F D\"\"ONE", DSH_N_SIMPLE },
                { "ECHO A''B $''X", DSH_N_SIMPLE },
        };
        struct dsh_token t;
        struct dsh_line line;
        kword_t record[PF63_RECORD_WORDS],extra[PF63_RECORD_WORDS];
        unsigned int i,j,pos;
        const char *one[1];
        const char *multi[]={"IF TRUE THEN","ECHO 'FI'; FOR I IN A DO","DONE FI"};
        const char *complete[]={"IF TRUE THEN","ECHO 'FI'; FOR I IN A DO",
            "ECHO I DONE FI"};
        for (i=0;i<sizeof(keys)/sizeof(keys[0]);++i) {
                dsh_token_clear(&t);
                t.type=DSH_T_WORD;
                for(j=0;keys[i].text[j];++j)
                        if(dsh_s6_append(&t.text,keys[i].text[j])) return 2;
                dsh_record_pack(&t,record);
                if(dsh_record_kw(record)!=keys[i].id) return 3;
                t.type|=DSH_T_QUOTED;
                dsh_record_pack(&t,record);
                if(dsh_record_kw(record)) return 4;
                t.type=DSH_T_PIPE;
                dsh_record_pack(&t,record);
                if(dsh_record_kw(record)) return 5;
        }
        for(i=0;i<19U;++i) {
                char escaped[12];
                unsigned int k;
                for(j=k=0;keys[i].text[j];++j) {
                        escaped[k++]='\\';
                        escaped[k++]=keys[i].text[j];
                }
                escaped[k]=0;
                pos=0;
                if(line_make(&line,escaped) ||
                    dsh_lex_next(&line,&pos,record)<=0 ||
                    dsh_lex_next(&line,&pos,extra)!=0 ||
                    !DSH_RECORD_QUOTED(record) || dsh_record_kw(record) ||
                    !dsh_test_record_eq(record,keys[i].text)) return 10;
        }
        pos=0;
        if(line_make(&line,"[!X] ! CAT") ||
            dsh_lex_next(&line,&pos,record)<=0 ||
            !dsh_test_record_eq(record,"[!X]") ||
            DSH_RECORD_QUOTED(record) ||
            dsh_lex_next(&line,&pos,extra)!=1 ||
            DSH_RECORD_TYPE(extra)!=DSH_T_PIPE) return 18;
        for(heap_mode=0;heap_mode<2U;++heap_mode) {
                for(i=0;i<sizeof(cases)/sizeof(cases[0]);++i) {
                        one[0]=cases[i].source;
                        if(parse(one,1,2,DSH_OK,cases[i].type,0)) return 9;
                }
                one[0]="ECHO \\IF \\DONE \\END \\AND \\OR";
                if(parse(one,1,2,DSH_OK,DSH_N_SIMPLE,6U)) return 12;
                one[0]="ECHO $(ECHO A\\ B)";
                if(parse(one,1,2,DSH_E_SYNTAX,0,0)) return 13;
                /* The old depth-only example has no FOR body; the
                 * complete grammar rejects it, even at balanced depth. */
                if(parse(multi,3,0,DSH_E_SYNTAX,0,0)) return 14;
                if(parse(complete,3,0,DSH_OK,DSH_N_IF,0)) return 16;
                one[0]="DD IF /CONFIG/A OF /TEMP/B";
                if(parse(one,1,0,DSH_OK,DSH_N_SIMPLE,5U)) return 17;
                one[0]="DD IF=/CONFIG/A OF=/TEMP/B";
                if(parse(one,1,0,DSH_OK,DSH_N_SIMPLE,3U)) return 19;
                one[0]="ECHO IF FOR BEGIN FI DONE END";
                if(parse(one,1,0,DSH_OK,DSH_N_SIMPLE,7U)) return 18;
                one[0]="DONE FI";
                if(parse(one,1,0,DSH_E_SYNTAX,0,0)) return 15;
        }
        puts("DSH grammar: 24 keywords, 19 escaped keywords, 21 source cases and continuation/refusal checks PASS (both heap modes)");
        return 0;
}
