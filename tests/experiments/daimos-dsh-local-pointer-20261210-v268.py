#!/usr/bin/env python3
"""Compare stable LOCAL slot pointers and direct packed function publication."""
from pathlib import Path
import shutil,sys
src,dst=map(Path,sys.argv[1:3]);v=sys.argv[3]
assert v in ('local','restore','both','function')
shutil.copytree(src,dst,symlinks=True)
p=dst/'userland/dsh/dsh_exec.c';s=p.read_text()
if v in ('local','both'):
    s=s.replace('struct dsh_local_save {\n        unsigned int slot;', 'struct dsh_local_save {\n        struct dsh_var *slot;')
    s=s.replace('var = &st->vars[save->slot];','var = save->slot;')
    a=s.index('static int\ndsh_local_set(');b=s.index('\n}',a)+2;t=s[a:b];t=t.replace('unsigned int i,slot;', 'unsigned int i;').replace('        slot=(unsigned int)(var-st->vars);\n','').replace('frame->saved[i].slot==slot','frame->saved[i].slot==var').replace('save->slot=slot;','save->slot=var;');s=s[:a]+t+s[b:]
    s=s.replace('dsh_local_restore(struct dsh_state *st, struct dsh_local_frame *frame)','dsh_local_restore(struct dsh_local_frame *frame)').replace('dsh_local_restore(st, &frame)','dsh_local_restore(&frame)')
if v in ('restore','both'):
    a=s.index('static void\ndsh_local_restore(');b=s.index('\n}',a)+2;t=s[a:b];t=t.replace('        while (frame->used != 0U) {\n                save = &frame->saved[--frame->used];','        unsigned int left=frame->used;\n        save=frame->saved+left;\n        while(left--) {\n                --save;');s=s[:a]+t+s[b:]
if v=='function':
    # The admitted IR name is plain or quote-tagged. Use the existing
    # packed copy, but normalize only its header before storing.
    a=s.index('static int\ndsh_define_function(');b=s.index('\n}',a)+2;t=s[a:b];t=t.replace('struct dsh_s6 name;', 'struct dsh_s6 name;\n        const kword_t *record;');t=t.replace('dsh_s6_from_counted(&name,ir58_arg(n,0))','!(record=ir58_arg(n,0)) ||\n            dsh_copy_range_v200(&name,record+1U,0U,DSH_RECORD_LEN(record))');s=s[:a]+t+s[b:]
p.write_text(s)
