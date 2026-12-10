#!/usr/bin/env python3
"""Share prefix using a complete typed read-only pathname object."""
from pathlib import Path
import shutil,sys
src,dst=map(Path,sys.argv[1:3]);shutil.copytree(src,dst,symlinks=True)
p=dst/'userland/dsh/dsh_exec.c';s=p.read_text()
old='''static const kword_t dsh_worker_prefix_v248[]={020UL,0176371636445UL,
    0551745704543UL,0174463500000UL,3UL,0446350000000UL,
    5UL,0156021242000UL};'''
new='''/* The first three payload words are the pathname. The unused tail
 * holds two independent counted records, DSH and -P140. This is a
 * read-only path: its consumers copy only the significant words.
 * Do not pass it to mutable S6 operations or copy its whole buffer. */
static const struct dsh_s6 dsh_worker_prefix_v248 = {020U, {
    0176371636445UL,0551745704543UL,0174463500000UL,
    3UL,0446350000000UL,5UL,0156021242000UL}};
#define DSH_WORKER_PREFIX_WORDS_V248 8U'''
assert s.count(old)==1;s=s.replace(old,new)
s=s.replace('sizeof(dsh_worker_prefix_v248)/sizeof(dsh_worker_prefix_v248[0])','DSH_WORKER_PREFIX_WORDS_V248')
old='''                if(w.used<=(int)limit)
                        for(i=0U;i<DSH_WORKER_PREFIX_WORDS_V248;++i)
                                block[SYS_RUN_V2_FIXED_WORDS+i]=dsh_worker_prefix_v248[i];'''
new='''                if(w.used<=(int)limit) {
                        block[SYS_RUN_V2_FIXED_WORDS]=dsh_worker_prefix_v248.len;
                        for(i=1U;i<DSH_WORKER_PREFIX_WORDS_V248;++i)
                                block[SYS_RUN_V2_FIXED_WORDS+i]=dsh_worker_prefix_v248.words[i-1U];
                }'''
assert s.count(old)==1;s=s.replace(old,new)
s=s.replace('(kword_t *)dsh_worker_prefix_v248+4U','(kword_t *)dsh_worker_prefix_v248.words+3U').replace('(const struct dsh_s6 *)dsh_worker_prefix_v248','&dsh_worker_prefix_v248')
p.write_text(s)
