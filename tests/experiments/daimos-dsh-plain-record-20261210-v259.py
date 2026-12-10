#!/usr/bin/env python3
"""Compare plain path packing and common record-header normalization."""
from pathlib import Path
import shutil,sys
src,dst=map(Path,sys.argv[1:3]);v=sys.argv[3]
assert v in ('copy','shared','file','all')
shutil.copytree(src,dst,symlinks=True)
p=dst/'userland/dsh/dsh_exec.c';s=p.read_text()
if v in ('copy','shared','all'):
 a=s.index('static void\ndsh_record_path(');b=s.index('/* Pipeline provenance',a)
 if v=='copy':
  s=s[:a]+'''static void
dsh_record_path(const kword_t *record)
{
        /* RUN scratch has room for a complete admitted token, including
         * all four mask lanes. OPEN consumes only the counted prefix. */
        (void)dsh_record_copy(record,dsh_path_record);
        dsh_path_record[0]=DSH_RECORD_LEN(record);
}

'''+s[b:]
 else:
  s=s[:a]+'''/* Destination holds the complete admitted token, including any
 * mask lanes. Callers of the small substitution buffer reject masks. */
static void
dsh_plain_record_v259(kword_t *dst,const kword_t *record)
{
        (void)dsh_record_copy(record,dst);
        dst[0]=DSH_RECORD_LEN(record);
}

'''+s[b:]
  s=s.replace('dsh_record_path(record);','dsh_plain_record_v259(dsh_path_record,record);')
  old='''        (void)dsh_record_copy(command, rec);
        rec[0] = DSH_RECORD_LEN(command);''';assert s.count(old)==1;s=s.replace(old,'        dsh_plain_record_v259(rec,command);')
if v in ('file','all'):
 old='''        if (dsh_s6_pack(path, dsh_path_record, U_PATH_WORDS) != 0)
                return 1;
        return dsh_execute_counted_file(st, dsh_path_record);'''
 assert s.count(old)==1;s=s.replace(old,'''#ifdef DSH_NATIVE_RUN_V202
        /* The native fixed SIXBIT layout is a plain counted prefix.
         * OPEN synchronously consumes it before any nested evaluation. */
        if(!path || path->len>6U*DSH_S6_MAX_WORDS) return 1;
        return dsh_execute_counted_file(st,(kword_t *)path);
#else
'''+old+'\n#endif')
p.write_text(s)
