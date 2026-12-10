#!/usr/bin/env python3
"""Share COMMAND/EXEC prefix admission; compare worker argument storage."""
from pathlib import Path
import shutil,sys
src,dst=map(Path,sys.argv[1:3]);v=sys.argv[3]
assert v in ('prefix','worker','both')
shutil.copytree(src,dst,symlinks=True)
d=dst/'userland/dsh';p=d/'dsh_exec.c';s=p.read_text()
if v in ('prefix','both'):
 a=s.index('/* Replace this image, preserving identity')
 s=s[:a]+'''/* Consume one command prefix and its optional --. COMMAND alone
 * admits -V as a query. Return the number of skipped records or -1. */
static int
dsh_prefix_v260(struct dsh_s6 *name,unsigned int argc,kword_t **argv,int query)
{
        if(argc<2U || dsh_s6_from_counted(name,argv[1])) return -1;
        if(dsh_s6_equal_record(name,dsh_const_v255_1)) {
                if(argc<3U || dsh_s6_from_counted(name,argv[2])) return -1;
                return 2;
        }
        if(name->len && dsh_s6_get(name,0U)=='-' &&
            !(query && dsh_s6_equal_record(name,dsh_const_v255_2))) return -1;
        return 1;
}

'''+s[a:]
 a=s.index('        if (argc < 2U || dsh_s6_from_counted(name, argv[1])');b=s.index('        if (name->len == 0U)',a)
 s=s[:a]+'''        rc=dsh_prefix_v260(name,argc,argv,0);
        if(rc<0) return DSH_ERROR;
        argc-=(unsigned int)rc;
        argv+=rc;
'''+s[b:]
 a=s.index('                if (--argc == 0U || dsh_s6_from_counted(&name, *++argv)');b=s.index('                builtin = dsh_builtin_id(&name);',a)
 s=s[:a]+'''                rc=dsh_prefix_v260(&name,argc,argv,1);
                if(rc<0) return DSH_ERROR;
                argc-=(unsigned int)rc;
                argv+=rc;
                if(rc==1 && dsh_s6_equal_record(&name,dsh_const_v255_2)) {
                        builtin=DSH_BI_WHENCE;
                        break;
                }
'''+s[b:]
 p.write_text(s)
if v in ('worker','both'):
 p=d/'dsh_pipe_worker_v155.h';s=p.read_text();s=s.replace('kword_t *block,*posargs[DSH_MAX_ARGS],*cmdargs[DSH_MAX_ARGS];','kword_t *block,*args[2U*DSH_MAX_ARGS],**cmdargs;').replace('end,posargs,st->argc','end,args,st->argc').replace('st->counted_args=posargs;','st->counted_args=args;\n        cmdargs=args+st->argc;');p.write_text(s)
