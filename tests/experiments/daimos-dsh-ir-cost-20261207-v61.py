#!/usr/bin/env python3
"""Compare isolated native code sizes without accepting a new shell.
Input is the retained V60 generated executor, not a production source.
"""
from pathlib import Path
import sys, subprocess, shlex, struct, re
src, out, repo, log = map(Path, sys.argv[1:])
s=src.read_text()
a=s.index('        children = 0U;\n        early = 0U;')
b=s.index('        pos = pc+1U;',a)
# shape: child count in low two bits, early bit 2, min argc bit 3,
# exact argc-one bit 4, valid bit 5. SIMPLE has its existing checks.
shape=[32,40,34,34,34,34,33,35,45,34,34,33,0,61,61,46,33]
table='''        static const unsigned int shape[] = {
                '''+', '.join(map(str,shape))+'''
        };
        unsigned int layout;
        if (type >= sizeof(shape)/sizeof(shape[0]))
                return -1;
        layout = shape[type];
        if (!layout || argc > DSH_MAX_ARGS ||
            ((type == DSH_N_CASE_ARM) != (arm != 0U)))
                return -1;
        children = layout & 3U;
        early = layout & 4U;
        if ((layout & 16U) && argc != 1U)
                return -1;
        if ((layout & 8U) ? !argc : argc != 0U)
                return -1;
        if (type == DSH_N_SIMPLE) {
                if ((flags & ~(017U|(037U<<DSH_SUBST_SHIFT))) ||
                    ((flags & DSH_REDIR_APPEND) && !(flags & DSH_REDIR_OUT)) ||
                    ((flags & DSH_SUBST_ARG) ?
                     DSH_SUBST_INDEX(flags) >= argc : DSH_SUBST_INDEX(flags) != 0U) ||
                    (h >> 23U))
                        return -1;
                argc += (flags & DSH_REDIR_IN) != 0U;
                argc += (flags & DSH_REDIR_OUT) != 0U;
        } else if (type == DSH_N_IF) {
                if (h >> 35U) return -1;
        } else if (h >> (10U+10U*children))
                return -1;
'''
v=s[:a]+table+s[b:]
# Identical semantics: layout decoded from three packed SIXBIT words.
packed=[]
for i in range(0,len(shape),6):
    packed.append(sum(x<<(30-6*j) for j,x in enumerate(shape[i:i+6])))
t=table.replace('static const unsigned int shape[]','static const kword_t shape[]')
t=t.replace(', '.join(map(str,shape)),', '.join(oct(x).replace('0o','0')+'UL' for x in packed))
t=t.replace('type >= sizeof(shape)/sizeof(shape[0])','type >= 17U')
t=t.replace('layout = shape[type];','layout = (unsigned int)((shape[type/6U] >> (30U-6U*(type%6U))) & 077UL);')
# Reduce repeated child-link extraction on the BG/IF paths without
# changing format or worker validation.
u=s.replace('''                                if (ir58_child(nodes,n,2U) == DSH_NONE)
                                        return 0;
                                node = ir58_child(nodes,n,2U);''','''                                node = ir58_child(nodes,n,2U);
                                if (node == DSH_NONE)
                                        return 0;''')
u=u.replace('''                        if (IR57_TYPE(nodes[ir58_child(nodes,n,0U)]) == DSH_N_PIPE ||
                            IR57_TYPE(nodes[ir58_child(nodes,n,0U)]) == DSH_N_SIMPLE)
                                return dsh_exec_pipeline(st, nodes, ir58_child(nodes,n,0U), 1);
                        if (IR57_TYPE(nodes[ir58_child(nodes,n,0U)]) == DSH_N_GROUP)
                                return dsh_exec_background_group(st, nodes,
                                    &nodes[ir58_child(nodes,n,0U)]);''','''                        node = ir58_child(nodes,n,0U);
                        n = nodes+node;
                        if (IR57_TYPE(*n) == DSH_N_PIPE ||
                            IR57_TYPE(*n) == DSH_N_SIMPLE)
                                return dsh_exec_pipeline(st, nodes, node, 1);
                        if (IR57_TYPE(*n) == DSH_N_GROUP)
                                return dsh_exec_background_group(st, nodes,n);''')
line=next(l for l in log.read_text().splitlines() if ' -S dsh/dsh_exec.c ' in l)
for name,source in [('control',s),('shape-table',v),('shape-packed',s[:a]+t+s[b:]),('cached-links',u)]:
    p=out/(name+'-v61.c');p.write_text(source)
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
