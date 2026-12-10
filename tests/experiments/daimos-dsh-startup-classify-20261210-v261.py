#!/usr/bin/env python3
"""Compare length-directed packed startup option recognition."""
from pathlib import Path
import shutil,sys
src,dst=map(Path,sys.argv[1:3]);v=sys.argv[3]
assert v in ('packed','table','apply')
shutil.copytree(src,dst,symlinks=True)
p=dst/'userland/dsh/dsh_init.c';s=p.read_text()
if v in ('packed','table'):
 a=s.index('/* Plain counted SIXBIT literals');b=s.index('static int\ndsh_split_env',a)
 s=s[:a]+s[b:]
 a=s.index('int\ndsh_start_classify(');b=s.index('/* Requires a successfully classified',a)
 old=s[a:b];start=old[:old.index('        struct dsh_s6 path;')]
 # Read only payload words required by the admitted length. RH length
 # and ignored padding exactly match the former materialize/equal path.
 if v=='packed':
  recognize='''                if(len==2U) {
                        switch(r[1]>>24U) {
                        case 01543U: mode=DSH_START_COMMAND; break;
                        case 01563U: mode=DSH_START_CAPTURE; break;
                        case 01554U: mode=DSH_START_LOOP; break;
                        }
                } else if(len==5U && (r[1]>>6U)==(0156021242000UL>>6U))
                        mode=DSH_START_PIPE140;
                else if(len==7U && r[1]==0155162156626UL &&
                    (r[2]>>30U)==022U) mode=DSH_START_IR62;
'''
 else:
  recognize='''                if(len==2U) {
                        kword_t code=r[1]>>24U;
                        if(code==01543U) mode=DSH_START_COMMAND;
                        else if(code==01563U) mode=DSH_START_CAPTURE;
                        else if(code==01554U) mode=DSH_START_LOOP;
                } else if(len==5U && (r[1]>>6U)==(0156021242000UL>>6U))
                        mode=DSH_START_PIPE140;
                else if(len==7U && r[1]==0155162156626UL &&
                    (r[2]>>30U)==022U) mode=DSH_START_IR62;
'''
 s=s[:a]+start+'''        plan->mode=DSH_START_LOOP;
        plan->interactive=plan->login=0;
        if(argc>1) {
                const kword_t *r;
                unsigned int len;
                int mode=DSH_START_FILE;
                if(!argv || !(r=argv[1])) return DSH_ERROR;
                len=DSH_RECORD_LEN(r);
                if(len>DSH_S6_MAX_CHARS) return DSH_ERROR;
'''+recognize+'''                plan->mode=mode;
                switch(mode) {
                case DSH_START_PIPE140:
                        return argc>=3 && argc<=(int)SYS_RUN_ARG_MAX ? DSH_OK:DSH_ERROR;
                case DSH_START_IR62:
                        return argc==2 ? DSH_OK:DSH_ERROR;
                case DSH_START_LOOP:
                        if(argc!=2) return DSH_ERROR;
                        plan->login=1;
                        break;
                case DSH_START_FILE:
                        return dsh_validate_counted_args(argv,2U,(unsigned int)(argc-2))==0 ? DSH_OK:DSH_ERROR;
                default:
                        if(argc<3 || dsh_line_from_counted(line,argv[2]) ||
                            dsh_validate_counted_args(argv,3U,(unsigned int)(argc-3))) return DSH_ERROR;
                        return DSH_OK;
                }
        }
        plan->interactive=dsys_isatty(0)>=0;
        return DSH_OK;
}

'''+s[b:]
else:
 s=s.replace('''        if (plan->mode == DSH_START_PIPE140 || plan->mode == DSH_START_IR62) return;
        if (plan->mode == DSH_START_LOOP) {
                st->interactive = plan->interactive ? 1U : 0U;
                return;
        }''','''        if(plan->mode==DSH_START_LOOP)
                st->interactive=plan->interactive ? 1U:0U;
        if(plan->mode==DSH_START_LOOP || plan->mode>=DSH_START_IR62) return;''')
p.write_text(s)
