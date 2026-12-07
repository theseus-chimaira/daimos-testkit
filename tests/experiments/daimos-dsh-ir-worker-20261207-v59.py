#!/usr/bin/env python3
"""Private binary worker experiment, based on the single-IR V58 build.
No production sources or public kernel interfaces are changed.
"""
from pathlib import Path
import subprocess,sys
repo,out=map(Path,sys.argv[1:])
here=Path(__file__).resolve().parent
src=repo/'userland/dsh'
subprocess.run([sys.executable,str(here/'daimos-dsh-ir-integrate-20261207-v58.py'),str(repo),str(out)],check=True)
p=out/'dsh_exec-v58.c'
s=p.read_text()
a=s.index('struct dsh_emit {')
b=s.index('static int\ndsh_s6_from_text(',a)
s=s[:a]+s[b:]
a=s.index('static int\ndsh_exec_background_group(')
b=s.index('static int\ndsh_exec_pipeline(',a)
codec=(here/'daimos-dsh-ir-wire-20261207-v59.c').read_text()
s=s[:a]+codec+'''
/* Short transfers are normal for a word pipe. Require EOF after
 * exactly one complete body before executing any instruction. */
static int
ir59_transfer(int fd,kword_t *p,unsigned int words,int writing)
{
        int n;
        while(words) {
                n=writing ? dsys_write_words(fd,p,words) :
                    dsys_read_words(fd,p,words);
                if(n<=0 || (unsigned int)n>words)
                        return -1;
                p+=n;
                words-=(unsigned int)n;
        }
        return 0;
}

int
dsh_ir_worker_v59(struct dsh_state *st)
{
        kword_t header[2], extra, *body;
        unsigned int words, root, used;
        int rc=DSH_ERROR;

        if(ir59_transfer(0,header,2U,0) ||
            header[0]<2UL || header[0]>IR59_MAX_WORDS ||
            header[1]==0UL || header[1]>=header[0])
                return DSH_ERROR;
        words=(unsigned int)header[0];
        root=(unsigned int)header[1];
        body=dsh_heap_alloc(words);
        if(!body)
                return DSH_ERROR;
        body[0]=words;
        if(!ir59_transfer(0,body+1U,words-1U,0) &&
            dsys_read_words(0,&extra,1U)==0 &&
            !ir59_validate(body,words,root,&used)) {
                dsh_nodes_active=used;
                rc=dsh_exec_node(st,body,root);
                dsh_nodes_active=0U;
        }
        dsh_heap_free(body);
        return rc;
}

static int
dsh_exec_background_group(struct dsh_state *st,const kword_t *nodes,
    const kword_t *group)
{
        struct dsh_s6 label;
        kword_t pair, header[2];
        unsigned int root,low=01777U,high=0U,used=0U;
        int read_fd,write_fd,pid,rc;

        if(dsh_s6_from_text(&label,"BEGIN")!=0)
                return DSH_ERROR;
        root=ir58_child(nodes,group,0U);
        ir58_extent(nodes,root,&low,&high,&used);
        header[0]=high-low+1U;
        header[1]=root-low+1U;
        pair=dsys_pipe();
        if(pair==(kword_t)-1)
                return DSH_ERROR;
        read_fd=(int)((pair>>18U)&0777777UL);
        write_fd=(int)(pair&0777777UL);
        rc=dsh_launch_worker(st,0,read_fd,1,&pid);
        (void)dsys_close(read_fd);
        if(rc!=0) {
                (void)dsys_close(write_fd);
                return rc;
        }
        rc=ir59_transfer(write_fd,header,2U,1);
        if(!rc)
                rc=ir59_transfer(write_fd,(kword_t *)(nodes+low),
                    high-low,1);
        (void)dsys_close(write_fd);
        if(rc!=0) {
                dsh_cancel_group(st,(unsigned int)pid,(unsigned int)pid,1U);
                return DSH_ERROR;
        }
        return dsh_publish_background(st,(unsigned int)pid,
            (unsigned int)pid,1U,&label);
}

'''+s[b:]
# Reserve version-specific private startup mode. Existing capture stays.
def sixword(t):
    return sum((ord(c)-32)<<(30-6*i) for i,c in enumerate(t))
flag='-IR-V59'
rec=', '.join([str(len(flag))+'UL']+[oct(sixword(flag[i:i+6])).replace('0o','0')+'UL' for i in range(0,len(flag),6)])
s=s.replace('        kword_t *argv[3];\n\n        argv[0] = identity;', '        static kword_t wire[] = { '+rec+' };\n        kword_t *argv[3];\n\n        argv[0] = identity;\n        argv[1] = wire;',1)
s=s.replace('command != 0 ? 3U : 1U,','command != 0 ? 3U : 2U,',1)
p.write_text(s)
# The private copies shadow quoted includes inside the generated stages.
h=(src/'dsh_init.h').read_text().replace('#define DSH_START_FILE    3','#define DSH_START_FILE    3\n#define DSH_START_IR59    4\nint dsh_ir_worker_v59(struct dsh_state *st);')
(out/'dsh_init.h').write_text(h)
s=(src/'dsh_init.c').read_text()
s=s.replace('                if (dsh_s6_eq_text(&plan->path, "-L")) {','''                if (dsh_s6_eq_text(&plan->path, "-IR-V59")) {
                        if (argc != 2)
                                return DSH_ERROR;
                        plan->mode = DSH_START_IR59;
                        return DSH_OK;
                } else if (dsh_s6_eq_text(&plan->path, "-L")) {''')
s=s.replace('        first = 3U;', '        first = plan->mode == DSH_START_IR59 ? 2U : 3U;')
(out/'dsh_init.c').write_text(s)
s=(src/'dsh.c').read_text()
s=s.replace('        if (plan.mode == DSH_START_COMMAND', '''        if (plan.mode == DSH_START_IR59) {
                rc = dsh_ir_worker_v59(&dsh_main_state);
                return dsh_main_state.exit_requested ?
                    (int)dsh_main_state.exit_status : rc;
        }
        if (plan.mode == DSH_START_COMMAND''')
(out/'dsh-v59.c').write_text(s)
