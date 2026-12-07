#!/usr/bin/env python3
"""Measure bounded signed RUN arithmetic and shared record framing.
All internal lengths, capacity and used counts are nonnegative <=192.
No public ABI or assembler change.
"""
from pathlib import Path
import sys,shlex,subprocess,struct
repo,src,out=map(Path,sys.argv[1:])
s=(src/'all-v69.c').read_text()
a=s.index('/* Append a plain counted record.')
b=s.index('static int\ndsh_launch_path(',a)
t=s[a:b]
# Keep the old public types and pointer types in the testable
# append helpers. Signed comparisons are justified by the bounded
# RUN extent, not by arbitrary input arithmetic.
def bounded(t):
    t=t.replace('unsigned int n;', 'int n;')
    t=t.replace('unsigned int nl, vl, len, words;', 'int nl, vl, len, words;')
    t=t.replace('unsigned int used;', 'unsigned int used;')
    t=t.replace('unsigned int envc;', 'int envc;')
    t=t.replace('unsigned int i;', 'int i;')
    t=t.replace('(unsigned int)(((int)path->len + 5) / 6)', '(((int)path->len + 5) / 6)')
    t=t.replace('(unsigned int)(((int)len + 5) / 6)', '((len + 5) / 6)')
    t=t.replace('(unsigned int)((var->meta', '(int)((var->meta')
    t=t.replace('nl > DSH_S6_MAX_CHARS', 'nl > (int)DSH_S6_MAX_CHARS').replace('vl > DSH_S6_MAX_CHARS','vl > (int)DSH_S6_MAX_CHARS')
    t=t.replace('len > SYS_RUN_ARG_MAX_CHARS','len > (int)SYS_RUN_ARG_MAX_CHARS').replace('len > (U_ARG_WORDS - 1U) * 6U','len > (int)((U_ARG_WORDS - 1U) * 6U)')
    t=t.replace('*used + n > DSH_RUN_WORDS','(int)*used + n > (int)DSH_RUN_WORDS').replace('*used + n <= limit','(int)*used + n <= (int)limit')
    t=t.replace('*used + 1U + words > DSH_RUN_WORDS','(int)*used + 1 + words > (int)DSH_RUN_WORDS').replace('*used + 1U + words <= limit','(int)*used + 1 + words <= (int)limit')
    t=t.replace('used + 3U > DSH_RUN_WORDS','(int)used + 3 > (int)DSH_RUN_WORDS').replace('used + 3U > limit','(int)used + 3 > (int)limit')
    t=t.replace('i < argc','i < (int)argc').replace('i < DSH_MAX_VARS','i < (int)DSH_MAX_VARS').replace('i = 0U','i = 0')
    t=t.replace('n = 1U +', 'n = 1 +')
    return t
def plain(t):
    # Plain record layout is already validated by its producer.
    # Avoid sparse mask counting on the RUN argument path.
    return t.replace('n = dsh_record_words(record);','n = 1 + ((int)record[0] + 5) / 6;')
def common(t):
    # One C reservation helper, signed on bounded inputs.
    p='''/* Reserve a complete record; leave the prefix untouched on overflow.
 * Return -1 on overflow, 0 for count-only, 1 for writable extent. */
static int
dsh_run_reserve(unsigned int *used,int n,unsigned int limit)
{
        int end=(int)*used+n;
        if(end>(int)DSH_RUN_WORDS)return -1;
        *used=(unsigned int)end;
        return end<=(int)limit;
}

'''
    t=t.replace('''        if ((int)*used + n > (int)DSH_RUN_WORDS)
                return -1;
        if ((int)*used + n <= (int)limit)
                (void)dsh_record_copy(record, block + *used);
        *used += n;
        return 0;''','''        {
                int at=(int)*used,rc=dsh_run_reserve(used,n,limit);
                if(rc>0)(void)dsh_record_copy(record,block+at);
                return rc<0?-1:0;
        }''')
    t=t.replace('''        if ((int)*used + n > (int)DSH_RUN_WORDS)
                return -1;
        if ((int)*used + n <= (int)limit && dsh_s6_pack(path, block + *used, n) != 0)
                return -1;
        *used += n;
        return 0;''','''        {
                int at=(int)*used,rc=dsh_run_reserve(used,n,limit);
                if(rc>0 && dsh_s6_pack(path,block+at,n)!=0) {
                        *used=(unsigned int)at;
                        return -1;
                }
                return rc<0?-1:0;
        }''')
    t=t.replace('''        if ((int)*used + 1 + words > (int)DSH_RUN_WORDS)
                return -1;
        if ((int)*used + 1 + words <= (int)limit) {
                block[*used] = len;
                (void)u_s6_join(block + *used + 1U, src, nl,
                    '=' - 040, src + ((int)nl + 5) / 6, vl);
        }
        *used += 1U + words;
        return 0;''','''        {
                int at=(int)*used,rc=dsh_run_reserve(used,1+words,limit);
                if(rc>0) {
                        block[at]=len;
                        (void)u_s6_join(block+at+1,src,nl,
                            '='-040,src+(nl+5)/6,vl);
                }
                return rc<0?-1:0;
        }''')
    return p+t
def argv_bounds(s):
    # All arena extents are bounded by 24*(1+11) words, rounded
    # to 16. The live indices, lengths and cursor are nonnegative.
    a=s.index('#define DSH_ARGV_LOCAL_WORDS')
    b=s.index('static int\ndsh_has_wild(',a)
    t=s[a:b]
    t=t.replace('unsigned int used, capacity, argc;', 'int used, capacity, argc;')
    t=t.replace('unsigned int slot,','int slot,').replace('unsigned int slot)','int slot)')
    t=t.replace('unsigned int n, need, i;', 'int n,need,i;').replace('unsigned int i;', 'int i;')
    t=t.replace('unsigned int i, n;', 'int i,n;').replace('unsigned int i,p,rest;', 'int i,p,rest;')
    t=t.replace('n = 1U + (unsigned int)(((int)word->len + 5) / 6);','n = 1 + ((int)word->len + 5) / 6;')
    t=t.replace('n = 1U + (unsigned int)(((int)p[0] + 5) / 6);','n = 1 + ((int)p[0] + 5) / 6;')
    t=t.replace('(need + 15U) & ~15U','(need + 15) & ~15')
    t=t.replace('v->argc >= DSH_MAX_ARGS','v->argc >= (int)DSH_MAX_ARGS')
    t=t.replace('p<value->len','p<(int)value->len')
    t=t.replace('rest=v->argc-1U','rest=v->argc-1')
    s=s[:a]+t+s[b:]
    a=s.index('static int\ndsh_glob_argv(')
    b=s.index('static void\ndsh_builtin_fds_restore(',a)
    t=s[a:b].replace('unsigned int i, j, pos, matches, original;', 'int i,original;\n        unsigned int j,pos,matches;')
    s=s[:a]+t+s[b:]
    a=s.index('static int\ndsh_expand_node_argv(')
    b=s.index('static int\ndsh_exec_assignment(',a)
    t=s[a:b].replace('unsigned int i, argc = PF62_ARGC(*n), flags = PF62_SIMPLE_FLAGS(*n);','int i,argc=(int)PF62_ARGC(*n);\n        unsigned int flags=PF62_SIMPLE_FLAGS(*n);')
    t=t.replace('argc > DSH_MAX_ARGS','argc > (int)DSH_MAX_ARGS').replace('i == DSH_SUBST_INDEX(flags)','i == (int)DSH_SUBST_INDEX(flags)')
    s=s[:a]+t+s[b:]
    return s
line=next(l for l in (src/'control.log').read_text().splitlines() if ' -S dsh/dsh_exec.c ' in l)
for name,body in [('control',t),('bounded',bounded(t)),('plain',plain(bounded(t))),('common',common(bounded(t))),('argv',t),('all',bounded(t))]:
    p=out/(name+'-v70.c')
    source=s[:a]+body+s[b:]
    if name in ('argv','all'):source=argv_bounds(source)
    p.write_text(source)
    asm=p.with_suffix('.s')
    args=shlex.split(line)
    args[args.index('-S')+1]=str(p)
    args[args.index('-o')+1]=str(asm)
    args[1:1]=['-I'+str(repo/'userland/dsh'),'-I'+str(Path(__file__).resolve().parent)]
    subprocess.run(args,cwd=repo/'userland',check=True)
    obj=asm.with_suffix('.dobj')
    subprocess.run(['das','-F','-C','-O',str(obj),str(asm)],check=True)
    h=struct.unpack('<5Q',obj.read_bytes()[:40])
    print(name,'TEXT',h[1]>>18,'DATA',h[1]&0o777777,'BSS',h[2]>>18,flush=True)
