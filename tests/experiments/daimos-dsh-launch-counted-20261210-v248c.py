#!/usr/bin/env python3
"""Use counted pathname records throughout the private native launcher."""
from pathlib import Path
import shutil,sys
src,dst=map(Path,sys.argv[1:3]);shutil.copytree(src,dst,symlinks=True)
p=dst/'userland/dsh/dsh_exec.c';s=p.read_text()
s=s.replace('dsh_build_request_v228(kword_t *block, unsigned int limit, struct dsh_state *st, const struct dsh_s6 *path,','dsh_build_request_v228(kword_t *block, unsigned int limit, struct dsh_state *st, const kword_t *path,')
s=s.replace('if (dsh_append_path(block, limit, &used, path) != 0)','if (path[0]>DSH_S6_MAX_CHARS || dsh_append_record(block, limit, &used, path) != 0)')
s=s.replace('dsh_build_request_v228(b,l,s,p,a,v,i,o,f,m,g,0U)','dsh_build_request_v228(b,l,s,(const kword_t *)(p),a,v,i,o,f,m,g,0U)')
old='''dsh_path_exists(const struct dsh_s6 *path)
{
        struct vfs_stat statbuf;

        return dsh_s6_pack(path, dsh_path_record, U_PATH_WORDS) == 0 &&
            dsys_stat(dsh_path_record, &statbuf) == 0;
}'''
new='''dsh_path_exists(const kword_t *path)
{
        struct vfs_stat statbuf;

        /* STAT reads a plain counted pathname, not a fixed S6 object.
         * All callers own it through the synchronous syscall. */
        return path[0]<=DSH_S6_MAX_CHARS &&
            dsys_stat((kword_t *)path,&statbuf)==0;
}'''
assert s.count(old)==1;s=s.replace(old,new)
s=s.replace('if (!dsh_path_exists(path))','if (!dsh_path_exists((const kword_t *)path))')
s=s.replace('dsh_launch_request_v228(struct dsh_state *st, const struct dsh_s6 *path,','dsh_launch_request_v228(struct dsh_state *st, const kword_t *path,')
s=s.replace('dsh_launch_request_v228(s,p,a,v,i,o,m,g,r,0U)','dsh_launch_request_v228(s,(const kword_t *)(p),a,v,i,o,m,g,r,0U)')
s=s.replace('dsh_launch_path(st, (const struct dsh_s6 *)dsh_worker_prefix_v248,','dsh_launch_path(st, dsh_worker_prefix_v248,')
# The native target already uses the same representation for fixed and
# counted values. The hosted old fixture deliberately tests that ABI.
p.write_text(s)
