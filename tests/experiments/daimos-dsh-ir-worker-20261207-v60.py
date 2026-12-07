#!/usr/bin/env python3
"""Correct the V59 worker's record boundaries; share validated extents.
The original V59 experiment remains reproducible."""
from pathlib import Path
import subprocess,sys
repo,out=map(Path,sys.argv[1:])
here=Path(__file__).resolve().parent
subprocess.run([sys.executable,str(here/'daimos-dsh-ir-worker-20261207-v59.py'),str(repo),str(out)],check=True)
p=out/'dsh_exec-v58.c'
s=p.read_text()
a=s.index('/* The grammar emits each subtree')
b=s.index('static int\ndsh_define_function(',a)
s=s[:a]+'''/* Both stored functions and worker frames use the bounded extent
 * checker. Stored word zero holds length in its low ten bits and
 * the relocated root above them. Parser bodies hold just length. */
static int ir60_extent(const kword_t *body,unsigned int root,
    unsigned int *low,unsigned int *high,unsigned int *used);

'''+s[b:]
s=s.replace('        low = 01777U;\n        high = needed = 0U;\n        ir58_extent(nodes,root,&low,&high,&needed);','''        if (ir60_extent(nodes,root,&low,&high,&needed))
                return DSH_ERROR;''')
s=s.replace('body[0] = root-low+1U;', 'body[0] = words | ((kword_t)(root-low+1U)<<10U);')
s=s.replace("Word zero holds the stored function's root, not its length.", "Word zero holds the slice length and relocated root.")
s=s.replace('(unsigned int)fn->nodes[0]', '(unsigned int)(fn->nodes[0]>>10U)')
a=s.index('int\nir59_validate(');b=s.index('/* Short transfers',a)
s=s[:a]+'''static int
ir60_extent(const kword_t *body,unsigned int root,
    unsigned int *low,unsigned int *high,unsigned int *used)
{
        struct ir59_check c;
        c.body=body;
        c.words=(unsigned int)(body[0]&01777UL);
        c.nodes=c.records=0U;
        if(c.words<2U || c.words>IR59_MAX_WORDS ||
            ir59_node(&c,root,0U,low,high))
                return -1;
        *used=c.nodes;
        return 0;
}

/* Source workers previously evaluated top-level LIST elements as
 * separate source records. Preserve that active-node accounting;
 * compound children still execute as a whole. Validate the complete
 * received body before running any record. */
static int
ir60_run_records(struct dsh_state *st,const kword_t *body,unsigned int root)
{
        unsigned int low,high,used;
        int rc;
        while(IR57_TYPE(body[root])==DSH_N_LIST) {
                rc=ir60_run_records(st,body,ir58_child(body,body+root,0U));
                if(st->exit_requested)
                        return rc;
                root=ir58_child(body,body+root,1U);
        }
        if(ir60_extent(body,root,&low,&high,&used))
                return DSH_ERROR;
        dsh_nodes_active=used;
        rc=dsh_exec_node(st,body,root);
        dsh_nodes_active=0U;
        return rc;
}

'''+s[b:]
s=s.replace('unsigned int words, root, used;', 'unsigned int words, root, used, low, high;')
s=s.replace('!ir59_validate(body,words,root,&used)) {\n                dsh_nodes_active=used;\n                rc=dsh_exec_node(st,body,root);\n                dsh_nodes_active=0U;\n        }','!ir60_extent(body,root,&low,&high,&used) &&\n            low==1U && high==words)\n                rc=ir60_run_records(st,body,root);')
s=s.replace('unsigned int root,low=01777U,high=0U,used=0U;', 'unsigned int root,low,high,used;')
s=s.replace('        ir58_extent(nodes,root,&low,&high,&used);','        if(ir60_extent(nodes,root,&low,&high,&used))\n                return DSH_ERROR;')
assert 'ir58_extent' not in s and 'ir59_validate(' not in s
p.write_text(s)
