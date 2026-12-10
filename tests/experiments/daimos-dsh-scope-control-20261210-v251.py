#!/usr/bin/env python3
"""Compare shared argument scopes, iteration driver and OPTIND publication."""
from pathlib import Path
import shutil,sys
src,dst=map(Path,sys.argv[1:3]); v=sys.argv[3]
assert v in ('scope','loop','optind','reset','all','selected')
shutil.copytree(src,dst,symlinks=True)
p=dst/'userland/dsh/dsh_exec.c';s=p.read_text()
if v in ('scope','all'):
    a=s.index('static int\ndsh_exec_function(')
    s=s[:a]+'''/* SOURCE and functions share the borrowed positional view and the
 * loop boundary. The owner retains all argument storage during the call. */
struct dsh_argument_scope_v251 {
        kword_t **args;
        unsigned int argc,depth;
};
static void
dsh_argument_enter_v251(struct dsh_state *st,struct dsh_argument_scope_v251 *save,
    unsigned int argc,kword_t **args)
{
        save->args=st->counted_args;
        save->argc=st->argc;
        save->depth=dsh_loop_depth;
        if(args) {st->counted_args=args;st->argc=argc;}
        dsh_loop_depth=0U;
}
static void
dsh_argument_leave_v251(struct dsh_state *st,const struct dsh_argument_scope_v251 *save)
{
        dsh_loop_depth=save->depth;
        st->counted_args=save->args;
        st->argc=save->argc;
}

'''+s[a:]
    a=s.index('static int\ndsh_exec_function(');b=s.index('#define DSH_WAIT_INTERRUPTED',a);t=s[a:b]
    t=t.replace('        kword_t **saved_counted;\n        unsigned int saved_argc;','        struct dsh_argument_scope_v251 args;').replace('        unsigned int saved_depth;\n','')
    start=t.index('        saved_argc = st->argc;');end=t.index('        frame.used = 0U;',start)
    t=t[:start]+'''        dsh_argument_enter_v251(st,&args,argc-1U,argv+1U);
'''+t[end:]
    t=t.replace('        saved_depth = dsh_loop_depth;\n        dsh_loop_depth = 0U;\n','').replace('        dsh_loop_depth = saved_depth;\n','')
    t=t.replace('        st->counted_args = saved_counted;\n        st->argc = saved_argc;','        dsh_argument_leave_v251(st,&args);')
    s=s[:a]+t+s[b:]
    a=s.index('static int\ndsh_builtin_source(');b=s.index('/* Keep stable slot indices',a)
    s=s[:a]+'''static int
dsh_builtin_source(struct dsh_state *st, unsigned int argc,kword_t **argv)
{
        struct dsh_argument_scope_v251 args;
        int rc;
        if(argc<2U) return 2;
        dsh_argument_enter_v251(st,&args,argc-2U,argc>2U?argv+2U:0);
        rc=dsh_execute_counted_file(st,argv[1]);
        dsh_argument_leave_v251(st,&args);
        return rc;
}

'''+s[b:]
if v in ('loop','all','selected'):
    a=s.index('static int\ndsh_exec_loop(');b=s.index('/* Return selected body',a)
    s=s[:a]+'''/* FOR preparation has its own short-lived scratch; the common loop
 * driver does not retain expanded values while a body is running. */
static int
dsh_for_assign_v251(struct dsh_state *st,const kword_t *name,
    const kword_t *p)
{
        struct dsh_s6 key,value;
        (void)dsh_s6_from_counted(&key,name);
        return dsh_expand_record(st,p,&value,0) ||
            dsh_assign_var(st,&key,&value,0);
}
static int
dsh_exec_loop_v251(struct dsh_state *st,const kword_t *n,int type)
{
        const kword_t *name=0,*p=0,*body;
        unsigned int left=0U;
        int cond,flow,status=0;
        if(type==DSH_N_FOR) {
                name=ir58_arg(n,0U);
                p=ir58_arg(n,1U);
                left=PF62_ARGC(*n)-1U;
        }
        body=pf62_child(n,type==DSH_N_FOR?0U:1U);
        ++dsh_loop_depth;
        for(;;) {
                if(type==DSH_N_FOR) {
                        if(!left) break;
                        --left;
                        if(dsh_for_assign_v251(st,name,p)) {
                                status=DSH_ERROR;break;
                        }
                        p+=dsh_record_words(p);
                } else {
                        cond=dsh_exec_node(st,pf62_child(n,0U));
                        flow=dsh_loop_flow(st);
                        if(flow) {
                                status=cond;
                                if(flow<0) break;
                                continue;
                        }
                        if((type==DSH_N_WHILE && cond!=0) ||
                            (type==DSH_N_UNTIL && cond==0)) break;
                }
                status=dsh_exec_node(st,body);
                if(dsh_loop_flow(st)<0) break;
        }
        --dsh_loop_depth;
        return status;
}

'''+s[b:]
    old='''                case DSH_N_FOR:
                        status = dsh_exec_for(st, n);
                        goto done;
                case DSH_N_WHILE:
                case DSH_N_UNTIL:
                        status = dsh_exec_loop(st, n, type == DSH_N_UNTIL);'''
    assert s.count(old)==1;s=s.replace(old,'''                case DSH_N_FOR:
                case DSH_N_WHILE:
                case DSH_N_UNTIL:
                        status = dsh_exec_loop_v251(st,n,type);''')
if v in ('optind','all','selected'):
    a=s.index('int\ndsh_assign_var(');b=s.index('/* Adapt the borrowed shell',a)
    s=s[:a]+'''static int
dsh_var_publish_v251(const struct dsh_s6 *name,int rc)
{
        if(rc==0 && dsh_s6_eq_text(name,"OPTIND")) dsh_opt_offset=0U;
        return rc;
}
int
dsh_assign_var(struct dsh_state *st,const struct dsh_s6 *name,
    const struct dsh_s6 *value,int exported)
{
        return dsh_var_publish_v251(name,dsh_var_set(st,name,value,exported));
}
static int
dsh_unset_var(struct dsh_state *st,const struct dsh_s6 *name)
{
        return dsh_var_publish_v251(name,dsh_var_unset(st,name));
}

'''+s[b:]
if v in ('reset','all','selected'):
    # The script counters have only parser-local readers. Nested SOURCE
    # initializes its workspace before use and every parse resets them.
    old='''        script->tokens=0;
        script->ntokens=script->depth=script->words=0;
        dsh_nodes_active=base+used;'''
    assert s.count(old)==1;s=s.replace(old,'''        script->tokens=0;
        dsh_nodes_active=base+used;''')
p.write_text(s)
