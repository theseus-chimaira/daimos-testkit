#!/usr/bin/env python3
"""Compare small startup, function copy, alias and job code reductions."""
from pathlib import Path
import shutil,sys
src,dst=map(Path,sys.argv[1:3]);v=sys.argv[3].split(',');shutil.copytree(src,dst,symlinks=True);d=dst/'userland/dsh'
if 'startup' in v:
 p=d/'dsh_init.c';s=p.read_text();old='''                } else if (dsh_s6_equal_record(&path,dsh_const_v255_0) ||
                    dsh_s6_equal_record(&path,dsh_const_v255_4)) {
                        plan->mode = dsh_s6_equal_record(&path,dsh_const_v255_4) ?
                            DSH_START_CAPTURE : DSH_START_COMMAND;''';assert s.count(old)==1;s=s.replace('        struct dsh_s6 path;\n        plan->mode','        struct dsh_s6 path;\n        int capture;\n        plan->mode',1).replace(old,'''                } else if ((capture=dsh_s6_equal_record(&path,dsh_const_v255_4)) ||
                    dsh_s6_equal_record(&path,dsh_const_v255_0)) {
                        plan->mode = capture ? DSH_START_CAPTURE : DSH_START_COMMAND;''');p.write_text(s)
if 'copy' in v:
 p=d/'dsh_exec.c';s=p.read_text();old='        for(i=0;i<words;++i) body[i]=start[i];';assert s.count(old)==1;s=s.replace(old,'        __builtin_memcpy(body,start,words*sizeof(kword_t));').replace('        kword_t *body;\n        int i;\n\n        if((int)dsh_function_nodes_used','        kword_t *body;\n\n        if((int)dsh_function_nodes_used',1);p.write_text(s)
if 'alias' in v:
 p=d/'dsh_exec.c';s=p.read_text();old='''                for(i=0U;i<DSH_MAX_ALIASES;++i)
                        if(!st->aliases[i]) break;
                if(i==DSH_MAX_ALIASES) return 1;
                st->aliases[i]=dsh_heap_alloc(DSH_ALIAS_PAIR_WORDS);
                if(!st->aliases[i]) return 1;''';assert s.count(old)==1;s=s.replace(old,'''                kword_t **slot=st->aliases;
                while(slot!=st->aliases+DSH_MAX_ALIASES && *slot) ++slot;
                if(slot==st->aliases+DSH_MAX_ALIASES) return 1;
                *slot=dsh_heap_alloc(DSH_ALIAS_PAIR_WORDS);
                if(!*slot) return 1;
                i=(unsigned int)(slot-st->aliases);''');p.write_text(s)
if 'jobs' in v:
 p=d/'dsh_exec.c';s=p.read_text();old='''                dsh_job_set_state(&j,rc==1?DSH_JOB_STOPPED:DSH_JOB_RUNNING);
                dsh_job_set_tty(&j,mode);''';assert s.count(old)==1;s=s.replace(old,'''                j.meta=(j.meta&~(((kword_t)DSH_JOB_STATE_MASK<<DSH_JOB_STATE_SHIFT)|
                    ((kword_t)DSH_JOB_TTY_MASK<<DSH_JOB_TTY_SHIFT)))|
                    ((kword_t)(rc==1?DSH_JOB_STOPPED:DSH_JOB_RUNNING)<<DSH_JOB_STATE_SHIFT)|
                    ((kword_t)(mode&DSH_JOB_TTY_MASK)<<DSH_JOB_TTY_SHIFT);''');p.write_text(s)
if 'shift' in v:
 p=d/'dsh_exec.c';s=p.read_text();old='''        if(len<6) {
                shift=(6-len)*6;
                first=(first>>shift)<<shift;
        } else if(len>6) {
                shift=(12-len)*6;
                second|=(name->words[1]>>shift)<<shift;
        }''';assert s.count(old)==1;s=s.replace(old,'''        if(len<=6) {
                shift=(6-len)*6;
                first=(first>>shift)<<shift;
        } else {
                shift=(12-len)*6;
                second|=(name->words[1]>>shift)<<shift;
        }''');p.write_text(s)
if 'optword' in v:
 p=d/'dsh_exec.c';s=p.read_text();old='        if (index >= count)\n                return 0;\n        word->len = (unsigned int)args[index][0];\n        word->words = args[index] + 1U;';assert s.count(old)==1;s=s.replace(old,'        const kword_t *arg;\n        if (index >= count)\n                return 0;\n        arg=args[index];\n        word->len = (unsigned int)arg[0];\n        word->words = arg + 1U;');p.write_text(s)
if 'jobprefix' in v:
 p=d/'dsh_exec.c';s=p.read_text();old="if (dsh_record_get(argv[1], 0U) == '%')";assert s.count(old)==1;s=s.replace(old,"if (argv[1][0] && (argv[1][1]>>30U)==005U)");p.write_text(s)
if 'env' in v:
 p=d/'dsh_init.c';s=p.read_text();old='                for (i = 0U; envp[i] != 0 && i < DSH_MAX_VARS; ++i)\n                        if (dsh_split_env(envp[i], &name, &value) == 0)\n                                (void)dsh_var_set(st, &name, &value, 1);';assert s.count(old)==1;s=s.replace(old,'                for (i = 0U; *envp != 0 && i < DSH_MAX_VARS; ++i,++envp)\n                        if (dsh_split_env(*envp, &name, &value) == 0)\n                                (void)dsh_var_set(st, &name, &value, 1);');p.write_text(s)
if len(sys.argv)>4:
 n=int(sys.argv[4]);assert 32<=n<=830;p=d/'dsh_heap.c';s=p.read_text();assert s.count('#define DSH_RESERVE_V276_WORDS 745U')==1;p.write_text(s.replace('#define DSH_RESERVE_V276_WORDS 745U',f'#define DSH_RESERVE_V276_WORDS {n}U'))
