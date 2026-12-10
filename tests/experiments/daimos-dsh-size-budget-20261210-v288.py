#!/usr/bin/env python3
"""Attribute V256 DOBJ TEXT without overlapping the executor's regions.

Input: the byte-identical marker assembly directory from V236's reuse
of the V222 reachability runner. Named intervals include inline tables
and constants. This is accounting, not a removable-code estimate.
"""
from pathlib import Path
import struct
import sys

w=Path(sys.argv[1])
objects={}
for f in sorted(w.glob('*.marked.dobj')):
    h=struct.unpack('<5Q',f.read_bytes()[:40])
    objects[f.name.removesuffix('.marked.dobj')]=(h[1]>>18,h[1]&0o777777,h[2]>>18)
labels={a:int(b,8) for a,b in (x.split()[:2] for x in
    (w/'dsh_exec.marked.labels').read_text().splitlines())}
cuts=[
 ('fixed','dsh_const_v255_0','shape'),
 ('ir','shape','dsh_fd_own'),
 ('fd','dsh_fd_own','ir58_arg'),
 ('scope','ir58_arg','dsh_opt_word'),
 ('getopts','dsh_opt_word','dsh_parse_octal'),
 ('builtins','dsh_parse_octal','dsh_execute_file_with_script'),
 ('source','dsh_execute_file_with_script','dsh_run_map_count_v202'),
 ('launch','dsh_run_map_count_v202','dsh_wild_match'),
 ('glob','dsh_wild_match','dsh_builtin_fd_restore'),
 ('redirect','dsh_builtin_fd_restore','dsh_launch_worker'),
 ('simple','dsh_launch_worker','dsh_job_status'),
 ('jobs','dsh_job_status','dsh_for_assign_v251'),
 ('control','dsh_for_assign_v251','dsh_script_init'),
 ('reader','dsh_script_init','dsh_pipe_put'),
 ('snapshot','dsh_pipe_put','dsh_group_transfer'),
 ('group','dsh_group_transfer','reach_text_end_v222')]
regions={}
end=0
for name,a,b in cuts:
    assert labels[a]==end
    end=labels[b]
    regions[name]=end-labels[a]
assert end==labels['reach_text_end_v222']
regions['pool']=objects['dsh_exec'][0]-end
assert sum(regions.values())==objects.pop('dsh_exec')[0]
def take(*names):
    return sum(objects.pop(n)[0] for n in names)
groups=[
 ('Parser/IR/control',sum(regions[n] for n in ('ir','source','control','reader'))+
    take('dsh_lex','dsh_postfix_parse_v197')),
 ('Variables/builtins',sum(regions[n] for n in ('scope','getopts','builtins'))+
    take('dsh_env','dsh_var_pdp6','s6_getopt-v1')),
 ('Process/I/O',sum(regions[n] for n in ('fd','launch','redirect','jobs'))),
 ('Command preparation',regions['glob']+regions['simple']+take('dsh_argv_pdp6_v87')),
 ('Worker transport',regions['snapshot']+regions['group']),
 ('Startup/interaction',take('dsh','dsh_init','dsh_interactive')),
 ('SIXBIT/heap',take('dsh_s6','dsh_s6_pdp6_v20','dsh_heap', 's6_join-v1',
    'dsh_run_append_pdp6_v65','dsh_env_encode_pdp6_v65')),
 ('Other libraries',take('crt0','gcc_startup','put-octal-v1','put-s6-v1',
    'put-uint-v1','puts-v1','s6_find-v1','s6_slice-v1','s6_uint-v1',
    'syscall','text','u','uint-s6-v1')),
 ('Executor literal pool',regions['pool']+regions['fixed']),
 ('Stripped objects',take('dsh_s6_copy_pdp6_v257','dsh_s6_text_v257'))]
assert not objects,objects
print('V288 executor intervals:')
for n,v in regions.items():
    print('%5d %s'%(v,n))
print('Exclusive whole-program attribution:')
for n,v in groups:
    print('%5d %s'%(v,n))
total=sum(v for n,v in groups)
assert total==sum(struct.unpack("<5Q",f.read_bytes()[:40])[1]>>18 for f in w.glob("*.marked.dobj"))
print('Raw TEXT',total,'retained',total-groups[-1][1])
