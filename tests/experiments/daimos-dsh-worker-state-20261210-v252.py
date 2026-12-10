#!/usr/bin/env python3
"""Share alias slot publication and compact borrowed job labels."""
from pathlib import Path
import shutil,sys
src,dst=map(Path,sys.argv[1:3]); v=sys.argv[3]
assert v in ('alias','label','both')
shutil.copytree(src,dst,symlinks=True)
p=dst/'userland/dsh/dsh_exec.c';s=p.read_text()
if v in ('alias','both'):
    a=s.index('/* One authoritative builtin-name table')
    s=s[:a]+'''/* A new alias owns its fixed pair only after allocation succeeds.
 * Existing pairs can be replaced without allocating under pressure. */
static int
dsh_alias_publish_v252(kword_t **slot,const kword_t *name,const kword_t *value)
{
        if(!*slot) {
                *slot=dsh_heap_alloc(DSH_ALIAS_PAIR_WORDS);
                if(!*slot) return 1;
        }
        dsh_alias_store_v213(*slot,name,value);
        return 0;
}

'''+s[a:]
    old='''                st->aliases[i]=dsh_heap_alloc(DSH_ALIAS_PAIR_WORDS);
                if(!st->aliases[i]) return 1;
        }
        dsh_alias_store_v213(st->aliases[i],(const kword_t *)&name,
            (const kword_t *)&value);
        return 0;'''
    assert s.count(old)==1;s=s.replace(old,'''        }
        return dsh_alias_publish_v252(&st->aliases[i],(const kword_t *)&name,
            (const kword_t *)&value);''')
    q=dst/'userland/dsh/dsh_pipe_worker_v155.h';t=q.read_text()
    old='''                st->aliases[i]=dsh_heap_alloc(DSH_ALIAS_PAIR_WORDS);
                if(!st->aliases[i]) goto done;
                dsh_alias_store_v213(st->aliases[i],name,value);'''
    assert t.count(old)==1;q.write_text(t.replace(old,'''                if(dsh_alias_publish_v252(&st->aliases[i],name,value)) goto done;'''))
if v in ('label','both'):
    s=s.replace('const struct dsh_job_progress *progress,const struct dsh_s6 *command','const struct dsh_job_progress *progress,const kword_t *command')
    s=s.replace('unsigned int,unsigned int,const struct dsh_s6 *,int);','unsigned int,unsigned int,const kword_t *,int);')
    s=s.replace('1U,name,1);','1U,(const kword_t *)name,1);')
    s=s.replace('unsigned int last_pid,unsigned int count,const struct dsh_s6 *label,','unsigned int last_pid,unsigned int count,const kword_t *label,')
    s=s.replace('const struct dsh_s6 *label)','const kword_t *label)')
    old='''        job->label[0]=command?(command->len>6U?6U:command->len):0U;
        job->label[1]=command && command->len?command->words[0]:0;'''
    assert s.count(old)==1;s=s.replace(old,'''        /* A job label borrows only the admitted record's first word.
         * Preserve the old invalid-length/empty-label behavior. */
        job->label[0]=command?DSH_RECORD_LEN(command):0U;
        if(job->label[0]>DSH_S6_MAX_CHARS) job->label[0]=0U;
        if(job->label[0]>6U) job->label[0]=6U;
        job->label[1]=job->label[0]?command[1]:0U;''')
    a=s.index('static int\ndsh_exec_pipeline(');b=s.index('/* FOR preparation',a);t=s[a:b]
    t=t.replace('struct dsh_s6 label;','const kword_t *label;')
    old='''        if(dsh_s6_from_counted(&label,PF62_START(stages[0])))
                dsh_s6_clear(&label);'''
    assert t.count(old)==1;t=t.replace(old,'''        label=PF62_START(stages[0]);''').replace('&label','label');s=s[:a]+t+s[b:]
    a=s.index('static int\ndsh_exec_background_group(');b=s.index('/* Keep the top-level record budget',a);t=s[a:b]
    t=t.replace('struct dsh_s6 label;','static const kword_t label[]={5U,0424547515600UL};')
    old='''        dsh_s6_clear(&label);
        label.len=5U;
        label.words[0]=0424547515600UL; /* SIXBIT BEGIN */
'''
    assert t.count(old)==1;t=t.replace(old,'').replace('&label','label');s=s[:a]+t+s[b:]
    a=s.index('static int\ndsh_launch_background_tree(');t=s[a:];t=t.replace('struct dsh_s6 label;','static const kword_t label[]={2U,0424700000000UL};').replace('        dsh_s6_clear(&label);label.len=2U;label.words[0]=0424700000000UL;\n','').replace('&label','label');s=s[:a]+t
p.write_text(s)
