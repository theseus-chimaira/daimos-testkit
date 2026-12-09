#!/usr/bin/env python3
"""Compare borrowed pattern ranges and a shared recursive prefix on V232."""
from pathlib import Path
import shutil
import subprocess
import sys
src,dst=map(Path,sys.argv[1:3])
variant=sys.argv[3]
assert variant in ('range','prefix','scratch')
shutil.copytree(src,dst,symlinks=True)
p=dst/'userland/dsh/dsh_exec.c'
q=p.with_name('dsh_exec_v233.c')
subprocess.run([sys.executable,str(Path(__file__).with_name(
    'daimos-dsh-glob-range-20261207-v78.py')),str(p),str(q)],check=True)
q.replace(p)
if variant=='range':
    sys.exit(0)
s=p.read_text()
a=s.index('static int\ndsh_path_join(')
b=s.index('static int\ndsh_glob_argv(',a)
s=s[:a]+'''/* Restore the canonical zero tail required by SIXBIT append. */
static void
dsh_prefix_rewind_v233(struct dsh_s6 *s,unsigned int len)
{
        unsigned int i=len/6U,shift;
        s->len=len;
        if(len%6U) {
                shift=(6U-len%6U)*6U;
                s->words[i]=(s->words[i]>>shift)<<shift;
                ++i;
        }
        while(i<DSH_S6_MAX_WORDS) s->words[i++]=0;
}

static int
dsh_prefix_separator_v233(struct dsh_s6 *s)
{
        if(s->len && !(s->len==1U && dsh_s6_get(s,0U)=='/'))
                return dsh_s6_append(s,'/');
        return 0;
}

static int
dsh_glob_walk(const struct dsh_s6 *pattern,const struct dsh_mask *quote_mask,
    int pos,struct dsh_s6 *prefix,int saw_wild,
    struct dsh_argv *out,unsigned int *countp)
{
        struct dsh_s6 name;
        struct vfs_dirent ent;
        struct vfs_stat stbuf;
        kword_t record[U_PATH_WORDS];
        unsigned int saved;
        int first,i,ch,wildcard,fd,rc;

next_component:
        while(pos<(int)pattern->len && dsh_s6_get(pattern,pos)=='/') ++pos;
        if(pos>=(int)pattern->len) {
                if(saw_wild && (dsh_s6_pack(prefix,record,U_PATH_WORDS) ||
                    dsys_stat(record,&stbuf))) return 0;
                if(dsh_argv_insert(out,*countp,prefix)) return -1;
                ++*countp;
                return 0;
        }
        first=pos;
        wildcard=0;
        while(pos<(int)pattern->len) {
                ch=dsh_s6_get(pattern,pos);
                if(ch=='/') break;
                if((ch=='*' || ch=='?') && !dsh_mask_test(quote_mask,pos))
                        wildcard=1;
                ++pos;
        }
        if(!wildcard) {
                if(dsh_prefix_separator_v233(prefix)) return -1;
                for(i=first;i<pos;++i)
                        if(dsh_s6_append(prefix,dsh_s6_get(pattern,i)))
                                return -1;
                goto next_component;
        }
        if(!prefix->len) {
                record[0]=1U;
                record[1]=016UL<<30;
        } else if(dsh_s6_pack(prefix,record,U_PATH_WORDS)) return 0;
        fd=dsh_fd_open(record,SYS_O_RDONLY);
        if(fd<0) return 0;
        saved=prefix->len;
        while(dsys_dirread(fd,&ent)>0) {
                if(u_s6_from_dirent(record,U_PATH_WORDS,&ent) ||
                    dsh_s6_from_counted(&name,record)) continue;
                if(!dsh_wild_match(&name,pattern,quote_mask,first,pos))
                        continue;
                if(dsh_prefix_separator_v233(prefix) ||
                    dsh_s6_append_words_v209(prefix,name.len,name.words))
                        rc=-1;
                else rc=dsh_glob_walk(pattern,quote_mask,pos,prefix,1,out,countp);
                dsh_prefix_rewind_v233(prefix,saved);
                if(rc) {
                        (void)dsh_fd_close(fd);
                        return -1;
                }
        }
        (void)dsh_fd_close(fd);
        return 0;
}

'''+s[b:]
if variant=='scratch':
    a=s.index('static int\ndsh_glob_walk(')
    b=s.index('static int\ndsh_glob_argv(',a)
    t=s[a:b].replace('struct dsh_argv *out,unsigned int *countp)','struct dsh_argv *out,unsigned int *countp,\n    struct dsh_glob_scratch_v233 *scratch)',1)
    t=t.replace('        struct dsh_s6 name;\n        struct vfs_dirent ent;\n        struct vfs_stat stbuf;\n        kword_t record[U_PATH_WORDS];\n','')
    t=t.replace('record','scratch->record').replace('&ent','&scratch->ent').replace('&stbuf','&scratch->stbuf').replace('&name','&scratch->name').replace('name.len','scratch->name.len').replace('name.words','scratch->name.words')
    t=t.replace('prefix,1,out,countp);','prefix,1,out,countp,scratch);')
    s=s[:a]+'''/* No scratch member is live across a recursive descent. */
struct dsh_glob_scratch_v233 {
        struct dsh_s6 name;
        union {
                struct vfs_dirent ent;
                struct vfs_stat stbuf;
        };
        kword_t record[U_PATH_WORDS];
};

'''+t+s[b:]
    s=s.replace('        struct dsh_s6 pattern, prefix;','        struct dsh_s6 pattern, prefix;\n        struct dsh_glob_scratch_v233 scratch;',1)
    s=s.replace('                    v, &pos) != 0)','                    v, &pos,&scratch) != 0)',1)
    # C99 named union, not anonymous extension.
    s=s.replace('                struct vfs_stat stbuf;\n        };','                struct vfs_stat stbuf;\n        } io;').replace('scratch->ent','scratch->io.ent').replace('scratch->stbuf','scratch->io.stbuf')
p.write_text(s)
