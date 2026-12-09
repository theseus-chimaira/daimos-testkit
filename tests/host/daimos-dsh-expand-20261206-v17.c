/* Exercise production expansion and ownership with a bounded fake VFS. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "dsh_exec.c"

static unsigned int live, peak, calls, fail_at, entries, cursor, opened;
static struct dsh_state state;
static struct dsh_token args[DSH_MAX_ARGS];
static struct dsh_alias alias;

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
/* Force relocation in the host fixture; native BRK growth is covered
 * independently by the heap tests. */
int dsh_heap_grow(kword_t *p,unsigned int words)
{ (void)p; (void)words; return 0; }
static int make(struct dsh_s6 *s, const char *str)
{
        dsh_s6_clear(s);
        while (*str) if (dsh_s6_append(s,*str++)) return -1;
        return 0;
}
const struct dsh_s6 *dsh_var_get(const struct dsh_state *st,
    const struct dsh_s6 *name)
{
        (void)st; (void)name; return 0;
}
int dsys_getpid(void) { return 12; }
int dsys_getcwd(kword_t *p, unsigned int n) { (void)p; (void)n; return -1; }
int dsys_run(struct sys_run_v2 *r) { (void)r; return -1; }
kword_t dsys_pipe(void) { return (kword_t)-1; }
int dsys_wait(unsigned int s,kword_t *v,unsigned int f)
{ (void)s; (void)v; (void)f; return -1; }
int u_text_open_fd(struct u_text_reader *r,int fd)
{ (void)r; (void)fd; return -1; }
int u_text_gets6(struct u_text_reader *r,kword_t *b,unsigned int n)
{ (void)r; (void)b; (void)n; return U_TEXT_EOF; }
void u_text_close(struct u_text_reader *r) { (void)r; }
int dsys_stat(kword_t *p,struct vfs_stat *s) { (void)p; (void)s; return 0; }
int dsys_open(kword_t *p,unsigned int f)
{ (void)p; (void)f; cursor=0; ++opened; return 3; }
int dsys_close(int fd) { (void)fd; --opened; return 0; }
int dsys_dup2(int fd, int dst) { (void)fd; (void)dst; abort(); }
int dsys_dirread(int fd,struct vfs_dirent *e)
{ (void)fd; (void)e; if (cursor >= entries) return 0; ++cursor; return 1; }
int u_s6_from_dirent(kword_t *dst,unsigned int words,const struct vfs_dirent *e)
{
        struct dsh_s6 s;
        (void)e;
        make(&s,"MATCH");
        dsh_s6_append(&s,'0'+(int)cursor);
        return dsh_s6_pack(&s,dst,words);
}

/* Check packed results, data extent, directory passes and all allocation
 * failures. The previous fixed-width vector is no longer needed. */
static int run(unsigned int n,unsigned int expected,unsigned int failure,
    unsigned int want_words,const char *first,const char *last)
{
        struct dsh_node node;
        struct dsh_argv v;
        dsh_record index[DSH_MAX_ARGS];
        kword_t records[DSH_MAX_ARGS * 16U];
        struct dsh_s6 word;
        unsigned int i, j, total;
        int rc,bad;
        memset(&node,0,sizeof(node)); node.argc=n; node.args=index;
        total=0U;
        for(i=0U;i<n;++i) {
                index[i]=records+total;
                total+=dsh_record_pack(&args[i],index[i]);
        }
        live=peak=calls=0; fail_at=failure;
        memset(&v, 0xa5, sizeof(v));
        dsh_argv_init(&v);
        rc=dsh_expand_node_argv(&state,&node,&v);
        bad=(expected==0 ? rc==0 : rc!=0 || v.argc!=expected);
        if(!rc && expected) {
                total=0U;
                for(i=0U;i<v.argc;++i) {
                        if(dsh_s6_from_counted(&word,v.index[i])) bad=1;
                        if(i==0 && !dsh_s6_eq_text(&word,first)) bad=1;
                        if(i==v.argc-1U && !dsh_s6_eq_text(&word,last)) bad=1;
                        if(v.index[i]<v.data || v.index[i]>=v.data+v.used) bad=1;
                        for(j=0U;j<i;++j) if(v.index[j]==v.index[i]) bad=1;
                        total+=1U+(word.len+5U)/6U;
                }
                if(total!=v.used || total!=want_words) bad=1;
        }
        if(opened) bad=1;
        if(v.data!=v.local) dsh_heap_free(v.data);
        if(live) bad=1;
        if(bad) fprintf(stderr,"n=%u expected=%u rc=%d count=%u words=%u calls=%u peak=%u live=%u\n",n,expected,rc,v.argc,v.used,calls,peak,live);
        return bad;
}
int main(void)
{
        unsigned int i,n,f,allocations;
        char longword[65];
        for(i=0U;i<DSH_MAX_ARGS;++i) make(&args[i].text,"X");
        make(&args[0].text,"ECHO");
        for(n=1U;n<=DSH_MAX_ARGS;++n)
                if(run(n,n,0,2*n,"ECHO",n==1?"ECHO":"X")) return 1;
        if(run(24,0,1,0,0,0)) return 2;
        make(&alias.name,"ZZ"); make(&alias.value,"ECHO A B");
        state.aliases[0]=&alias; make(&args[0].text,"ZZ");
        if(run(2,4,0,8,"ECHO","X") || run(3,5,0,10,"ECHO","X") ||
            run(24,0,0,0,0,0)) return 3;
        make(&alias.value," "); if(run(1,0,0,0,0,0)) return 4;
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
        memset(longword,'Z',64); longword[64]=0;
        for(i=0U;i<DSH_MAX_ARGS;++i) make(&args[i].text,longword);
        if(run(24,24,0,288,longword,longword)) return 9;
        allocations=calls;
        for(f=1U;f<=allocations;++f)
                if(run(24,0,f,0,0,0)) return 10;
        puts("DSH direct packed expansion: all widths, dense input, alias/glob, relocation and failure ownership PASS");
        return 0;
}

/* New write/diagnostic paths are not part of this read-only fixture. */
int dsh_var_set(struct dsh_state *st, const struct dsh_s6 *name, const struct dsh_s6 *value, int exported)
{ (void)st; (void)name; (void)value; (void)exported; abort(); }
int u_putc(int fd, int ch) { (void)fd; (void)ch; abort(); }
int u_puts(int fd, const char *s) { (void)fd; (void)s; abort(); }
int u_crlf(int fd) { (void)fd; abort(); }
