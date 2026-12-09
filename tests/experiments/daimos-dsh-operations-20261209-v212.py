#!/usr/bin/env python3
"""Isolated V211 builtin-operation experiment; no production edits."""
from pathlib import Path
import shutil
import subprocess
import sys

repo, root = map(Path, sys.argv[1:3])
variant = sys.argv[3]
assert variant in ('interp', 'factored', 'fused')
assert not root.exists()
root.mkdir()
(root / 'system').symlink_to(repo / 'system', target_is_directory=True)
u = root / 'userland'
u.mkdir()
for p in (repo / 'userland').iterdir():
    if p.name == 'dsh':
        shutil.copytree(p, u / p.name)
    elif p.name == 'Makefile':
        shutil.copy2(p, u / p.name)
    else:
        (u / p.name).symlink_to(p, target_is_directory=p.is_dir())

p = u / 'dsh/dsh_exec.c'
s = p.read_text()
# Reconstruct the frozen V211 region from V212 production, if needed.
# Apply only to the private tree; reject incompatible later sources.
if 'static int\ndsh_builtin_counted(' not in s:
    baseline = Path(__file__).with_name(
        'daimos-dsh-operations-baseline-20261209-v211.patch')
    subprocess.run(['patch', '--batch', '--forward', '--fuzz=0',
                    '-p1', '-i', str(baseline.resolve())],
                   cwd=root, check=True)
    s = p.read_text()
a = s.index('static int\ndsh_builtin_counted(')
b = s.index('static int\ndsh_execute_file_with_script(', a)
original = s[a:b]
# Extract the distinct UMASK implementation, including its original
# output/error ordering. All other complex operations remain native.
umask = original[original.index('        if (builtin == DSH_BI_UMASK) {'):
                 original.index('        if (builtin == DSH_BI_SHIFT) {')]
umask = umask.replace('        if (builtin == DSH_BI_UMASK) {',
    'static int\ndsh_umask_v212(unsigned int argc,kword_t **argv)\n{\n        unsigned int mask;')
umask = umask[:umask.rindex('        }')] + '}\n\n'
# Both candidates share a native dispatch for complex operations.
# EXEC is the only one requiring the caller's mutable name object.
common = '''static int
dsh_exec_replace(struct dsh_state *,unsigned int,kword_t **,struct dsh_s6 *);
static int dsh_whence(struct dsh_state *,unsigned int,kword_t **);

'''
if variant == 'interp':
    replacement = common + umask + r'''
/* Trusted resident recipes, low nine bits first. Operations return
 * directly at the terminal leaf. No recursion, heap or bytecode copy.
 * The only VM register is a parsed unsigned numeric operand. */
enum dsh_op_v212 {
        O_BAD=0, O_MAX2, O_STATUS, O_ONE, O_NUMBER, O_CALL,
        O_LOOP, O_EXIT, O_RETURN, O_SHIFT, O_BREAK, O_CONT,
        O_CD, O_UMASK, O_VARS, O_READ, O_SOURCE, O_JOBS, O_WAIT,
        O_FG, O_BG, O_EXEC, O_WHENCE, O_GETOPTS, O_TRAP, O_LOCAL
};
#define OP2(a,b) ((kword_t)(a)|((kword_t)(b)<<9U))
#define OP3(a,b,c) (OP2(a,b)|((kword_t)(c)<<18U))
#define OP4(a,b,c,d) (OP3(a,b,c)|((kword_t)(d)<<27U))

static int
dsh_operations_v212(struct dsh_state *st,unsigned int argc,
    kword_t **argv,int builtin,struct dsh_s6 *name)
{
        /* Same order as dsh_builtin_id; no language opcode is exposed. */
        static const kword_t recipes[] = {
                OP4(O_MAX2,O_STATUS,O_NUMBER,O_EXIT), /* EXIT */
                O_CD, O_VARS, O_VARS, O_UMASK,
                OP4(O_MAX2,O_ONE,O_NUMBER,O_SHIFT),
                O_READ, O_SOURCE, O_SOURCE,
                OP4(O_CALL,O_STATUS,O_NUMBER,O_RETURN),
                O_JOBS,O_WAIT,O_FG,O_BG,O_VARS,O_EXEC,O_WHENCE,
                O_VARS,O_BAD,O_GETOPTS,
                OP4(O_MAX2,O_ONE,O_NUMBER,O_BREAK),
                OP4(O_MAX2,O_ONE,O_NUMBER,O_CONT),
                O_TRAP,O_LOCAL
        };
        kword_t pc;
        unsigned int code=0;
        if (builtin<0) return -1;
        if ((unsigned int)builtin>=sizeof(recipes)/sizeof(recipes[0]))
                return -1;
        pc=recipes[builtin];
        while(pc) {
                unsigned int op=(unsigned int)(pc&0777U);
                pc>>=9U;
                switch(op) {
                case O_MAX2: if(argc>2U) return 2; break;
                case O_STATUS: code=st->status; break;
                case O_ONE: code=1; break;
                case O_NUMBER:
                        if(argc==2U && dsh_parse_uint(argv[1],0U,&code))
                                return 2;
                        break;
                case O_CALL:
                        if(!st->call_depth || argc>2U) return 2;
                        break;
                case O_EXIT:
                        st->exit_requested=1;
                        st->exit_status=code&0377U;
                        return 0;
                case O_RETURN:
                        st->return_requested=1;
                        st->return_status=code&0377U;
                        return (int)st->return_status;
                case O_SHIFT:
                        if(code>st->argc) return 1;
                        if(code) {st->counted_args+=code;st->argc-=code;}
                        return 0;
                case O_BREAK: case O_CONT:
                        if(!code || code>dsh_loop_depth) return 2;
                        dsh_loop_request=op==O_BREAK?(int)code:-(int)code;
                        return 0;
                case O_CD: return argc!=2U || dsys_chdir(argv[1])!=0;
                case O_UMASK: return dsh_umask_v212(argc,argv);
                case O_VARS: return dsh_builtin_variables_v201(st,argc,argv,builtin);
                case O_READ: return dsh_read_builtin(st,argc,argv);
                case O_SOURCE: return dsh_builtin_source(st,argc,argv);
                case O_JOBS: return dsh_builtin_jobs(st,argc);
                case O_WAIT: return dsh_builtin_wait(st,argc,argv);
                case O_FG: return dsh_builtin_fg(st,argc,argv);
                case O_BG: return dsh_builtin_bg(st,argc,argv);
                case O_EXEC: return dsh_exec_replace(st,argc,argv,name);
                case O_WHENCE: return dsh_whence(st,argc,argv);
                case O_GETOPTS: return dsh_getopts(st,argc,argv);
                case O_TRAP: return dsh_trap_set(st,argc,argv);
                case O_LOCAL: return dsh_local_set(st,argc,argv);
                default: return -1;
                }
        }
        return -1;
}

'''
elif variant == 'fused':
    replacement = common + umask + r'''
/* One compact micro-operation per builtin. Low five bits select
 * the native leaf; the upper four encode numeric admission/defaults.
 * Four descriptors fit in one 36-bit word. No dispatch loop. */
enum dsh_op_v212 {
        O_BAD=0,O_EXIT,O_RETURN,O_SHIFT,O_BREAK,O_CONT,O_CD,O_UMASK,
        O_VARS,O_READ,O_SOURCE,O_JOBS,O_WAIT,O_FG,O_BG,O_EXEC,
        O_WHENCE,O_GETOPTS,O_TRAP,O_LOCAL
};
#define NUM 040U
#define STATUS 0100U
#define CALL 0200U
#define PACK(a,b,c,d) ((kword_t)(a)|((kword_t)(b)<<9U)| \
    ((kword_t)(c)<<18U)|((kword_t)(d)<<27U))

static int
dsh_operations_v212(struct dsh_state *st,unsigned int argc,
    kword_t **argv,int builtin,struct dsh_s6 *name)
{
        static const kword_t descriptors[] = {
                PACK(O_EXIT|NUM|STATUS,O_CD,O_VARS,O_VARS),
                PACK(O_UMASK,O_SHIFT|NUM,O_READ,O_SOURCE),
                PACK(O_SOURCE,O_RETURN|NUM|STATUS|CALL,O_JOBS,O_WAIT),
                PACK(O_FG,O_BG,O_VARS,O_EXEC),
                PACK(O_WHENCE,O_VARS,O_BAD,O_GETOPTS),
                PACK(O_BREAK|NUM,O_CONT|NUM,O_TRAP,O_LOCAL)
        };
        unsigned int op,code=0;
        if(builtin<0 || builtin>=24) return -1;
        op=(unsigned int)((descriptors[builtin/4] >>
            ((builtin&3)*9))&0777U);
        if(op&NUM) {
                if(argc>2U || ((op&CALL) && !st->call_depth)) return 2;
                code=(op&STATUS)?st->status:1U;
                if(argc==2U && dsh_parse_uint(argv[1],0U,&code)) return 2;
        }
        switch(op&037U) {
        case O_EXIT:
                st->exit_requested=1;
                st->exit_status=code&0377U;
                return 0;
        case O_RETURN:
                st->return_requested=1;
                st->return_status=code&0377U;
                return (int)st->return_status;
        case O_SHIFT:
                if(code>st->argc) return 1;
                if(code) {st->counted_args+=code;st->argc-=code;}
                return 0;
        case O_BREAK: case O_CONT:
                if(!code || code>dsh_loop_depth) return 2;
                dsh_loop_request=(op&037U)==O_BREAK?(int)code:-(int)code;
                return 0;
        case O_CD: return argc!=2U || dsys_chdir(argv[1])!=0;
        case O_UMASK: return dsh_umask_v212(argc,argv);
        case O_VARS: return dsh_builtin_variables_v201(st,argc,argv,builtin);
        case O_READ: return dsh_read_builtin(st,argc,argv);
        case O_SOURCE: return dsh_builtin_source(st,argc,argv);
        case O_JOBS: return dsh_builtin_jobs(st,argc);
        case O_WAIT: return dsh_builtin_wait(st,argc,argv);
        case O_FG: return dsh_builtin_fg(st,argc,argv);
        case O_BG: return dsh_builtin_bg(st,argc,argv);
        case O_EXEC: return dsh_exec_replace(st,argc,argv,name);
        case O_WHENCE: return dsh_whence(st,argc,argv);
        case O_GETOPTS: return dsh_getopts(st,argc,argv);
        case O_TRAP: return dsh_trap_set(st,argc,argv);
        case O_LOCAL: return dsh_local_set(st,argc,argv);
        default: return -1;
        }
}

'''
else:
    replacement = common + umask + r'''
/* Control experiment: share numeric admission without an instruction
 * stream. Same native terminal operations as the interpreter. */
static int
dsh_operations_v212(struct dsh_state *st,unsigned int argc,
    kword_t **argv,int builtin,struct dsh_s6 *name)
{
        unsigned int code;
        switch(builtin) {
        case DSH_BI_EXIT: case DSH_BI_RETURN: case DSH_BI_SHIFT:
        case DSH_BI_BREAK: case DSH_BI_CONTINUE:
                if(argc>2U || (builtin==DSH_BI_RETURN && !st->call_depth))
                        return 2;
                code=(builtin==DSH_BI_EXIT || builtin==DSH_BI_RETURN)?
                    st->status:1U;
                if(argc==2U && dsh_parse_uint(argv[1],0U,&code)) return 2;
                if(builtin==DSH_BI_EXIT) {
                        st->exit_requested=1;
                        st->exit_status=code&0377U;
                        return 0;
                }
                if(builtin==DSH_BI_RETURN) {
                        st->return_requested=1;
                        st->return_status=code&0377U;
                        return (int)st->return_status;
                }
                if(builtin==DSH_BI_SHIFT) {
                        if(code>st->argc) return 1;
                        if(code) {st->counted_args+=code;st->argc-=code;}
                        return 0;
                }
                if(!code || code>dsh_loop_depth) return 2;
                dsh_loop_request=builtin==DSH_BI_BREAK?(int)code:-(int)code;
                return 0;
        case DSH_BI_CD: return argc!=2U || dsys_chdir(argv[1])!=0;
        case DSH_BI_UMASK: return dsh_umask_v212(argc,argv);
        case DSH_BI_UNSET: case DSH_BI_EXPORT:
        case DSH_BI_ALIAS: case DSH_BI_UNALIAS:
                return dsh_builtin_variables_v201(st,argc,argv,builtin);
        case DSH_BI_READ: return dsh_read_builtin(st,argc,argv);
        case DSH_BI_SOURCE: case DSH_BI_DOT: return dsh_builtin_source(st,argc,argv);
        case DSH_BI_JOBS: return dsh_builtin_jobs(st,argc);
        case DSH_BI_WAIT: return dsh_builtin_wait(st,argc,argv);
        case DSH_BI_FG: return dsh_builtin_fg(st,argc,argv);
        case DSH_BI_BG: return dsh_builtin_bg(st,argc,argv);
        case DSH_BI_EXEC: return dsh_exec_replace(st,argc,argv,name);
        case DSH_BI_WHENCE: return dsh_whence(st,argc,argv);
        case DSH_BI_GETOPTS: return dsh_getopts(st,argc,argv);
        case DSH_BI_TRAP: return dsh_trap_set(st,argc,argv);
        case DSH_BI_LOCAL: return dsh_local_set(st,argc,argv);
        default: return -1;
        }
}

'''
s = s[:a] + replacement + s[b:]
a = s.index('                        else if (builtin == DSH_BI_EXEC)',s.index('static int\ndsh_exec_simple_expanded('))
b = s.index('\n                }',a)
s = s[:a] + '''                        else
                                rc=dsh_operations_v212(st,argc,argv,builtin,&name);''' + s[b:]
p.write_text(s)
