#!/usr/bin/env python3
"""Measure private V63 builtin variants using the matched native compiler.
Keep operand-count and error-status policies unchanged.
"""
from pathlib import Path
import re,sys,shlex,subprocess,struct
repo,src,out=map(Path,sys.argv[1:])
s=(src/'executor-v63.c').read_text()
names=re.findall(r'"([A-Z.]+)"',s[s.index('static const char *const names[]'):s.index('static int\ndsh_builtin(',s.index('static const char *const names[]'))])
assert len(names)==17 and names[-1]=='UNALIAS'
def six(t):
    return sum((ord(c)-32)<<(6*(len(t)-1-i)) for i,c in enumerate(t))
a=s.index('static int\ndsh_builtin_id(');b=s.index('static int\ndsh_builtin(',a)
lookup='''/* Right-justify significant SIXBIT digits. Reject leading spaces,
 * so distinct lengths cannot alias. Ignore unused tail bits. */
static int
dsh_builtin_id(const struct dsh_s6 *name)
{
        static const kword_t names[] = {
                '''+', '.join('0%oUL'%six(t) for t in names[:-1])+'''
        };
        unsigned int i,n=name->len;
        kword_t key;
        if(n==7U)
                return name->words[0]==0%oUL &&
                    (name->words[1]>>30U)==0%oUL ? DSH_BI_UNALIAS : DSH_BI_NONE;
        if(!n || n>6U || !(name->words[0]>>30U))
                return DSH_BI_NONE;
        key=name->words[0]>>(6U*(6U-n));
        for(i=0U;i<sizeof(names)/sizeof(names[0]);++i)
                if(key==names[i])
                        return (int)i;
        return DSH_BI_NONE;
}

'''%(six('UNALIA'),six('S'))
def switchify(s):
    a=s.index('static int\ndsh_builtin(');b=s.index('static int\ndsh_execute_file_with_script(',a)
    t=s[a:b]
    t=t.replace('        if (builtin == DSH_BI_EXIT || builtin == DSH_BI_RETURN) {','        switch (builtin) {\n        case DSH_BI_RETURN:\n        case DSH_BI_EXIT: {',1)
    t=t.replace('        if (builtin == DSH_BI_EXIT) {','        switch (builtin) {\n        case DSH_BI_EXIT: {',1)
    t=re.sub(r'^        if \(builtin == (DSH_BI_[A-Z]+)\)',r'        case \1:',t,flags=re.M)
    t=t.replace('        return -1;\n}', '        default: return -1;\n        }\n}')
    return s[:a]+t+s[b:]
def operands(s):
    a=s.index('static int\ndsh_builtin(');b=s.index('static int\ndsh_execute_file_with_script(',a)
    t=s[a:b].replace('argv[1]','argv[0]').replace('argv[2]','argv[1]')
    s=s[:a]+t+s[b:]
    a=s.index('static int\ndsh_job_find(');b=s.index('static void\ndsh_job_poll_one(',a)
    s=s[:a]+s[a:b].replace('argv[1]','argv[0]')+s[b:]
    a=s.index('static int\ndsh_builtin_counted(');b=s.index('static int\ndsh_exec_simple_expanded(',a)
    t=s[a:b].replace('local[3]','local[2]').replace('i = 0U; i < argc && i < 3U;', 'i = 1U; i < argc && i < 3U;').replace('&local[i]', '&local[i-1U]')
    return s[:a]+t+s[b:]
def common(s):
    a=s.index('        if (builtin == DSH_BI_EXIT)');b=s.index('        if (builtin == DSH_BI_CD)',a)
    s=s[:a]+'''        if (builtin == DSH_BI_EXIT || builtin == DSH_BI_RETURN) {
                if (argc > 2U || (builtin == DSH_BI_RETURN && !st->call_depth))
                        return 2;
                code = st->status;
                if (argc == 2U && dsh_parse_uint(&argv[1],0U,&code)!=0)
                        return 2;
                code &= 0377U;
                if (builtin == DSH_BI_RETURN) {
                        st->return_requested=1U;
                        st->return_status=code;
                        return (int)code;
                }
                st->exit_requested=1U;
                st->exit_status=code;
                return 0;
        }
'''+s[b:]
    a=s.index('        if (builtin == DSH_BI_RETURN)',s.index('        if (builtin == DSH_BI_CD)'));b=s.index('        if (builtin == DSH_BI_JOBS)',a)
    return s[:a]+s[b:]
def shared_assign(s):
    a=s.index('        if (builtin == DSH_BI_SET)');b=s.index('        if (builtin == DSH_BI_UMASK)',a)
    t=s[a:b]
    t=t.replace('''                if (argc == 2U) {
                        eq = dsh_find_equal(&argv[1]);
                        if (eq <= 0 ||
                            dsh_split_assignment(&argv[1], (unsigned int)eq,
                            &name, &value) != 0)
                                return 2;
                        return dsh_var_set(st, &name, &value, 0) != 0;
                }''','''                if (argc == 2U)
                        goto assign;
''')
    t=t.replace('''                eq = dsh_find_equal(&argv[1]);
                if (eq >= 0) {
                        if (dsh_split_assignment(&argv[1], (unsigned int)eq,
                            &name, &value) != 0)
                                return 2;
                        return dsh_var_set(st, &name, &value, 1) != 0;
                }''','''assign:
                eq = dsh_find_equal(&argv[1]);
                if (eq >= 0) {
                        if ((builtin == DSH_BI_SET && eq == 0) ||
                            dsh_split_assignment(&argv[1],(unsigned int)eq,
                            &name,&value)!=0)
                                return 2;
                        return dsh_var_set(st,&name,&value,
                            builtin==DSH_BI_EXPORT)!=0;
                }
                if (builtin==DSH_BI_SET)
                        return 2;''')
    return s[:a]+t+s[b:]
variants=[('control',s),('sixbit',s[:a]+lookup+s[b:]),('switch',switchify(s)),('operands',operands(s)),('common',common(s)),('assign',shared_assign(s)),('combined',operands(switchify(shared_assign(common(s[:a]+lookup+s[b:]))))),('combined-noswitch',operands(shared_assign(common(s[:a]+lookup+s[b:]))))]
# common() must retain the inner return branch when removing the later
# standalone RETURN branch.
line=next(l for l in (src/'control.log').read_text().splitlines() if ' -S dsh/dsh_exec.c ' in l)
for name,source in variants:
    p=out/(name+'-v64.c');p.write_text(source)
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
