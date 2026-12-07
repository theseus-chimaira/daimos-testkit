#!/usr/bin/env python3
"""Measure C-only packed path and wildcard traversal changes on V66."""
from pathlib import Path
import sys,shlex,subprocess,struct
repo,src,out=map(Path,sys.argv[1:])
s=(src/'executor-v66.c').read_text()
a=s.index('static int\ndsh_make_path('); b=s.index('static const struct dsh_s6 *\ndsh_path_value',a)
t=s[a:b].replace('        unsigned int i;\n\n','')
t=t.replace('''        for (i = 0U; i < cmd->len; ++i)
                if (dsh_s6_append(out, dsh_s6_get(cmd, i)) != 0)
                        return -1;
        return 0;''','''        return dsh_s6_append_s6(out,cmd);''')
paths=s[:a]+t+s[b:]
a=paths.index('static int\ndsh_path_join('); b=paths.index('static int\ndsh_glob_walk(',a)
t=paths[a:b].replace('        unsigned int i;\n\n','').replace('''        for (i = 0U; i < name->len; ++i)
                if (dsh_s6_append(out, dsh_s6_get(name, i)) != 0)
                        return -1;
        return 0;''','''        return dsh_s6_append_s6(out,name);''')
paths=paths[:a]+t+paths[b:]
# A counted argument is already a raw packed string. Inspect it
# directly, and materialize an s6 object only on the wildcard path.
def packed(s):
    a=s.index('static int\ndsh_has_wild('); b=s.index('static int\ndsh_path_join(',a)
    t=s[a:b].replace('const struct dsh_s6 *s','const kword_t *s').replace('s->len','DSH_RECORD_LEN(s)').replace('dsh_s6_get(s, i)','dsh_record_get(s,i)')
    s=s[:a]+t+s[b:]
    s=s.replace('''                (void)dsh_s6_from_counted(&pattern, v->index[pos]);
                if (!dsh_has_wild(&pattern, &quote_masks[i])) {''','''                if (!dsh_has_wild(v->index[pos],&quote_masks[i])) {''')
    s=s.replace('''                dsh_argv_erase(v, pos);
                dsh_s6_clear(&prefix);''','''                (void)dsh_s6_from_counted(&pattern,v->index[pos]);
                dsh_argv_erase(v, pos);
                dsh_s6_clear(&prefix);''')
    # Classify the component as it is built, not with a second scan.
    a=s.index('        bit = 0U;',s.index('static int\ndsh_glob_walk(')); b=s.index('        if (!wildcard)',a)
    s=s[:a]+'''        bit=0U;
        wildcard=0;
        while (pos < pattern->len) {
                int ch=dsh_s6_get(pattern,pos);
                if(ch=='/')break;
                if(dsh_s6_append(&component,ch)!=0)return -1;
                if(dsh_mask_test(quote_mask,pos))
                        dsh_mask_set(&component_mask,bit);
                else if(ch=='*' || ch=='?')
                        wildcard=1;
                ++bit;
                ++pos;
        }
'''+s[b:]
    return s
# Remove redundant character scan of the command for '=': the native
# getter already uses packed words. Do not cache builtin classification
# across expansion, aliases, globs or mutable function lookup.
def aliases(s):
    a=s.index('        replc = in_word = 0U;',s.index('static int\ndsh_alias_expand('))
    b=s.index('static int\ndsh_has_wild(',a)
    t="""        dsh_argv_erase(v,0U);
        for(i=0U;i<v->argc;++i)
                quote_masks[i]=quote_masks[i+1U];
        i=p=0U;
        while(p<value->len) {
                dsh_s6_clear(&word);
                while(p<value->len) {
                        int ch=dsh_s6_get(value,p++);
                        if(ch==' ')break;
                        if(dsh_s6_append(&word,ch)!=0)return -1;
                }
                if(!word.len)continue;
                if(dsh_argv_insert(v,i,&word)!=0)return -1;
                rest=v->argc-1U;
                while(rest>i) {
                        quote_masks[rest]=quote_masks[rest-1U];
                        --rest;
                }
                dsh_mask_clear(&quote_masks[i++]);
        }
        return i?0:-1;
}

"""
    return (s[:a]+t+s[b:]).replace(
        'unsigned int i, p, first, replc, rest, in_word;',
        'unsigned int i,p,rest;')
line=next(l for l in (src/'control.log').read_text().splitlines() if ' -S dsh/dsh_exec.c ' in l)
for name,source in [('control',s),('paths',paths),('packed',packed(s)),('combined',packed(paths)),('alias',aliases(s)),('all',aliases(packed(paths)))]:
    p=out/(name+'-v69.c');p.write_text(source)
    asm=p.with_suffix('.s')
    args=shlex.split(line)
    args[args.index('-S')+1]=str(p)
    args[args.index('-o')+1]=str(asm)
    args[1:1]=['-I'+str(repo/'userland/dsh'),'-I'+str(Path(__file__).resolve().parent)]
    subprocess.run(args,cwd=repo/'userland',check=True)
    obj=asm.with_suffix('.dobj')
    subprocess.run(['das','-F','-C','-L',str(p.with_suffix('.labels')),'-O',str(obj),str(asm)],check=True)
    h=struct.unpack('<5Q',obj.read_bytes()[:40])
    print(name,'TEXT',h[1]>>18,'DATA',h[1]&0o777777,'BSS',h[2]>>18,flush=True)
