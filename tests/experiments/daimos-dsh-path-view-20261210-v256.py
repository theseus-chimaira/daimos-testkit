#!/usr/bin/env python3
"""Compare native PATH scan and borrowed value in synchronous resolution."""
from pathlib import Path
import shutil,sys
src,dst=map(Path,sys.argv[1:3]); v=sys.argv[3]
assert v in ('scan','constant','view','all')
shutil.copytree(src,dst,symlinks=True)
p=dst/'userland/dsh/dsh_exec.c';s=p.read_text()
if v in ('constant','view','all'):
    old='static int dsh_s6_from_text(struct dsh_s6 *s, const char *text);\n';assert s.count(old)==1;s=s.replace(old,'')
    a=s.index('static int\ndsh_s6_from_text(');b=s.index('/* A scoped child',a);s=s[:a]+s[b:]
    old='''        struct dsh_s6 name;
        const kword_t *words;
        unsigned int len;
        if (dsh_s6_from_text(&name,"PATH")) return -1;'''
    assert s.count(old)==1;s=s.replace(old,'''        static const struct dsh_s6 name={4U,{0604164500000UL}};
        const kword_t *words;
        unsigned int len;''')
if v in ('view','all'):
    a=s.index('static int\ndsh_path_value(');b=s.index('/* Ordinary commands',a)
    s=s[:a]+'''/* The shell does not evaluate commands while resolving PATH. The
 * variable owner remains live across synchronous RUN/STAT packing. */
static const kword_t *
dsh_path_view_v256(struct dsh_state *st,unsigned int *len)
{
        static const struct dsh_s6 name={4U,{0604164500000UL}};
        return dsh_var_view_v209(st,&name,len);
}

'''+s[b:]
    s=s.replace('const struct dsh_s6 *dirs,\n    unsigned int first','const kword_t *dirs,\n    unsigned int first').replace('dsh_copy_range_v200(out, dirs->words, first, last)','dsh_copy_range_v200(out, dirs, first, last)')
    a=s.index('static int\ndsh_launch_external(');b=s.index('/* WHENCE',a);t=s[a:b]
    t=t.replace('struct dsh_s6 pval,path;','struct dsh_s6 path;\n        const kword_t *pval;\n        unsigned int len;')
    t=t.replace('if(dsh_path_value(st,&pval)) return DSH_NOT_FOUND;','pval=dsh_path_view_v256(st,&len);\n        if(!pval || len>DSH_S6_MAX_CHARS) return DSH_NOT_FOUND;')
    old='''        for(i=0U;i<=pval.len;++i) {
                if(i!=pval.len && dsh_s6_get(&pval,i)!=':') continue;
                if(dsh_make_path(&path,&pval,start,i,name)) return DSH_ERROR;'''
    assert t.count(old)==1;t=t.replace(old,'''        for(;;) {
                int next=u_s6_find(pval,len,start,':'-040);
                i=next<0?len:(unsigned int)next;
                if(dsh_make_path(&path,pval,start,i,name)) return DSH_ERROR;''')
    t=t.replace('                start=i+1U;','                if(i==len) break;\n                start=i+1U;');s=s[:a]+t+s[b:]
if v in ('scan','all'):
    old='''        for(i=0U;i<name->len;++i)
                if(dsh_s6_get(name,i)=='/')
                        return dsh_launch_candidate_v211(st,name,argc,argv,
                            mode,pgrp,pidp);''';assert s.count(old)==1;s=s.replace(old,'''        if(u_s6_find(name->words,name->len,0U,'/'-040)>=0)
                return dsh_launch_candidate_v211(st,name,argc,argv,
                    mode,pgrp,pidp);''')
    if v=='scan':
        old='''        for(i=0U;i<=pval.len;++i) {
                if(i!=pval.len && dsh_s6_get(&pval,i)!=':') continue;''';assert s.count(old)==1;s=s.replace(old,'''        for(;;) {
                int next=u_s6_find(pval.words,pval.len,start,':'-040);
                i=next<0?pval.len:(unsigned int)next;''');a=s.index('static int\ndsh_launch_external(');b=s.index('/* WHENCE',a);t=s[a:b].replace('                start=i+1U;','                if(i==pval.len) break;\n                start=i+1U;');s=s[:a]+t+s[b:]
p.write_text(s)
