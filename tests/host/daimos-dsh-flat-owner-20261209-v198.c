/* Exercise the production collector and function-copy traversal with
 * allocation accounting. Native word sizes are measured by target build. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "dsh_exec.c"
#include <assert.h>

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

static void append(struct dsh_script *script,const char *text)
{
        struct dsh_line line;
        assert(!line_make(&line,text));
        assert(!dsh_script_append(script,&line));
}

int main(void)
{
        struct dsh_script script=DSH_SCRIPT_INIT;
        struct dsh_line line;
        kword_t saved[32], *first;
        unsigned int i,n;
        for (permit_grow=0U;permit_grow<=1U;++permit_grow) {
                peak=grows=allocated=0U;
                append(&script,"IF TRUE THEN");
                assert(live==6U && script.ntokens==3U);
                first=script.tokens;
                for(i=0U;i<6U;++i) saved[i]=first[i];
                if (!permit_grow) {
                        refuse_alloc=1U;
                        assert(!line_make(&line,"ECHO OK"));
                        assert(dsh_script_append(&script,&line)==DSH_E_OVERFLOW);
                        assert(script.tokens==first && script.words==6U && live==6U);
                        assert(!memcmp(saved,first,6U*sizeof(*first)));
                        refuse_alloc=0U;
                }
                append(&script,"ECHO OK");
                append(&script,"FI");
                assert(script.ntokens==8U && script.words==14U && live==14U);
                assert(peak==(permit_grow?14U:25U));
                assert(allocated==(permit_grow?1U:3U));
                assert(!memcmp(saved,script.tokens,6U*sizeof(*first)));
                printf("flat source grow=%u: live=%u peak=%u allocations=%u\n",
                    permit_grow,live,peak,allocated);
                dsh_script_init(&script);
                assert(!live);
        }
        permit_grow=0U;
        append(&script,"ECHO A");
        assert(live==4U);
        append(&script,"# COMMENT");
        assert(live==4U && script.ntokens==2U);
        assert(!line_make(&line,"ECHO 'BAD"));
        assert(dsh_script_append(&script,&line)==DSH_E_CHAR);
        assert(live==4U && script.ntokens==2U);
        dsh_script_init(&script);
#if !DSH_MINIMAL_PROFILE
        append(&script,"CAT << ENDH");
        assert(dsh_here_start(script.tokens,script.ntokens)==1);
        script.depth=DSH_HERE_PENDING;
        assert(!line_make(&line,"FIRST LINE"));
        assert(dsh_here_feed(&script,&line)==1);
        assert(!line_make(&line,"SECOND LINE"));
        assert(dsh_here_feed(&script,&line)==1);
        assert(!line_make(&line,"ENDH"));
        assert(!dsh_here_feed(&script,&line));
        assert(!script.depth && script.ntokens==3U);
        first=script.tokens;
        for(i=1U;i<script.ntokens;++i) first+=dsh_record_words(first);
        assert(dsh_here_valid(first));
        n=dsh_record_words(first);
        assert((unsigned int)(first-script.tokens)+n==script.words);
        append(&script,"ECHO DONE");
        dsh_script_init(&script);
#else
        (void)n;
#endif
        assert(!live);
        puts("flat source ownership PASS");
        return 0;
}
