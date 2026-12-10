#!/usr/bin/env python3
"""Compare capture separator state and direct directory-entry operands."""
from pathlib import Path
import shutil,sys
src,dst=map(Path,sys.argv[1:3]);v=sys.argv[3]
assert v in ('capture','glob','both')
shutil.copytree(src,dst,symlinks=True)
p=dst/'userland/dsh/dsh_exec.c';s=p.read_text()
if v in ('capture','both'):
    a=s.index('static int\ndsh_capture_subst(');b=s.index('\n}',a)+2;t=s[a:b];t=t.replace('unsigned int trim;', 'int separator;').replace('trim = 0U;', 'separator = 0;')
    old='''                while (trim != 0U && !overflow) {
                        if (dsh_s6_append(result, ' ') != 0)
                                overflow = 1;
                        --trim;
                }
                if (!overflow && dsh_s6_append_record(result, rec) != 0)
                        overflow = 1;
                ++trim;''';assert t.count(old)==1
    t=t.replace(old,'''                /* Every successful iteration leaves exactly one pending
                 * separator; after overflow only drain the reader. */
                if ((separator && dsh_s6_append(result,' ')) ||
                    dsh_s6_append_record(result,rec)) overflow=1;
                separator=1;''');s=s[:a]+t+s[b:]
if v in ('glob','both'):
    old='''                if(u_s6_from_dirent(scratch->record,U_PATH_WORDS,&scratch->io.ent) ||
                    dsh_s6_from_counted(&scratch->name,scratch->record)) continue;
                if(!dsh_wild_match(&scratch->name,pattern,quote_mask,first,pos))
                        continue;
                if(dsh_prefix_separator_v233(prefix) ||
                    dsh_s6_append_words_v209(prefix,scratch->name.len,scratch->name.words))''';assert s.count(old)==1
    s=s.replace(old,'''                const struct dsh_s6 *entry;
                if(u_s6_from_dirent(scratch->record,U_PATH_WORDS,&scratch->io.ent)) continue;
#ifdef DSH_NATIVE_RUN_V202
                if(scratch->record[0]>DSH_S6_MAX_CHARS) continue;
                entry=(const struct dsh_s6 *)scratch->record;
#else
                if(dsh_s6_from_counted(&scratch->name,scratch->record)) continue;
                entry=&scratch->name;
#endif
                if(!dsh_wild_match(entry,pattern,quote_mask,first,pos))
                        continue;
                if(dsh_prefix_separator_v233(prefix) ||
                    dsh_s6_append_words_v209(prefix,entry->len,entry->words))''')
p.write_text(s)
