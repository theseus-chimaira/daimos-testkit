#!/usr/bin/env python3
"""Compare the postfix executor with header-pointer-only interfaces.
The input is the private index-based V62 executor. Size experiment only.
"""
from pathlib import Path
import sys,shlex,subprocess,struct,re
source,out,repo,log=map(Path,sys.argv[1:])
here=Path(__file__).resolve().parent
s=source.read_text()
a=s.index('/* Trusted postfix bodies');b=s.index('static const kword_t *\nir58_arg(',a)
s=s[:a]+s[b:]
# DEF and stored calls no longer need a body-base parameter.
s=s.replace('dsh_define_function(struct dsh_state *st, const kword_t *nodes,\n    const kword_t *n)', 'dsh_define_function(struct dsh_state *st,const kword_t *n)')
s=s.replace('unsigned int needed, root, words, name_words;\n        const kword_t *start;', 'unsigned int needed, words, name_words;\n        const kword_t *start,*root;')
s=s.replace('ir58_child(nodes,n,0U) == DSH_NONE','!pf62_child(n,0U)',1)
s=s.replace('''        root = ir58_child(nodes,n,0U);
        needed=PF62_COUNT(nodes[root]);
        words=PF62_SPAN(nodes[root]);
        start=nodes+root+1U-words;''','''        root=pf62_child(n,0U);
        needed=PF62_COUNT(*root);
        words=PF62_SPAN(*root);
        start=PF62_START(root);''',1)
s=s.replace('dsh_exec_node(st, fn->nodes, (unsigned int)(fn->name-fn->nodes)-1U)', 'dsh_exec_node(st,fn->name-1U)')
# Pipeline stage pointers occupy one native word just as old indices did.
s=s.replace('dsh_pipeline_collect(const kword_t *nodes, unsigned int node,\n    unsigned int *stages, unsigned int *countp)\n{\n        const kword_t *n;\n\n        n = &nodes[node];',
    'dsh_pipeline_collect(const kword_t *n,const kword_t **stages,unsigned int *countp)\n{')
s=s.replace('dsh_pipeline_collect(nodes, ir58_child(nodes,n,0U), stages, countp)', 'dsh_pipeline_collect(pf62_child(n,0U),stages,countp)').replace('dsh_pipeline_collect(nodes, ir58_child(nodes,n,1U), stages, countp)', 'dsh_pipeline_collect(pf62_child(n,1U),stages,countp)')
s=s.replace('stages[(*countp)++] = node;', 'stages[(*countp)++] = n;')
s=s.replace('dsh_pipeline_label(const kword_t *nodes, const unsigned int *stages,', 'dsh_pipeline_label(const kword_t *const *stages,')
s=s.replace('PF62_START(nodes+stages[i])','PF62_START(stages[i])')
s=s.replace('dsh_exec_pipeline(struct dsh_state *st, const kword_t *nodes,\n    unsigned int root, int background)', 'dsh_exec_pipeline(struct dsh_state *st,const kword_t *root,int background)')
s=s.replace('unsigned int stages[DSH_PIPE_MAX_STAGES];','const kword_t *stages[DSH_PIPE_MAX_STAGES];')
s=s.replace('dsh_pipeline_collect(nodes, root, stages, &count)','dsh_pipeline_collect(root,stages,&count)').replace('dsh_pipeline_label(nodes, stages, count, &label)','dsh_pipeline_label(stages,count,&label)').replace('&nodes[stages[i]]','stages[i]')
# Worker record traversal and sending.
s=s.replace('ir60_run_records(struct dsh_state *st,const kword_t *body,unsigned int root)', 'ir60_run_records(struct dsh_state *st,const kword_t *root)')
s=s.replace('PF62_TYPE(body[root])','PF62_TYPE(*root)').replace('ir60_run_records(st,body,ir58_child(body,body+root,0U))','ir60_run_records(st,pf62_child(root,0U))').replace('ir58_child(body,body+root,1U)','pf62_child(root,1U)').replace('PF62_COUNT(body[root])','PF62_COUNT(*root)').replace('dsh_exec_node(st,body,root);','dsh_exec_node(st,root);',1)
s=s.replace('ir60_run_records(st,body,words-1U)','ir60_run_records(st,body+words-1U)')
s=s.replace('dsh_exec_background_group(struct dsh_state *st,const kword_t *nodes,\n    const kword_t *group)', 'dsh_exec_background_group(struct dsh_state *st,const kword_t *group)')
a=s.index('static int\ndsh_exec_background_group(');b=s.index('static int\ndsh_exec_pipeline(',a)
t=s[a:b].replace('unsigned int root;','const kword_t *root;').replace('root=ir58_child(nodes,group,0U);','root=pf62_child(group,0U);').replace('PF62_SPAN(nodes[root])','PF62_SPAN(*root)').replace('PF62_START(nodes+root)','PF62_START(root)')
s=s[:a]+t+s[b:]
# Control-flow consumers take the root pointer.
s=s.replace('const kword_t *nodes, unsigned int node);','const kword_t *n);',1)
s=s.replace('dsh_exec_loop(struct dsh_state *st, const kword_t *nodes,\n    const kword_t *n, int until)','dsh_exec_loop(struct dsh_state *st,const kword_t *n,int until)')
s=s.replace('dsh_exec_for(struct dsh_state *st, const kword_t *nodes,\n    const kword_t *n)','dsh_exec_for(struct dsh_state *st,const kword_t *n)')
s=s.replace('dsh_exec_node(st, nodes, ir58_child(nodes,n,0U))','dsh_exec_node(st,pf62_child(n,0U))').replace('dsh_exec_node(st, nodes, ir58_child(nodes,n,1U))','dsh_exec_node(st,pf62_child(n,1U))')
# CASE reports failure separately from the nullable selected body.
a=s.index('/* Return the selected arm');b=s.index('/* Tail transitions',a)
t=s[a:b].replace('/* Return the selected arm\'s body, DSH_NONE for no match, or -1 on\n * expansion failure.', '/* Return selected body through out, null for no match; -1 on\n * expansion failure.')
t=t.replace('dsh_case_select(struct dsh_state *st, const kword_t *nodes,\n    const kword_t *n)','dsh_case_select(struct dsh_state *st,const kword_t *n,const kword_t **out)')
t=t.replace('unsigned int arm, i;', 'const kword_t *arm;\n        unsigned int i;').replace('arm = ir58_child(nodes,n,0U);','arm = pf62_child(n,0U);').replace('while (arm != DSH_NONE)','while (arm)').replace('a = &nodes[arm];','a = arm;')
t=t.replace('''                        if (dsh_wild_match(&value, &pattern,
                            &pattern_quote))
                                return (int)ir58_child(nodes,a,0U);''','''                        if (dsh_wild_match(&value,&pattern,&pattern_quote)) {
                                *out=pf62_child(a,0U);
                                return 0;
                        }''').replace('arm = ir58_child(nodes,a,1U);','arm = pf62_child(a,1U);').replace('return (int)DSH_NONE;','*out=0;\n        return 0;')
s=s[:a]+t+s[b:]
a=s.index('static int\ndsh_exec_node_raw(');b=s.index('static int\ndsh_script_depth(',a)
t=s[a:b].replace('const kword_t *nodes,\n    unsigned int node)','const kword_t *n)').replace('        const kword_t *n;\n','',1).replace('if (node == DSH_NONE)','if (!n)').replace('                n = &nodes[node];\n','')
t=t.replace('''                                if (ir58_child(nodes,n,2U) == DSH_NONE)
                                        return 0;
                                node = ir58_child(nodes,n,2U);
                        } else
                                node = ir58_child(nodes,n,1U);''','''                                n=pf62_child(n,2U);
                                if(!n)return 0;
                        } else
                                n=pf62_child(n,1U);''')
t=t.replace('dsh_exec_for(st, nodes, n)','dsh_exec_for(st,n)').replace('dsh_exec_loop(st, nodes, n,','dsh_exec_loop(st,n,')
t=t.replace('''                        status = dsh_case_select(st, nodes, n);
                        if (status < 0)
                                return DSH_ERROR;
                        if ((unsigned int)status == DSH_NONE)
                                return 0;
                        node = (unsigned int)status;''','''                        if(dsh_case_select(st,n,&n))
                                return DSH_ERROR;
                        if(!n)return 0;''')
t=t.replace('node = ir58_child(nodes,n,0U);','n=pf62_child(n,0U);').replace('dsh_exec_pipeline(st, nodes, node, 0)','dsh_exec_pipeline(st,n,0)')
a1=t.index('                case DSH_N_BG:');b1=t.index('                case DSH_N_DEF:',a1)
t=t[:a1]+'''                case DSH_N_BG:
                        n=pf62_child(n,0U);
                        if(PF62_TYPE(*n)==DSH_N_PIPE || PF62_TYPE(*n)==DSH_N_SIMPLE)
                                return dsh_exec_pipeline(st,n,1);
                        if(PF62_TYPE(*n)==DSH_N_GROUP)
                                return dsh_exec_background_group(st,n);
                        return 126;
'''+t[b1:]
t=t.replace('dsh_define_function(st, nodes, n)','dsh_define_function(st,n)').replace('dsh_exec_node_raw(st, nodes, node)','dsh_exec_node_raw(st,n)')
s=s[:a]+t+s[b:]
s=s.replace('dsh_exec_node(st,body,root);','dsh_exec_node(st,body+root);')
assert 'ir58_child' not in s
p=out/'executor-pointer-v62.c'
with p.open('x') as f:f.write(s)
line=next(l for l in log.read_text().splitlines() if ' -S dsh/dsh_exec.c ' in l)
args=shlex.split(line)
args[args.index('-S')+1]=str(p)
asm=p.with_suffix('.s')
args[args.index('-o')+1]=str(asm)
args[1:1]=['-I'+str(repo/'userland/dsh'),'-I'+str(here)]
subprocess.run(args,cwd=repo/'userland',check=True)
obj=asm.with_suffix('.dobj')
subprocess.run(['das','-F','-C','-L',str(p.with_suffix('.labels')),'-O',str(obj),str(asm)],check=True)
h=struct.unpack('<5Q',obj.read_bytes()[:40])
print('V62 pointer executor TEXT',h[1]>>18,'DATA',h[1]&0o777777,'BSS',h[2]>>18)
