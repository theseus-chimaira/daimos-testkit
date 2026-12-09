#!/usr/bin/env python3
"""Generate private candidate from live FILE source; never modify DAIMOS."""
from pathlib import Path
import sys
repo,out=map(Path,sys.argv[1:])
s=(repo/'system/kernel/fs/file_runtime.s').read_text()
def replace(a,b):
    global s
    assert s.count(a)==1,a
    s=s.replace(a,b)
# Existing DUP2 equality remains an ordinary no-op. High bit 0400000 is reserved
# for explicit self-promotion; no target replacement combined with allocation.
replace('file_dup2:\n        caile   2,017', '''file_dup2:
        trne    2,0400000
        jrst    file_dup2_share_v142
        caile   2,017''')
replace('file_dup2_replace:\n', '''file_dup2_share_v142:
        caile   2,0400017
        jrst    kret_neg1
        andi    2,017
        came    1,2
        jrst    kret_neg1
        push    17,1
        pushj   17,file_find
        jumpe   1,file_dup2_share_bad_v142
        pushj   17,file_share_cursor_v142
        jumpn   1,file_dup2_share_bad_v142
        pop     17,1
        popj    17,
file_dup2_share_bad_v142:
        pop     17,2
        jrst    kret_neg1
file_dup2_replace:
''')
replace('        blt     4,1(2)\n        move    1,2\n', '''        blt     4,1(2)
        move    4,(2)
        tlnn    4,040
        jrst    file_clone_pipe_v142
        move    4,1(2)
        aos     1(4)
file_clone_pipe_v142:
        move    1,2
''')
replace('file_close_finish:\n        jumpn   1,file_close_done\n        setzm   (010)', '''file_close_finish:
        jumpn   1,file_close_done
        move    1,010
        pushj   17,file_cursor_drop_v142
        jumpn   1,file_close_done
        setzm   (010)''')
replace('        pop     17,2\n        setzm   (2)                     ; no stale packed vnode/lock bits', '''        move    1,(17)
        pushj   17,file_cursor_drop_v142
        jumpn   1,file_dtfs_abandon_bad_v1531
        pop     17,2
        setzm   (2)                     ; no stale packed vnode/lock bits''')
# Offset pointer acquired once across the full provider operation. The
# original descriptor stays in AC10 for permission/vnode/append dispatch.
for prefix,after,done in [('file_readchar','file_readchar_notdir','file_readchar_done'),('file_writechar','file_writechar_notdir','file_writechar_done'),('file_words_save_args_v376','file_words_notdir','file_words_done')]:
    start=s.index(prefix+':\n'); end=s.index('\n; ',s.index(done+':\n',start))
    p=s[start:end]
    p=p.replace('        push    17,010\n','        push    17,010\n        push    17,011\n        setz    011,\n',1)
    a=p.index('        move    010,1\n')+len('        move    010,1\n')
    fail='file_words_fail' if prefix.startswith('file_words') else prefix+'_fail'
    p=p[:a]+f'        pushj   17,file_cursor_lock_v142\n        move    011,1\n        jumpe   011,{fail}\n        move    1,010\n'+p[a:]
    p=p.replace('1(010)','(011)')
    p=p.replace(done+':\n',done+':\n        pushj   17,file_cursor_unlock_v142\n',1)
    p=p.replace('        pop     17,010','        pop     17,011\n        pop     17,010',1)
    s=s[:start]+p+s[end:]
# SEEK acquires exactly the same cursor lease and retains it across END's
# stat. Existing signed-result semantics and full 36-bit words are kept.
a=s.index('file_seek:\n');b=s.index('\n',s.index('        popj    17,',s.index('file_seek_done:',a)))
s=s[:a]+'''file_seek:
        push    17,010
        push    17,011
        setz    011,
        push    17,2
        push    17,3
        pushj   17,file_find
        jumpe   1,file_seek_fail
        move    4,(1)
        tlnn    4,030
        jrst    file_seek_fail
        move    010,1
        pushj   17,file_cursor_lock_v142
        move    011,1
        jumpe   011,file_seek_fail
        move    5,(17)
        jumpe   5,file_seek_set
        caie    5,1
        jrst    file_seek_end_check
        move    2,-1(17)
        add     2,(011)
        jrst    file_seek_store
file_seek_set:
        move    2,-1(17)
        jrst    file_seek_store
file_seek_end_check:
        caie    5,2
        jrst    file_seek_fail
        add     17,kconst_7_7
        move    1,010
        pushj   17,file_node_from_fd
        movei   2,-6(17)
        pushj   17,vfs_stat
        jumpn   1,file_seek_end_fail
        move    2,-010(17)
        add     2,-3(17)
        sub     17,kconst_7_7
file_seek_store:
        jumpl   2,file_seek_fail
        movem   2,(011)
        move    1,2
        jrst    file_seek_done
file_seek_end_fail:
        sub     17,kconst_7_7
file_seek_fail:
        seto    1,
file_seek_done:
        pushj   17,file_cursor_unlock_v142
        sub     17,kconst_2_2
        pop     17,011
        pop     17,010
        popj    17,'''+s[b:]
# Cross-object RUN change uses the already established publication point.
r=(repo/'system/kernel/proc/proc_run.s').read_text()
assert r.count('        pushj   17,pipe_add_refs')==1
r=r.replace('.globl  pipe_add_refs','.globl  file_commit_refs_v142').replace('pushj   17,pipe_add_refs','pushj   17,file_commit_refs_v142')
# Candidate FILE and RUN are kept separately for inspection/assembly.
out.mkdir(parents=True,exist_ok=True)
(out/'file_runtime.s').write_text(s+'\n'+Path(__file__).with_name('cursor.s').read_text())
(out/'proc_run.s').write_text(r)
