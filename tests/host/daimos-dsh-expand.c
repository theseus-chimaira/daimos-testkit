/* Exercise production expansion and ownership with a bounded fake VFS. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "dsh_exec.c"

static unsigned int live, peak, calls, fail_at, entries, opened;
static unsigned int cursors[16], active[16];
static const char *stat_refuse;
static const char *const *exact;
static struct dsh_state state;
static struct dsh_token args[DSH_MAX_ARGS];
static kword_t alias[DSH_ALIAS_PAIR_WORDS];
union dsh_transient dsh_transient;

kword_t *dsh_heap_alloc(unsigned int words)
{
        kword_t *p;
        if (++calls == fail_at) return 0;
        p = malloc((words + 1U)*sizeof(*p));
        if (!p) return 0;
        p[0] = words;
        live += words;
        if (live > peak) peak = live;
        return p+1;
}
void dsh_heap_free(kword_t *p)
{
        if (p) { live -= p[-1]; free(p-1); }
}
static int make(struct dsh_s6 *s, const char *str)
{
        dsh_s6_clear(s);
        while (*str) if (dsh_s6_append(s,*str++)) return -1;
        return 0;
}
static void set_alias(const char *name,const char *value)
{
        struct dsh_s6 text;
        kword_t key[DSH_REC_WORDS],body[DSH_REC_WORDS];
        if(make(&text,name) || dsh_s6_pack(&text,key,DSH_REC_WORDS) ||
            make(&text,value) || dsh_s6_pack(&text,body,DSH_REC_WORDS)) abort();
        dsh_alias_store(alias,key,body);
        state.aliases[0]=alias;
}
const kword_t *dsh_var_view(const struct dsh_state *st,
    const struct dsh_s6 *name,unsigned int *len)
{
        (void)st; (void)name; *len=0; return 0;
}
int dsys_getpid(void) { return 12; }
int dsys_getcwd(kword_t *p, unsigned int n) { (void)p; (void)n; return -1; }
int dsys_run(struct sys_run *r) { (void)r; abort(); }
kword_t dsys_pipe(void) { abort(); }
int dsys_wait(unsigned int s,kword_t *v,unsigned int f)
{ (void)s; (void)v; (void)f; abort(); }
int u_text_getpacked_fd(int fd,kword_t *b,unsigned int n)
{ (void)fd; (void)b; (void)n; abort(); }
int dsys_procctl(unsigned int op,unsigned int arg)
{ (void)op; (void)arg; abort(); }
int dsys_dup(int fd) { (void)fd; abort(); }
int dsys_stat(kword_t *p,struct vfs_stat *s)
{
        struct dsh_s6 name;
        (void)s;
        if(stat_refuse && !dsh_s6_from_counted(&name,p) &&
            dsh_s6_eq_text(&name,stat_refuse)) return -1;
        return 0;
}
int dsys_open(kword_t *p,unsigned int f)
{
        int fd;
        (void)p; (void)f;
        for(fd=3;fd<16;++fd) if(!active[fd]) {
                active[fd]=1U;
                cursors[fd]=0U;
                ++opened;
                return fd;
        }
        return -1;
}
int dsys_close(int fd)
{
        if(fd<3 || fd>=16 || !active[fd]) abort();
        active[fd]=0;
        --opened;
        return 0;
}
int dsys_dup2(int fd, int dst) { (void)fd; (void)dst; abort(); }
int dsys_dirread(int fd,struct vfs_dirent *e)
{
        if(fd<3 || fd>=16 || !active[fd]) abort();
        if(cursors[fd]>=entries) return 0;
        /* Independent directory cursors model nested glob traversal. */
        e->type=++cursors[fd];
        return 1;
}
int u_s6_from_dirent(kword_t *dst,unsigned int words,const struct vfs_dirent *e)
{
        struct dsh_s6 s;
        make(&s,"MATCH");
        dsh_s6_append(&s,'0'+(int)e->type);
        return dsh_s6_pack(&s,dst,words);
}

/* Check exact counted records, separate ownership, and every allocation
 * refusal using the current immutable postfix input. */
static int run(unsigned int n,unsigned int expected,unsigned int failure,
    unsigned int want_words,const char *first,const char *last)
{
        struct dsh_argv v;
        kword_t records[DSH_MAX_ARGS * 16U+1U];
        const kword_t *paths=0;
        struct dsh_s6 word;
        unsigned int i, j, total, root;
        int rc,bad;
        total=0U;
        for(i=0U;i<n;++i) {
                total+=dsh_record_pack(&args[i],records+total);
        }
        root=total;
        records[total]=DSH_N_SIMPLE|((kword_t)(total+1U)<<5U)|
            (1UL<<15U)|((kword_t)n<<20U);
        live=peak=calls=0; fail_at=failure;
        memset(&v, 0xa5, sizeof(v));
        dsh_argv_init(&v);
        rc=dsh_expand_node_argv(&state,records+total,&v,&paths);
        bad=(expected==0 ? rc==0 : rc!=0 || v.argc!=expected);
        if(!rc && expected) {
                total=0U;
                for(i=0U;i<v.argc;++i) {
                        if(!v.index[i] || dsh_s6_from_counted(&word,v.index[i])) {
                                bad=1; continue;
                        }
                        if(exact && (i>=expected || !dsh_s6_eq_text(&word,exact[i]))) bad=1;
                        if(i==0 && !dsh_s6_eq_text(&word,first)) bad=1;
                        if(i==v.argc-1U && !dsh_s6_eq_text(&word,last)) bad=1;
                        if(v.index[i][-1]!=1U+(word.len+5U)/6U) bad=1;
                        for(j=0U;j<i;++j) if(v.index[j]==v.index[i]) bad=1;
                        total+=1U+(word.len+5U)/6U;
                }
                if(total!=live || total!=want_words || paths!=records+root) bad=1;
        }
        if(opened) bad=1;
        while(v.argc) dsh_heap_free(v.index[--v.argc]);
        if(live) bad=1;
        if(bad) fprintf(stderr,"n=%u expected=%u rc=%d count=%u words=%u calls=%u peak=%u live=%u\n",n,expected,rc,v.argc,total,calls,peak,live);
        return bad;
}
/* Independent small dynamic-programming oracle for the shared matcher.
 * Deliberately keep it in the existing executor fixture, not userland. */
static int glob_reference(const struct dsh_s6 *value,
    const struct dsh_s6 *pattern,const struct dsh_mask *quote,
    unsigned int first,unsigned int last)
{
        int prev[65], next[65];
        unsigned int i,j;
        int ch,wild;
        for(j=0;j<=value->len;++j) prev[j]=(j==0U);
        for(i=first;i<last;++i) {
                ch=dsh_s6_get(pattern,i);
                wild=!dsh_mask_test(quote,i);
                next[0]=wild && ch=='*' && prev[0];
                for(j=1;j<=value->len;++j) {
                        if(wild && ch=='*') next[j]=prev[j] || next[j-1U];
                        else next[j]=prev[j-1U] &&
                            ((wild && ch=='?') || ch==dsh_s6_get(value,j-1U));
                }
                for(j=0;j<=value->len;++j) prev[j]=next[j];
        }
        return prev[value->len];
}

static void glob_word(struct dsh_s6 *word,unsigned int n,unsigned int code)
{
        static const char digits[]="AB*?";
        unsigned int i;
        dsh_s6_clear(word);
        for(i=0;i<n;++i) {
                (void)dsh_s6_append(word,digits[code&3U]);
                code>>=2U;
        }
}

static int glob_oracle(void)
{
        struct dsh_s6 value,pattern;
        struct dsh_mask quote;
        unsigned int pn,vn,p,v,m,i,checks=0;
        for(pn=0;pn<=4U;++pn)
                for(p=0;p<(1U<<(2U*pn));++p) {
                        glob_word(&pattern,pn,p);
                        for(m=0;m<(1U<<pn);++m) {
                                dsh_mask_clear(&quote);
                                for(i=0;i<pn;++i)
                                        if(m&(1U<<i)) dsh_mask_set(&quote,i);
                                for(vn=0;vn<=4U;++vn)
                                        for(v=0;v<(1U<<(2U*vn));++v) {
                                                glob_word(&value,vn,v);
                                                if(regsix_glob(value.words,(int)value.len,
                                                    pattern.words,quote.bits,0,(int)pn)!=
                                                    glob_reference(&value,&pattern,&quote,0,pn))
                                                        return 1;
                                                ++checks;
                                        }
                        }
                }
        /* Offset and two 32-bit mask-lane boundaries, including bit 63. */
        dsh_s6_clear(&pattern);
        for(i=0;i<64U;++i) (void)dsh_s6_append(&pattern,'*');
        make(&value,"**");
        dsh_mask_clear(&quote);
        dsh_mask_set(&quote,31U);
        dsh_mask_set(&quote,32U);
        if(!regsix_glob(value.words,2,pattern.words,quote.bits,31,33))
                return 1;
        make(&value,"AB");
        if(regsix_glob(value.words,2,pattern.words,quote.bits,31,33) ||
            !regsix_glob(value.words,2,pattern.words,0,31,33)) return 1;
        dsh_mask_set(&quote,63U);
        if(regsix_glob(value.words,2,pattern.words,quote.bits,63,64))
                return 1;
        make(&value,"*");
        if(!regsix_glob(value.words,1,pattern.words,quote.bits,63,64) ||
            regsix_glob(value.words,1,pattern.words,0,33,32) ||
            regsix_glob(value.words,-1,pattern.words,0,0,1)) return 1;
        printf("REGSiX glob: %u exhaustive small cases and boundary controls PASS\n",checks);
        return 0;
}

int main(void)
{
        unsigned int i,n,f,allocations;
        char longword[65];
        if(glob_oracle()) return 14;
        for(i=0U;i<DSH_MAX_ARGS;++i) {
                dsh_token_clear(&args[i]);
                args[i].type=DSH_T_WORD;
                make(&args[i].text,"X");
        }
        make(&args[0].text,"ECHO");
        for(n=1U;n<=DSH_MAX_ARGS;++n)
                if(run(n,n,0,2*n,"ECHO",n==1?"ECHO":"X")) return 1;
        if(run(24,0,1,0,0,0)) return 2;
        set_alias("ZZ","ECHO A B"); make(&args[0].text,"ZZ");
        if(run(2,4,0,8,"ECHO","X") || run(3,5,0,10,"ECHO","X") ||
            run(24,0,0,0,0,0)) return 3;
        set_alias("ZZ"," "); if(run(1,0,0,0,0,0)) return 4;
        state.aliases[0]=0; make(&args[0].text,"ECHO");
        make(&args[1].text,"MATCH*"); entries=2;
        if(run(2,3,0,6,"ECHO","MATCH2") || run(5,6,0,12,"ECHO","X") ||
            run(24,0,0,0,0,0)) return 5;
        entries=0;
        if(run(2,2,0,4,"ECHO","MATCH*")) return 6;
        entries=2; dsh_mask_set(&args[1].quote_mask,5U);
        if(run(2,2,0,4,"ECHO","MATCH*")) return 7;
        dsh_mask_clear(&args[1].quote_mask);
        make(&args[2].text,"MATCH*");
        if(run(3,5,0,10,"ECHO","MATCH2")) return 8;
        make(&args[1].text,"MATCH[12]");
        if(run(2,3,0,6,"ECHO","MATCH2")) return 15;
        make(&args[1].text,"MATCH[!2]");
        if(run(2,2,0,4,"ECHO","MATCH1")) return 16;
        make(&args[1].text,"MATCH[12]");
        dsh_mask_set(&args[1].quote_mask,5U);
        if(run(2,2,0,5,"ECHO","MATCH[12]")) return 17;
        dsh_mask_clear(&args[1].quote_mask);
        /* Independent directory positions, root prefix rewind, and
         * quote-mask alignment after a multi-result expansion. */
        {
                static const char *const names[]={
                    "ECHO","/MATCH1/MATCH1","/MATCH1/MATCH2",
                    "/MATCH2/MATCH1","/MATCH2/MATCH2","MATCH*",
                    "MATCH1","MATCH2","TAIL"
                };
                make(&args[1].text,"/MATCH*/MATCH?");
                make(&args[2].text,"MATCH*");
                dsh_mask_set(&args[2].quote_mask,5U);
                make(&args[3].text,"MATCH*");
                make(&args[4].text,"TAIL");
                exact=names;
                if(run(5,9,0,26,"ECHO","TAIL")) return 11;
                allocations=calls;
                for(f=1U;f<=allocations;++f)
                        if(run(5,0,f,0,0,0)) return 12;
                exact=0;
                dsh_mask_clear(&args[2].quote_mask);
        }
        /* A literal suffix following a wildcard still requires STAT. */
        make(&args[1].text,"/MATCH*/END");
        stat_refuse="/MATCH2/END";
        if(run(2,2,0,5,"ECHO","/MATCH1/END")) return 13;
        stat_refuse=0;
        memset(longword,'Z',64); longword[64]=0;
        for(i=0U;i<DSH_MAX_ARGS;++i) make(&args[i].text,longword);
        if(run(24,24,0,288,longword,longword)) return 9;
        allocations=calls;
        for(f=1U;f<=allocations;++f)
                if(run(24,0,f,0,0,0)) return 10;
        puts("DSH direct packed expansion: all widths, dense input, alias/glob and failure ownership PASS");
        return 0;
}

/* New write/diagnostic paths are not part of this read-only fixture. */
int dsh_var_set(struct dsh_state *st, const struct dsh_s6 *name, const struct dsh_s6 *value, int exported)
{ (void)st; (void)name; (void)value; (void)exported; abort(); }
int u_putc(int fd, int ch) { (void)fd; (void)ch; abort(); }
int u_puts(int fd, const char *s) { (void)fd; (void)s; abort(); }
int u_crlf(int fd) { (void)fd; abort(); }
