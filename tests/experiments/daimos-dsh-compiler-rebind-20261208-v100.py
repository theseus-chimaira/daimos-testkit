#!/usr/bin/env python3
"""Recompile every V99 C translation unit with V260 and installed V322.

Args: V99 input directory, V95 parser input directory, V260 driver,
      host dlink binary. Output is a private versioned TMPDIR.
Compare exact reconstructed V99 objects before accepting either link.
"""
import os, pathlib as p, re, shlex, shutil, struct, subprocess as sp, sys
import tempfile
import hashlib
home=p.Path.home(); repo=p.Path(os.environ['DAIMOS_REPO']).resolve(); here=p.Path(__file__).resolve().parent; pre=p.Path(os.environ['PDP10_PREFIX'])/'bin'
base=p.Path(sys.argv[1]).resolve(); parser=p.Path(sys.argv[2]).resolve(); old=p.Path(sys.argv[3]).resolve(); link=p.Path(sys.argv[4]).resolve(); new=pre/'pdp10-dec-none-gcc'
# The release driver string is unchanged; identify the actual cc1.
def compiler_hash(driver):
    cc1 = sp.check_output([str(driver), '-print-prog-name=cc1'], text=True).strip()
    return hashlib.sha256(p.Path(cc1).read_bytes()).hexdigest()

assert compiler_hash(new) == 'de3b1fa515fba2cb970c81f70f114146caff54d8be6756fab378f320f58d7403'

w=p.Path(tempfile.mkdtemp(prefix='dsh-gcc-rebind-v100.',dir=os.environ.get('TMPDIR') or str(home/'tmp'))); print('Rebind evidence:',w,flush=True)
sources=w/'source'; sources.mkdir()
for n in ('lexer-v63.c','dsh_overlay_stage-v63.c','dsh_overlay-v63.c','dsh_overlay_v8.h','dsh_init.h'):shutil.copy2(parser/n,sources/n)
shutil.copy2(here/'daimos-dsh-parser-list-20261208-v95.c',sources/'parser-v63.c');shutil.copy2(here/'dsh-v79-replay-20261207/source/dsh_init.c',sources/'dsh_init.c')
headers=base/'headers-v99'; lines=(base/'control.log').read_text().splitlines(); native=here/'daimos-dsh-argv-native-20261208-v87.s'
def cut(s,a,b):
 i=re.search(r'^\s*\.globl\s+'+a+r'\s*$',s,re.M).start();j=re.search(r'^\s*\.globl\s+'+b+r'\s*$',s,re.M).start();assert i<j;return s[:i]+'\n'+s[j:]
def transform(s,key):
 if key=='dsh/dsh_exec':s+='\n'+native.read_text()
 if key=='dsh/dsh_heap':s=cut(s,'dsh_heap_try','dsh_heap_grow')
 if key=='libc/u':
  s=cut(s,'u_text_sink_flush','u_text_sink_detach');s=cut(s,'u_puts','u_crlf');i=s.index('\n\t.globl\tu_put_uint\n');j=s.index('\n\t.bss',i);s=s[:i]+s[j:]
 if key=='dsh/dsh_s6':
  s=cut(s,'dsh_tok_kw','dsh_record_kw');i=s.index('\n\t.globl\tdsh_s6_eq_text\n');s=s[:i]+'\n'+(here/'daimos-dsh-s6-eq-text-20261208-v83.s').read_text()+'\n'+(here/'daimos-dsh-s6-put-20261207-v82.s').read_text()
 for n,entry in [('parse','dsh_parse_entry_v8'),('init','dsh_init_entry_v8'),('interactive','dsh_interactive_entry_v31')]:
  if key=='overlay/'+n:s+='\n\t.entry '+entry+'\n'
 return s
units=[('dsh/dsh_exec',' -S dsh/dsh_exec.c ',here/'daimos-dsh-executor-20261208-v99.c'),('dsh/dsh',' -S dsh/dsh.c ',here/'daimos-dsh-main-20261208-v90.c'),('dsh/dsh_heap',' -S dsh/dsh_heap.c ',here/'daimos-dsh-heap-20261208-v97.c'),('dsh/dsh_env',' -S dsh/dsh_env.c ',here/'daimos-dsh-expansion-20261208-v85.c'),('libc/text',' -S libc/text.c ',repo/'userland/libc/text.c'),('libc/u',' -S libc/u.c ',repo/'userland/libc/u.c'),('dsh/dsh_s6',' -S dsh/dsh_s6.c ',repo/'userland/dsh/dsh_s6.c'),('overlay/parse',' -DDSH_OVERLAY_STAGE=1 -S dsh/dsh_overlay_stage_v8.c ',sources/'dsh_overlay_stage-v63.c'),('overlay/dispatch',' -S dsh/dsh_overlay_v8.c ',sources/'dsh_overlay-v63.c'),('overlay/init',' -DDSH_OVERLAY_STAGE=0 -S dsh/dsh_overlay_stage_v8.c ',sources/'dsh_overlay_stage-v63.c'),('overlay/loader',' -S '+str(repo)+'/../das/das_overlay_v1.c ',repo.parent/'das/das_overlay_v1.c'),('overlay/interactive-dispatch',' -S dsh/dsh_interactive_dispatch_v31.c ',repo/'userland/dsh/dsh_interactive_dispatch_v31.c'),('overlay/interactive',' -S dsh/dsh_interactive_overlay_v31.c ',repo/'userland/dsh/dsh_interactive_overlay_v31.c')]
def location(root,key):return root/'build/userland'/('dsh-overlay-v32/'+key[8:] if key.startswith('overlay/') else 'dsh/'+key)
def size(obj):
 h=struct.unpack('<5Q',obj.read_bytes()[:40]);return (h[1]>>18,h[1]&0o777777,h[2]>>18)
for version,gcc in [('260',old),('322',new)]:
 root=w/('gcc'+version);shutil.copytree(base/'build',root/'build');shutil.copytree(base/'archive-v74',root/'archive-v74');window=1578
 for key,needle,source in units:
  cmd=next(shlex.split(l) for l in lines if needle in l);cmd[0]=str(gcc);i=cmd.index('-S');out=location(root,key).with_suffix('.s');cmd[i:]=['-I'+str(headers),'-I'+str(sources),'-I'+str(here/'dsh-v79-replay-20261207/source'),'-Idsh','-I'+str(here),'-S',str(source),'-o',str(out)]
  if key=='overlay/dispatch':cmd[cmd.index('-DDSH_OVERLAY_WINDOW=1875')]='-DDSH_OVERLAY_WINDOW='+str(window)
  sp.run(cmd,cwd=repo/'userland',check=True);out.write_text(transform(out.read_text(),key));obj=out.with_suffix('.dobj');sp.run([str(pre/'das'),'-C','-F','-O',str(obj),str(out)],check=True);ref=location(base,key).with_suffix('.dobj');exact=obj.read_bytes()==ref.read_bytes();print(version,key,size(ref),'->',size(obj),'exact' if exact else 'changed',flush=True)
  assert exact, (version,key)
  if key=='overlay/parse':window=size(obj)[0]+3;assert size(obj)[1:]==(0,0)
 (root/'window.txt').write_text(str(window)+'\n');(root/'control.log').write_text('\n'.join(str(gcc)+l[len(str(old)):] if l.startswith(str(old)+' ') else l for l in lines)+'\n')
 d=root/'build/userland/dsh';q=root/'build/userland/dsh-overlay-v32';objects=[d/(n+'.dobj') for n in ('libc/crt0','libc/syscall','libc/gcc_startup','dsh/dsh_var_pdp6','dsh/dsh_s6_pdp6_v20','libc/u','libc/text','dsh/dsh_s6','dsh/dsh_env','dsh/dsh_heap','dsh/dsh_exec','dsh/dsh')]+[q/(n+'.dobj') for n in ('dispatch','loader','interactive-dispatch')];sp.run([str(pre/'p10fold'),'-m','2','-P',str(q/'resident.fold'),*map(str,objects)],check=True,stdout=sp.DEVNULL)
 result = sp.run([sys.executable, str(here/'daimos-dlink-strip-dsh-20261207-v76.py'),
                  str(root), str(link)], check=True, capture_output=True, text=True)
 print(result.stdout, end='')
 image_dir = p.Path(next(line.split(': ', 1)[1] for line in result.stdout.splitlines()
                         if line.startswith('Evidence: ')))
 expected = ('864db3025049a241319f0d907dc8a047e1c81ee46d7034b1768e9aa7631ae1bc', '0391901e0184ed9c1369bddf3e89f459af4bc7bf3e1aec4435cb3b19aa2684b5', '28134e578313f41fe1f31a12eca65460902e8eae4ff54a20ff24d01d9419fdd9', 'ce6fb809f97706540c875ee67fa4a3e415014cb427777455380f026498560a51')
 paths = (image_dir/'control-v76/dsh.dxr', image_dir/'control-v76/DSHOVL02',
          image_dir/'strip-v76/dsh.dxr', image_dir/'strip-v76/DSHOVL02')
 for path, digest in zip(paths, expected):
  assert hashlib.sha256(path.read_bytes()).hexdigest() == digest, path
 print('PASS: all four image hashes', flush=True)
