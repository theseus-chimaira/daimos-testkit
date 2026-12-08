/* Native actual alias/glob routines with an independent, finite VFS.
 * Every directory read overwrites the previous dirent; recursive callers
 * must retain their own prefix and open handle, not shared scratch. */
#include "dsh.h"
#include "dsh_lex.h"
#include "dsh_heap.h"
#define GUARD 012345670123UL
kword_t __test_exit;
union dsh_transient_v43 dsh_transient_v43;
static struct dsh_state state;
static kword_t pool[3][322];
static int capacity[3], live, bad;
static const char *const paths[]={"/", "/A", "/B", "/A/X", "/A/Y", "/B/X", "/B/Y"};
static const char *const files[]={"/A/X/T1","/A/X/T2","/A/Y/T1","/A/Y/T2","/B/X/T1","/B/X/T2","/B/Y/T1","/B/Y/T2"};
static int handles[12], cursor[12], open_count;
static void pack(struct dsh_s6 *s,const char *p)
{
        dsh_s6_clear(s);
        while(*p)(void)dsh_s6_append(s,*p++);
}
static int equals(const kword_t *p,const char *s)
{
        int i;
        for(i=0;i<(int)p[0];++i) {
                if(!*s || dsh_record_get(p,i)!=*s++)return 0;
        }
        return !*s;
}
kword_t *dsh_heap_alloc(unsigned int n)
{
        int i;
        if(!n || n>320U)return 0;
        for(i=0;i<3;++i)if(!capacity[i]) {
                capacity[i]=(int)n; ++live;
                pool[i][0]=pool[i][321]=GUARD;
                return pool[i]+1;
        }
        return 0;
}
int dsh_heap_grow(kword_t *p,unsigned int n)
{
        int i;
        for(i=0;i<3;++i)if(p==pool[i]+1 && capacity[i]) {
                if(n>320U)return 0;
                capacity[i]=(int)n;return 1;
        }
        ++bad;return 0;
}
void dsh_heap_free(kword_t *p)
{
        int i;
        for(i=0;i<3;++i)if(p==pool[i]+1 && capacity[i]) {
                if(pool[i][0]!=GUARD || pool[i][321]!=GUARD)++bad;
                capacity[i]=0;--live;return;
        }
        ++bad;
}
int dsys_open(kword_t *p,unsigned int flags)
{
        int i,j;
        (void)flags;
        for(i=0;i<7;++i)if(equals(p,paths[i]))break;
        if(i==7)return -1;
        for(j=0;j<12;++j)if(!handles[j]) {
                handles[j]=i+1;cursor[j]=0;++open_count;return j+3;
        }
        ++bad;return -1;
}
int dsys_close(int fd)
{
        fd-=3;
        if(fd<0 || fd>=12 || !handles[fd]) { ++bad;return -1; }
        handles[fd]=0;--open_count;return 0;
}
int dsys_stat(kword_t *p,struct vfs_stat *s)
{
        int i;
        for(i=0;i<8;++i)if(equals(p,files[i]))break;
        /* One nonexistent last entry exercises recursive STAT failure. */
        if(i>=7)return -1;
        s->type=0;s->mode=0;s->reserved=GUARD;s->size_words=1;
        s->uid=s->gid=0;s->mtime=GUARD;
        return 0;
}
int dsys_dirread(int fd,struct vfs_dirent *e)
{
        int n,entry,i;
        struct dsh_s6 s;
        fd-=3;
        if(fd<0 || fd>=12 || !handles[fd]) { ++bad;return -1; }
        n=handles[fd]-1;entry=cursor[fd]++;
        if(entry>=3)return 0;
        if(entry==2) { e->name.chars=VFS_NAME_MAX_CHARS+1U;return 1; }
        pack(&s,n==0 ? (entry?"B":"A") :
            n<=2 ? (entry?"Y":"X") : (entry?"T2":"T1"));
        e->name.chars=s.len;
        for(i=0;i<(int)VFS_NAME_WORDS;++i)e->name.words[i]=s.words[i];
        e->type=0;return 1;
}
#include "glob-v99.inc"
static struct dsh_argv args;
static struct dsh_mask masks[DSH_MAX_ARGS];
static struct dsh_s6 key, val, word;
static kword_t pair[14];
static const char *const expected[]={"ECHO","P","/A/X/T1","/A/X/T2","/A/Y/T1","/A/Y/T2","/B/X/T1","/B/X/T2","/B/Y/T1","/?/?/T?","/A/X/T1","/A/X/T2","/A/NO*"};
static int add(const char *s,int quoted)
{
        int i,slot=args.argc;
        pack(&word,s);dsh_mask_clear(&masks[slot]);
        if(quoted)for(i=0;i<(int)word.len;++i)dsh_mask_set(&masks[slot],i);
        return dsh_argv_insert(&args,slot,&word);
}
static int run(int mode)
{
        int i,rc;
        dsh_argv_init(&args);
        if(add(mode?"X":"ECHO",0))return 1;
        if(!mode && (add("P",0)||add("/?/?/T?",0)))return 2;
        if(add("/?/?/T?",1)||add("/A/X/T?",0)||add("/A/NO*",0))return 3;
#ifdef OLD_GLOB
        rc=dsh_alias_expand(&state,&args,masks);
        if(rc || dsh_glob_argv(&args,masks))return 4;
#else
        rc=dsh_alias_expand(&state,&args);
        if(rc!=(mode?3:0) || dsh_glob_argv(&args,masks,rc))return 4;
#endif
        if(args.argc!=13 || open_count || bad)return 5;
        for(i=0;i<13;++i)if(!equals(args.index[i],expected[i]))return 6;
        if(args.data!=args.local)dsh_heap_free(args.data);
        return live || bad ? 7 : 0;
}
int main(void)
{
        int rc;
        pack(&key,"X");pack(&val,"ECHO P /?/?/T?");
        (void)dsh_record_copy((const kword_t *)&key,pair);
        (void)dsh_record_copy((const kword_t *)&val,pair+2);
        state.aliases[0]=(struct dsh_alias *)pair;
        rc=run(0);if(rc)return rc;
        rc=run(1);if(rc)return 10+rc;
        return 0;
}
